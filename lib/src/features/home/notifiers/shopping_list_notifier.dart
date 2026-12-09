import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';

const defaultShoppingListId = GroceryListId(0);

final shoppingListNotifierProvider =
    StreamNotifierProvider.autoDispose<ShoppingListNotifier, GroceryList>(
      ShoppingListNotifier.new,
    );

class ShoppingListNotifier extends StreamNotifier<GroceryList> {
  @override
  Stream<GroceryList> build() => ref
      .watch(homeLocalDatasourceProvider)
      .watchShoppingList(defaultShoppingListId)
      .map(
        (list) =>
            list ??
            const GroceryList(
              id: defaultShoppingListId,
              name: AppConstants.appName,
            ),
      );

  Future<void> rename(String name) async {
    final trimmed = name.trim();
    final newName = trimmed.isEmpty ? AppConstants.appName : trimmed;
    final current = state.value;
    if (current != null) {
      if (current.name == newName) return;
      state = AsyncData(current.copyWith(name: newName));
    }

    await ref
        .read(homeLocalDatasourceProvider)
        .renameShoppingList(defaultShoppingListId, newName);
  }
}
