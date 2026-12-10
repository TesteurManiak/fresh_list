import 'package:drift/drift.dart';
import 'package:fresh_list/src/core/database/mixins/audit.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.drift.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';

class ShoppingListsTable extends Table with Audit {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

extension DbShoppingListsExt on ShoppingListsTableData {
  GroceryList toEntity() => GroceryList(id: GroceryListId(id), name: name);
}
