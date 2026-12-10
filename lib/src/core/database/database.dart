import 'dart:io' as io;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/database/database.drift.dart';
import 'package:fresh_list/src/core/database/groceries_table.dart';
import 'package:fresh_list/src/core/database/migrations/migrations.dart';
import 'package:fresh_list/src/core/database/recent_searches_table.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

@DriftDatabase(
  tables: [ShoppingListsTable, GroceriesTable, RecentSearchesTable],
)
class AppDatabase extends $AppDatabase {
  new([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => AppMigrationStrategy(this);

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = io.File(p.join(dir.path, 'appdb.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}

final appDatabaseProvider = Provider<AppDatabase>((_) => AppDatabase());
