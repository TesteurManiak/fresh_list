import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/clock.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/grocery_list_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_list_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_lists_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<ProviderContainer> createContainer() async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(activeListIdNotifierProvider.notifier).init();
    container
      ..listen(shoppingListsNotifierProvider, (_, _) {})
      ..listen(shoppingListNotifierProvider, (_, _) {})
      ..listen(groceryListNotifierProvider, (_, _) {});
    return container;
  }

  test('persists and restores active list id across containers', () async {
    final container = await createContainer();
    expect(container.read(activeListIdNotifierProvider), defaultShoppingListId);

    final newListId = await container
        .read(shoppingListsNotifierProvider.notifier)
        .createList('Weekend Market');

    expect(newListId, isNotNull);
    expect(container.read(activeListIdNotifierProvider), newListId);

    final activeList = await container.read(
      shoppingListNotifierProvider.future,
    );
    expect(activeList.id, newListId);
    expect(activeList.name, 'Weekend Market');

    // Simulate app relaunch with a fresh ProviderContainer.
    final relaunched = await createContainer();
    expect(relaunched.read(activeListIdNotifierProvider), newListId);

    final restoredList = await relaunched.read(
      shoppingListNotifierProvider.future,
    );
    expect(restoredList.id, newListId);
    expect(restoredList.name, 'Weekend Market');
  });

  test('recovers to first available list if persisted id is missing', () async {
    SharedPreferences.setMockInitialValues({'SPFreshList_activeListId': 999});

    final container = await createContainer();
    expect(
      container.read(activeListIdNotifierProvider),
      const GroceryListId(999),
    );

    await container.read(shoppingListNotifierProvider.future);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(activeListIdNotifierProvider), defaultShoppingListId);
  });

  test('isolates groceries per list across CRUD and reorder', () async {
    final container = await createContainer();
    final now = container.read(appClockProvider).now();

    await container.read(groceryListNotifierProvider.future);
    await container
        .read(groceryListNotifierProvider.notifier)
        .createGrocery(
          Grocery(
            id: const GroceryId(0),
            name: 'Apples',
            updatedAt: now,
            order: 0,
          ),
        );
    await container
        .read(groceryListNotifierProvider.notifier)
        .createGrocery(
          Grocery(
            id: const GroceryId(0),
            name: 'Bread',
            updatedAt: now,
            order: 1,
          ),
        );

    final listB = await container
        .read(shoppingListsNotifierProvider.notifier)
        .createList('Hardware');
    expect(listB, isNotNull);

    final listBGroceriesInitial = await container.read(
      groceryListNotifierProvider.future,
    );
    expect(listBGroceriesInitial, isEmpty);

    await container
        .read(groceryListNotifierProvider.notifier)
        .createGrocery(
          Grocery(
            id: const GroceryId(0),
            name: 'Nails',
            updatedAt: now,
            order: 0,
          ),
        );

    final listBGroceries = await container.read(
      groceryListNotifierProvider.future,
    );
    expect(listBGroceries.map((g) => g.name).toList(), ['Nails']);

    // Switch back to default list and verify its items and order are intact.
    await container
        .read(activeListIdNotifierProvider.notifier)
        .select(defaultShoppingListId);
    final listAGroceries = await container.read(
      groceryListNotifierProvider.future,
    );
    expect(listAGroceries.map((g) => g.name).toList(), ['Apples', 'Bread']);

    // Reorder in List A and clear List A without affecting List B.
    await container.read(groceryListNotifierProvider.notifier).reorder(0, 1);
    final reorderedA = await container.read(groceryListNotifierProvider.future);
    expect(reorderedA.map((g) => g.name).toList(), ['Bread', 'Apples']);

    await container.read(groceryListNotifierProvider.notifier).clearGroceries();
    final clearedA = await container.read(groceryListNotifierProvider.future);
    expect(clearedA, isEmpty);

    await container.read(activeListIdNotifierProvider.notifier).select(listB!);
    final intactB = await container.read(groceryListNotifierProvider.future);
    expect(intactB.map((g) => g.name).toList(), ['Nails']);
  });

  test(
    'deleteList switches active list and prevents deleting last list',
    () async {
    final container = await createContainer();
    await container.read(shoppingListsNotifierProvider.future);

    // Cannot delete the only remaining list.
    final deletedOnly = await container
        .read(shoppingListsNotifierProvider.notifier)
        .deleteList(defaultShoppingListId);
    expect(deletedOnly, isFalse);

    final secondId = await container
        .read(shoppingListsNotifierProvider.notifier)
        .createList('Party');
    expect(secondId, isNotNull);
    expect(container.read(activeListIdNotifierProvider), secondId);

    final deletedSecond = await container
        .read(shoppingListsNotifierProvider.notifier)
        .deleteList(secondId!);
    expect(deletedSecond, isTrue);
    expect(container.read(activeListIdNotifierProvider), defaultShoppingListId);

    await Future<void>.delayed(Duration.zero);
    final summaries = await container.read(
      shoppingListsNotifierProvider.future,
    );
    expect(summaries, hasLength(1));
    expect(summaries.single.list.id, defaultShoppingListId);
    expect(summaries.single.list.name, AppConstants.appName);
  });

  test('concurrent deletions never delete the last remaining list', () async {
    final container = await createContainer();
    await container.read(shoppingListsNotifierProvider.future);

    final secondId = await container
        .read(shoppingListsNotifierProvider.notifier)
        .createList('Concurrent');
    expect(secondId, isNotNull);

    final notifier = container.read(shoppingListsNotifierProvider.notifier);
    final results = await Future.wait([
      notifier.deleteList(defaultShoppingListId),
      notifier.deleteList(secondId!),
    ]);

    expect(results.where((deleted) => deleted), hasLength(1));

    await Future<void>.delayed(Duration.zero);
    final remaining = await container.read(
      shoppingListsNotifierProvider.future,
    );
    expect(remaining, hasLength(1));
  });
}
