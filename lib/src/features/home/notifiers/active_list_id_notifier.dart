import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/mixins/initializable_notifier.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/core/shared_prefs/shared_prefs.dart';

const defaultShoppingListId = GroceryListId(0);

final activeListIdNotifierProvider =
    NotifierProvider<ActiveListIdNotifier, GroceryListId>(
      ActiveListIdNotifier.new,
    );

class ActiveListIdNotifier extends Notifier<GroceryListId>
    with InitializableNotifier {
  static const _activeListIdKey = SharedPrefsKey.activeListId;

  @override
  GroceryListId build() {
    initOnBuild();
    return defaultShoppingListId;
  }

  @override
  Future<void> performInit() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final savedId = prefs.getInt(_activeListIdKey.key);
    if (savedId != null) {
      state = GroceryListId(savedId);
    }
  }

  Future<void> select(GroceryListId id) async {
    if (id == state) return;

    state = id;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setInt(_activeListIdKey.key, id);
  }
}
