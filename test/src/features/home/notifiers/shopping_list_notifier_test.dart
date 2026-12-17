import 'package:dart_prop_test_experiment/dart_prop_test_experiment.dart';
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

  test(
    'pre-fills shopping_lists_table with id 0 and AppConstants.appName',
    () async {
      final rows = await db.select(db.shoppingListsTable).get();

      expect(rows, hasLength(1));
      expect(rows.single.id, 0);
      expect(rows.single.name, AppConstants.appName);
    },
  );

  test('loads and persists renamed shopping list title across containers',
      () async {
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

    // Verify persistence across a fresh ProviderContainer.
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

  test('rename trims and persists arbitrary non-blank names', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    container.listen(shoppingListNotifierProvider, (_, _) {});
    await container.read(shoppingListNotifierProvider.future);

    final nonBlankStrategy = stringStrategy(
      minLength: 1,
      maxLength: 60,
    ).where((s) => s.trim().isNotEmpty);

    await forAll(
      nonBlankStrategy,
      (raw) async {
        await container.read(shoppingListNotifierProvider.notifier).rename(raw);
        final expected = raw.trim();

        final stateValue = container
            .read(shoppingListNotifierProvider)
            .requireValue;
        expect(stateValue.name, equals(expected));

        final row = await db.select(db.shoppingListsTable).getSingle();
        expect(row.name, equals(expected));
      },
      iterations: 40,
    );
  });

  test('rename falls back to AppConstants.appName on blank strings', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    container.listen(shoppingListNotifierProvider, (_, _) {});
    await container.read(shoppingListNotifierProvider.future);

    final blankStrategy = stringStrategy(
      maxLength: 20,
      charset: ' \t\n\r',
    );

    await forAll(
      blankStrategy,
      (blank) async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        await notifier.rename('Custom List');
        await notifier.rename(blank);

        final stateValue = container
            .read(shoppingListNotifierProvider)
            .requireValue;
        expect(stateValue.name, equals(AppConstants.appName));

        final row = await db.select(db.shoppingListsTable).getSingle();
        expect(row.name, equals(AppConstants.appName));
      },
      iterations: 40,
    );
  });
}
