import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/clock.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/database/groceries_table.dart';
import 'package:fresh_list/src/core/database/groceries_table.drift.dart';
import 'package:fresh_list/src/core/database/recent_searches_table.dart';
import 'package:fresh_list/src/core/database/recent_searches_table.drift.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.drift.dart';
import 'package:fresh_list/src/core/extensions/date_time_extensions.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/core/models/recent_search.dart';

const kMaxRecentSearches = 2;

final homeLocalDatasourceProvider = Provider<HomeLocalDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(appClockProvider);
  return HomeLocalDataSource(db: db, clock: clock);
});

class const HomeLocalDataSource({
  required final AppDatabase db,
  required final Clock clock,
}) {
  Stream<GroceryList?> watchShoppingList(GroceryListId id) {
    return (db.select(db.shoppingListsTable)
          ..where((l) => l.id.equals(id) & l.deletedAt.isNull()))
        .watchSingleOrNull()
        .map((l) => l?.toEntity());
  }

  Stream<List<GroceryListSummary>> watchShoppingLists() {
    final itemCount = db.groceriesTable.id.count();
    final query =
        db.select(db.shoppingListsTable).join([
            leftOuterJoin(
              db.groceriesTable,
              db.groceriesTable.listId.equalsExp(db.shoppingListsTable.id) &
                  db.groceriesTable.deletedAt.isNull(),
              useColumns: false,
            ),
          ])
          ..where(db.shoppingListsTable.deletedAt.isNull())
          ..addColumns([itemCount])
          ..groupBy([db.shoppingListsTable.id])
          ..orderBy([OrderingTerm.asc(db.shoppingListsTable.id)]);

    return query
        .map(
          (row) => (
            list: row.readTable(db.shoppingListsTable).toEntity(),
            itemCount: row.read(itemCount) ?? 0,
          ),
        )
        .watch();
  }

  Future<GroceryListId> createShoppingList(String name) async {
    final now = clock.now();
    final id = await db
        .into(db.shoppingListsTable)
        .insert(
          ShoppingListsTableCompanion.insert(
            name: name,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return GroceryListId(id);
  }

  Future<void> renameShoppingList(GroceryListId id, String name) async {
    await (db.update(
      db.shoppingListsTable,
    )..where((l) => l.id.equals(id))).write(
      ShoppingListsTableCompanion(
        name: Value(name),
        updatedAt: Value(clock.now()),
      ),
    );
  }

  Future<void> deleteShoppingList(GroceryListId id) async {
    await (db.delete(
      db.shoppingListsTable,
    )..where((l) => l.id.equals(id))).go();
  }

  Future<GroceryListId?> getFirstShoppingListId() async {
    final row =
        await (db.select(db.shoppingListsTable)
              ..where((l) => l.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : GroceryListId(row.id);
  }

  Stream<List<Grocery>> watchGroceries(GroceryListId listId) {
    return (db.select(db.groceriesTable)
          ..where((g) => g.listId.equals(listId) & g.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.order)]))
        .map((row) => row.toEntity())
        .watch();
  }

  Stream<List<RecentSearch>> watchRecentSearches(String value) {
    final escaped = _escapeLike(value);
    return (db.select(db.recentSearchesTable)
          ..where((a) => a.query.like('%$escaped%', escapeChar: r'\'))
          ..orderBy([(t) => OrderingTerm(expression: t.timestamp, mode: .desc)])
          ..limit(kMaxRecentSearches))
        .map((row) => row.toEntity())
        .watch();
  }

  static String _escapeLike(String value) {
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }

  Future<int> updateGrocery(Grocery grocery) => (db.update(
    db.groceriesTable,
  )..where((g) => g.id.equals(grocery.id))).write(grocery.toUpdateCompanion());

  Future<void> setGroceryCompleted(int id, {required bool completed}) async {
    await (db.update(db.groceriesTable)..where((g) => g.id.equals(id))).write(
      GroceriesTableCompanion(
        completed: Value(completed),
        updatedAt: Value(clock.now()),
      ),
    );
  }

  /// Update the `order` column of each grocery in the database.
  Future<void> reorderGroceries({
    required int id,
    required GroceryListId listId,
    required int oldIndex,
    required int newIndex,
  }) async {
    if (oldIndex == newIndex) return;

    await db.transaction(() async {
      if (oldIndex < newIndex) {
        // Moving down: shift intermediate items UP (position - 1), including
        // newIndex itself
        await (db.update(db.groceriesTable)..where(
              (g) =>
                  g.listId.equals(listId) &
                  g.order.isBiggerThanValue(oldIndex) &
                  g.order.isSmallerOrEqualValue(newIndex),
            ))
            .write(
              GroceriesTableCompanion.custom(
                order: db.groceriesTable.order - const Constant(1),
              ),
            );
      } else {
        // Moving up: shift intermediate items DOWN (position + 1), including
        // newIndex itself
        await (db.update(db.groceriesTable)..where(
              (g) =>
                  g.listId.equals(listId) &
                  g.order.isBiggerOrEqualValue(newIndex) &
                  g.order.isSmallerThanValue(oldIndex),
            ))
            .write(
              GroceriesTableCompanion.custom(
                order: db.groceriesTable.order + const Constant(1),
              ),
            );
      }

      // Set the target item to its final position
      await (db.update(db.groceriesTable)..where((g) => g.id.equals(id))).write(
        GroceriesTableCompanion.custom(order: Constant(newIndex)),
      );
    });
  }

  Future<int> addGrocery(Grocery grocery) => db
      .into(db.groceriesTable)
      .insert(grocery.toInsertCompanion(createdAt: clock.now()));

  Future<void> addGroceries(List<Grocery> groceries) async {
    if (groceries.isEmpty) return;

    final now = clock.now();
    await db.batch((batch) {
      batch.insertAll(db.groceriesTable, [
        for (final grocery in groceries)
          grocery.toInsertCompanion(createdAt: now),
      ]);
    });
  }

  Future<void> deleteGrocery({
    required int id,
    required GroceryListId listId,
    required int order,
  }) async {
    await db.transaction(() async {
      // Delete the specified entry
      await (db.delete(db.groceriesTable)..where((g) => g.id.equals(id))).go();

      // Shift all subsequent items down by 1 to fill the gap
      await (db.update(db.groceriesTable)..where(
            (g) => g.listId.equals(listId) & g.order.isBiggerThanValue(order),
          ))
          .write(
            GroceriesTableCompanion.custom(
              order: db.groceriesTable.order - const Constant(1),
            ),
          );
    });
  }

  Future<void> clearGroceries(GroceryListId listId) async {
    await (db.delete(
      db.groceriesTable,
    )..where((g) => g.listId.equals(listId))).go();
  }

  Future<void> addRecentSearch(String query) async {
    await db
        .into(db.recentSearchesTable)
        .insertOnConflictUpdate(
          RecentSearchesTableCompanion.insert(
            query: query,
            timestamp: clock.now(),
          ),
        );
  }

  Future<void> addRecentSearches(Iterable<String> queries) async {
    final unique = queries.toSet();
    if (unique.isEmpty) return;

    final now = clock.now();
    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(db.recentSearchesTable, [
        for (final query in unique)
          RecentSearchesTableCompanion.insert(query: query, timestamp: now),
      ]);
    });
  }

  Future<void> deleteRecentSearch(String query) async {
    await (db.delete(
      db.recentSearchesTable,
    )..where((s) => s.query.equals(query))).go();
  }

  Future<void> mergeRemoteItems(List<Grocery> incoming) async {
    if (incoming.isEmpty) return;

    // Deduplicate incoming items by id, keeping the latest edit.
    final latestIncoming = <int, Grocery>{};
    for (final remote in incoming) {
      final prev = latestIncoming[remote.id];
      if (prev == null || remote.updatedAt > prev.updatedAt) {
        latestIncoming[remote.id] = remote;
      }
    }

    await db.transaction(() async {
      final existingRows = await (db.select(
        db.groceriesTable,
      )..where((g) => g.id.isIn(latestIncoming.keys))).get();
      final localById = {for (final row in existingRows) row.id: row};

      final toInsert = <GroceriesTableCompanion>[];
      final toUpdate = <(int, GroceriesTableCompanion)>[];

      for (final remote in latestIncoming.values) {
        final local = localById[remote.id];
        // Insert if unseen, or overwrite only if the incoming edit is newer
        if (local == null) {
          toInsert.add(
            remote.toInsertCompanion(
              id: Value(remote.id),
              createdAt: remote.updatedAt,
            ),
          );
        } else if (remote.updatedAt > local.updatedAt) {
          toUpdate.add((remote.id, remote.toUpdateCompanion()));
        }
      }

      if (toInsert.isEmpty && toUpdate.isEmpty) return;

      await db.batch((batch) {
        if (toInsert.isNotEmpty) {
          batch.insertAll(db.groceriesTable, toInsert);
        }
        for (final (id, companion) in toUpdate) {
          batch.update(
            db.groceriesTable,
            companion,
            where: (g) => g.id.equals(id),
          );
        }
      });
    });
  }
}

extension on Grocery {
  GroceriesTableCompanion toInsertCompanion({
    required DateTime createdAt,
    Value<int> id = const Value.absent(),
  }) {
    return GroceriesTableCompanion.insert(
      id: id,
      listId: listId,
      order: order,
      name: name,
      completed: completed,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  GroceriesTableCompanion toUpdateCompanion() {
    return GroceriesTableCompanion(
      listId: Value(listId),
      order: Value(order),
      name: Value(name),
      completed: Value(completed),
      updatedAt: Value(updatedAt),
    );
  }
}
