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

    // Verify grocery_index was preserved by TableMigration.
    final indexes = await db
        .customSelect(
          'SELECT name FROM sqlite_master '
          "WHERE type = 'index' AND name = 'grocery_index'",
        )
        .get();
    expect(indexes, hasLength(1));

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
}
