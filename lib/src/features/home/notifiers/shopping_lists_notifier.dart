import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';

final shoppingListsNotifierProvider =
    StreamNotifierProvider.autoDispose<
      ShoppingListsNotifier,
      IList<GroceryListSummary>
    >(ShoppingListsNotifier.new);

class ShoppingListsNotifier extends StreamNotifier<IList<GroceryListSummary>> {
  @override
  Stream<IList<GroceryListSummary>> build() =>
      ref.watch(homeLocalDatasourceProvider).watchShoppingLists();

  Future<GroceryListId?> createList(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;

    final newId = await ref
        .read(homeLocalDatasourceProvider)
        .createShoppingList(trimmed);
    await ref.read(activeListIdNotifierProvider.notifier).select(newId);
    return newId;
  }

  Future<void> renameList(GroceryListId id, String name) async {
    final trimmed = name.trim();
    final newName = trimmed.isEmpty ? AppConstants.appName : trimmed;

    await ref
        .read(homeLocalDatasourceProvider)
        .renameShoppingList(id, newName);
  }

  Future<bool> deleteList(GroceryListId id) async {
    final lists = await ref
        .read(homeLocalDatasourceProvider)
        .watchShoppingLists()
        .first;
    if (lists.length <= 1) return false;

    final activeId = ref.read(activeListIdNotifierProvider);
    if (id == activeId) {
      final index = lists.indexWhere((s) => s.list.id == id);
      final fallbackIndex = index > 0 ? index - 1 : 1;
      final fallbackId = lists[fallbackIndex].list.id;
      await ref.read(activeListIdNotifierProvider.notifier).select(fallbackId);
    }

    await ref.read(homeLocalDatasourceProvider).deleteShoppingList(id);
    return true;
  }
}
