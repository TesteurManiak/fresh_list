import 'dart:developer';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/database/groceries_table.drift.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.drift.dart';

class AppMigrationStrategy(final AppDatabase db) extends MigrationStrategy {
  @override
  OnCreate get onCreate => _onCreate;

  @override
  OnUpgrade get onUpgrade => _onUpgrade;

  @override
  OnBeforeOpen get beforeOpen => _beforeOpen;

  Future<void> _onCreate(Migrator m) async {
    await m.createAll();
    await _seedDefaultShoppingList();
  }

  Future<void> _onUpgrade(Migrator m, int from, int to) async {
    log('Migrating database from $from to $to', name: 'drift');

    // Downgrade
    if (from > to) {
      await _resetDatabase(m);
      return;
    }

    if (from < 2) await migrateV1ToV2();
    if (from < 3) await migrateV2ToV3(m);
    if (from < 4) await migrateV3ToV4(m);
  }

  Future<void> migrateV1ToV2() {
    // Raw SQL so v1 -> v3 upgrades work before v3 adds audit columns.
    return db.customStatement(
      'INSERT OR IGNORE INTO shopping_lists_table (id, name) VALUES (0, ?)',
      [AppConstants.appName],
    );
  }

  Future<void> migrateV2ToV3(Migrator m) async {
    final now = Variable<DateTime>(clock.now());
    await m.alterTable(
      TableMigration(
        db.shoppingListsTable,
        columnTransformer: {
          db.shoppingListsTable.createdAt: now,
          db.shoppingListsTable.updatedAt: now,
        },
        newColumns: [
          db.shoppingListsTable.createdAt,
          db.shoppingListsTable.updatedAt,
          db.shoppingListsTable.deletedAt,
        ],
      ),
    );
    await m.alterTable(
      TableMigration(
        db.groceriesTable,
        columnTransformer: {
          db.groceriesTable.createdAt: db.groceriesTable.updatedAt,
        },
        newColumns: [db.groceriesTable.createdAt],
      ),
    );
  }

  Future<void> migrateV3ToV4(Migrator m) async {
    await db.customStatement('DROP INDEX IF EXISTS grocery_index');
    await m.createIndex(groceryIndex);
  }

  Future<void> _beforeOpen(OpeningDetails details) async {
    await db.customStatement('PRAGMA foreign_keys = ON');
  }

  Future<void> _resetDatabase(Migrator m) async {
    log('Resetting database', name: 'drift');

    final allSchemaEntities = m.database.allSchemaEntities;
    for (final entity in allSchemaEntities) {
      await m.drop(entity);
    }

    await _onCreate(m);
  }

  Future<void> _seedDefaultShoppingList() async {
    final now = clock.now();
    await db
        .into(db.shoppingListsTable)
        .insert(
          ShoppingListsTableCompanion.insert(
            id: const Value(0),
            name: AppConstants.appName,
            createdAt: now,
            updatedAt: now,
          ),
          mode: .insertOrIgnore,
        );
  }
}
