import 'package:drift/drift.dart';
import 'package:fresh_list/src/core/database/groceries_table.drift.dart';
import 'package:fresh_list/src/core/database/mixins/audit.dart';
import 'package:fresh_list/src/core/database/shopping_lists_table.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/core/models/id.dart';

@TableIndex(name: 'grocery_index', columns: {#listId, #order})
class GroceriesTable extends Table with Audit {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId =>
      integer().references(ShoppingListsTable, #id, onDelete: .cascade)();
  IntColumn get order => integer()();
  TextColumn get name => text()();
  BoolColumn get completed => boolean()();
}

extension DbGroceriesExt on GroceriesTableData {
  Grocery toEntity() => Grocery(
    id: IntId(id),
    listId: IntId(listId),
    order: order,
    name: name,
    completed: completed,
    updatedAt: updatedAt,
  );
}
