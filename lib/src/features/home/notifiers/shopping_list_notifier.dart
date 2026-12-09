import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';

export 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart'
    show defaultShoppingListId;

final shoppingListNotifierProvider =
    StreamNotifierProvider.autoDispose<ShoppingListNotifier, GroceryList>(
      ShoppingListNotifier.new,
    );

class ShoppingListNotifier extends StreamNotifier<GroceryList> {
  @override
  Stream<GroceryList> build() {
    final activeId = ref.watch(activeListIdNotifierProvider);
    final datasource = ref.watch(homeLocalDatasourceProvider);

    return datasource.watchShoppingList(activeId).map((list) {
      if (list != null) return list;

      // Recover if the persisted active list ID no longer exists in the DB.
      unawaited(_recoverMissingList(activeId));
      return GroceryList(id: activeId, name: AppConstants.appName);
    });
  }

  Future<void> _recoverMissingList(GroceryListId missingId) async {
    final firstId = await ref
        .read(homeLocalDatasourceProvider)
        .getFirstShoppingListId();
    if (firstId != null && firstId != missingId) {
      await ref.read(activeListIdNotifierProvider.notifier).select(firstId);
    }
  }

  Future<void> rename(String name) async {
    final trimmed = name.trim();
    final newName = trimmed.isEmpty ? AppConstants.appName : trimmed;
    final activeId = ref.read(activeListIdNotifierProvider);
    final current = state.value;
    if (current != null) {
      if (current.name == newName) return;
      state = AsyncData(current.copyWith(name: newName));
    }

    await ref
        .read(homeLocalDatasourceProvider)
        .renameShoppingList(activeId, newName);
  }
}
