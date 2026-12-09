import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_list_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('pre-fills shopping_lists_table with id 0 and AppConstants.appName',
      () async {
    final rows = await db.select(db.shoppingListsTable).get();

    expect(rows, hasLength(1));
    expect(rows.single.id, 0);
    expect(rows.single.name, AppConstants.appName);
  });

  test('loads and persists renamed shopping list title', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    container.listen(shoppingListNotifierProvider, (_, _) {});

    final initial = await container.read(shoppingListNotifierProvider.future);
    expect(
      initial,
      const GroceryList(
        id: defaultShoppingListId,
        name: AppConstants.appName,
      ),
    );

    await container
        .read(shoppingListNotifierProvider.notifier)
        .rename('  Weekend Groceries  ');

    final rows = await db.select(db.shoppingListsTable).get();
    expect(rows, hasLength(1));
    expect(rows.single.id, 0);
    expect(rows.single.name, 'Weekend Groceries');

    // Verify persistence across a fresh ProviderContainer
    final secondContainer = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(secondContainer.dispose);
    secondContainer.listen(shoppingListNotifierProvider, (_, _) {});

    final reloaded = await secondContainer.read(
      shoppingListNotifierProvider.future,
    );
    expect(reloaded.name, 'Weekend Groceries');
  });

  test('falls back to AppConstants.appName when renamed to blank', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    container.listen(shoppingListNotifierProvider, (_, _) {});

    await container.read(shoppingListNotifierProvider.future);
    await container
        .read(shoppingListNotifierProvider.notifier)
        .rename('Custom List');
    await container.read(shoppingListNotifierProvider.notifier).rename('   ');

    final row = await db.select(db.shoppingListsTable).getSingle();
    expect(row.name, AppConstants.appName);
  });
}
