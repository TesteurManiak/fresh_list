import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';

void main() {
  void createPreV3Schema(
    void Function(String sql) execute, {
    required int version,
  }) {
    execute('PRAGMA user_version = $version;');
    execute('''
      CREATE TABLE shopping_lists_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      );
    ''');
    execute('''
      CREATE TABLE groceries_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        list_id INTEGER NOT NULL REFERENCES shopping_lists_table (id),
        "order" INTEGER NOT NULL,
        name TEXT NOT NULL,
        completed INTEGER NOT NULL CHECK (completed IN (0, 1)),
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER NULL
      );
    ''');
    execute('CREATE INDEX grocery_index ON groceries_table ("order");');
    execute('''
      CREATE TABLE recent_searches_table (
        query TEXT NOT NULL PRIMARY KEY,
        timestamp INTEGER NOT NULL
      );
    ''');
  }

  test('migrates v2 to v3, backfills audit columns, and enables cascade delete',
      () async {
    final migrationTime = DateTime(2026, 6, 15, 10, 30);
    final itemTime = DateTime(2026, 1, 10, 8);
    final itemUnixSeconds = itemTime.millisecondsSinceEpoch ~/ 1000;

    final db = await withClock(Clock.fixed(migrationTime), () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            createPreV3Schema(rawDb.execute, version: 2);
            rawDb
              ..execute(
                'INSERT INTO shopping_lists_table (id, name) '
                'VALUES (0, ?), (1, ?);',
                [AppConstants.appName, 'Weekend'],
              )
              ..execute(
                'INSERT INTO groceries_table '
                '(id, list_id, "order", name, completed, '
                'updated_at, deleted_at) '
                'VALUES (1, 0, 0, ?, 0, ?, NULL), (2, 1, 0, ?, 1, ?, NULL);',
                ['Apples', itemUnixSeconds, 'Tent', itemUnixSeconds],
              );
          },
        ),
      );
      // Trigger database open and migration inside the fixed clock zone.
      await database.select(database.shoppingListsTable).get();
      return database;
    });
    addTearDown(db.close);

    final lists = await (db.select(
      db.shoppingListsTable,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    expect(lists, hasLength(2));
    expect(lists[0].id, 0);
    expect(lists[0].name, AppConstants.appName);
    expect(lists[0].createdAt, migrationTime);
    expect(lists[0].updatedAt, migrationTime);
    expect(lists[0].deletedAt, isNull);
    expect(lists[1].id, 1);
    expect(lists[1].name, 'Weekend');
    expect(lists[1].createdAt, migrationTime);
    expect(lists[1].updatedAt, migrationTime);
    expect(lists[1].deletedAt, isNull);

    final groceries = await (db.select(
      db.groceriesTable,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    expect(groceries, hasLength(2));
    expect(groceries[0].name, 'Apples');
    expect(groceries[0].createdAt, itemTime);
    expect(groceries[0].updatedAt, itemTime);
    expect(groceries[1].name, 'Tent');
    expect(groceries[1].createdAt, itemTime);
    expect(groceries[1].updatedAt, itemTime);

    // Verify grocery_index was updated to the composite (list_id, order) index.
    final indexColumns = await db
        .customSelect("PRAGMA index_info('grocery_index')")
        .get();
    expect(
      indexColumns.map((row) => row.read<String>('name')).toList(),
      ['list_id', 'order'],
    );

    // Verify ON DELETE CASCADE works on the migrated database.
    await (db.delete(db.shoppingListsTable)..where((l) => l.id.equals(1))).go();
    final remainingGroceries = await db.select(db.groceriesTable).get();
    expect(remainingGroceries, hasLength(1));
    expect(remainingGroceries.single.name, 'Apples');
  });

  test('migrates v1 to v3 and seeds default shopping list', () async {
    final migrationTime = DateTime(2026, 6, 15, 10, 30);
    final itemTime = DateTime(2026, 1, 5, 12);
    final itemUnixSeconds = itemTime.millisecondsSinceEpoch ~/ 1000;

    final db = await withClock(Clock.fixed(migrationTime), () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            createPreV3Schema(rawDb.execute, version: 1);
            rawDb.execute(
              'INSERT INTO groceries_table '
              '(id, list_id, "order", name, completed, '
              'updated_at, deleted_at) '
              'VALUES (1, 0, 0, ?, 0, ?, NULL);',
              ['Milk', itemUnixSeconds],
            );
          },
        ),
      );
      await database.select(database.shoppingListsTable).get();
      return database;
    });
    addTearDown(db.close);

    final lists = await db.select(db.shoppingListsTable).get();
    expect(lists, hasLength(1));
    expect(lists.single.id, 0);
    expect(lists.single.name, AppConstants.appName);
    expect(lists.single.createdAt, migrationTime);
    expect(lists.single.updatedAt, migrationTime);

    final groceries = await db.select(db.groceriesTable).get();
    expect(groceries, hasLength(1));
    expect(groceries.single.name, 'Milk');
    expect(groceries.single.createdAt, itemTime);
    expect(groceries.single.updatedAt, itemTime);
  });

  test('preserves createdAt on updates and cascades deletes on fresh v3 db',
      () async {
    var now = DateTime(2026, 6, 1, 9);
    final clock = Clock(() => now);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final datasource = HomeLocalDataSource(db: db, clock: clock);

    final listId = await datasource.createShoppingList('Party');
    final groceryId = await datasource.addGrocery(
      Grocery(
        id: const GroceryId(0),
        listId: listId,
        name: 'Chips',
        updatedAt: now,
        order: 0,
      ),
    );

    final later = DateTime(2026, 6, 2, 14);
    now = later;

    await datasource.renameShoppingList(listId, 'Birthday Party');
    await datasource.updateGrocery(
      Grocery(
        id: GroceryId(groceryId),
        listId: listId,
        name: 'Tortilla Chips',
        updatedAt: later,
        order: 0,
      ),
    );

    final listRow = await (db.select(
      db.shoppingListsTable,
    )..where((l) => l.id.equals(listId))).getSingle();
    expect(listRow.name, 'Birthday Party');
    expect(listRow.createdAt, DateTime(2026, 6, 1, 9));
    expect(listRow.updatedAt, later);

    final groceryRow = await (db.select(
      db.groceriesTable,
    )..where((g) => g.id.equals(groceryId))).getSingle();
    expect(groceryRow.name, 'Tortilla Chips');
    expect(groceryRow.createdAt, DateTime(2026, 6, 1, 9));
    expect(groceryRow.updatedAt, later);

    // Deleting the shopping list should cascade and remove its groceries.
    await datasource.deleteShoppingList(listId);
    final groceriesForDeletedList = await (db.select(
      db.groceriesTable,
    )..where((g) => g.listId.equals(listId))).get();
    expect(groceriesForDeletedList, isEmpty);
  });

  test('migrates v3 to v4 and replaces grocery_index with composite index',
      () async {
    final itemTime = DateTime(2026, 2, 1, 9);
    final itemUnixSeconds = itemTime.millisecondsSinceEpoch ~/ 1000;

    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb
            ..execute('PRAGMA user_version = 3;')
            ..execute('''
              CREATE TABLE shopping_lists_table (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL
              );
            ''')
            ..execute('''
              CREATE TABLE groceries_table (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                list_id INTEGER NOT NULL REFERENCES shopping_lists_table (id)
                  ON DELETE CASCADE,
                "order" INTEGER NOT NULL,
                name TEXT NOT NULL,
                completed INTEGER NOT NULL CHECK (completed IN (0, 1)),
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL
              );
            ''')
            ..execute(
              'CREATE INDEX grocery_index ON groceries_table ("order");',
            )
            ..execute('''
              CREATE TABLE recent_searches_table (
                query TEXT NOT NULL PRIMARY KEY,
                timestamp INTEGER NOT NULL
              );
            ''')
            ..execute(
              'INSERT INTO shopping_lists_table '
              '(id, name, created_at, updated_at, deleted_at) '
              'VALUES (0, ?, ?, ?, NULL);',
              [AppConstants.appName, itemUnixSeconds, itemUnixSeconds],
            )
            ..execute(
              'INSERT INTO groceries_table '
              '(id, list_id, "order", name, completed, '
              'created_at, updated_at, deleted_at) '
              'VALUES (1, 0, 0, ?, 0, ?, ?, NULL);',
              ['Bread', itemUnixSeconds, itemUnixSeconds],
            );
        },
      ),
    );
    addTearDown(db.close);

    final groceries = await db.select(db.groceriesTable).get();
    expect(groceries, hasLength(1));
    expect(groceries.single.name, 'Bread');

    final indexColumns = await db
        .customSelect("PRAGMA index_info('grocery_index')")
        .get();
    expect(
      indexColumns.map((row) => row.read<String>('name')).toList(),
      ['list_id', 'order'],
    );
  });

  test('mergeRemoteItems inserts unseen and updates only newer items',
      () async {
    final t1 = DateTime(2026, 6, 1, 10);
    final t2 = DateTime(2026, 6, 1, 11);
    final t3 = DateTime(2026, 6, 1, 12);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final datasource = HomeLocalDataSource(db: db, clock: Clock.fixed(t2));

    await datasource.addGroceries([
      Grocery(
        id: const GroceryId(0),
        order: 0,
        name: 'Local Older',
        updatedAt: t1,
      ),
      Grocery(
        id: const GroceryId(0),
        order: 1,
        name: 'Local Newer',
        updatedAt: t3,
      ),
    ]);

    final initial = await (db.select(
      db.groceriesTable,
    )..orderBy([(g) => OrderingTerm.asc(g.order)])).get();
    expect(initial, hasLength(2));

    await datasource.mergeRemoteItems([
      // Newer than local -> should update
      Grocery(
        id: GroceryId(initial[0].id),
        order: 0,
        name: 'Remote Newer',
        completed: true,
        updatedAt: t2,
      ),
      // Older than local -> should NOT overwrite
      Grocery(
        id: GroceryId(initial[1].id),
        order: 1,
        name: 'Remote Older',
        updatedAt: t2,
      ),
      // Unseen -> should insert
      Grocery(
        id: const GroceryId(99),
        order: 2,
        name: 'Remote Unseen',
        updatedAt: t2,
      ),
    ]);

    final merged = await (db.select(
      db.groceriesTable,
    )..orderBy([(g) => OrderingTerm.asc(g.order)])).get();
    expect(merged.map((g) => g.name).toList(), [
      'Remote Newer',
      'Local Newer',
      'Remote Unseen',
    ]);
    expect(merged[0].completed, isTrue);
  });
}
