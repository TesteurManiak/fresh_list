import 'dart:developer';

import 'package:drift/drift.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.drift.dart';

class AppMigrationStrategy(final AppDatabase db) extends MigrationStrategy {
  @override
  OnCreate get onCreate => _onCreate;

  @override
  OnUpgrade get onUpgrade => _onUpgrade;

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

    if (from < 2) {
      await _seedDefaultShoppingList();
    }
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
    await db
        .into(db.shoppingListsTable)
        .insert(
          ShoppingListsTableCompanion.insert(
            id: const Value(0),
            name: AppConstants.appName,
          ),
          mode: .insertOrIgnore,
        );
  }
}
