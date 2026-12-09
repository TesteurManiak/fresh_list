import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<bool> deleteList(GroceryListId id) async {
    final previous = state.value;
    final didOptimisticallyRemove = previous != null && previous.length > 1;
    if (didOptimisticallyRemove) {
      state = AsyncData(previous.removeWhere((s) => s.list.id == id));
    }

    try {
      final fallbackId = await ref
          .read(homeLocalDatasourceProvider)
          .deleteShoppingList(id);
      if (fallbackId == null) {
        if (didOptimisticallyRemove && ref.mounted) {
          state = AsyncData(previous);
        }
        return false;
      }

      if (ref.mounted && id == ref.read(activeListIdNotifierProvider)) {
        await ref
            .read(activeListIdNotifierProvider.notifier)
            .select(fallbackId);
      }
      return true;
    } catch (_) {
      if (didOptimisticallyRemove && ref.mounted) {
        state = AsyncData(previous);
      }
      rethrow;
    }
  }
}
