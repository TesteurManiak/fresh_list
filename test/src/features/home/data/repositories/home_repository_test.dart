import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/clock.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/core/sharing/shared_grocery_list_codec.dart';
import 'package:fresh_list/src/features/home/data/repositories/home_repository.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/grocery_list_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeRepository', () {
    late AppDatabase db;
    late int tick;
    late Clock advancingClock;
    late HomeLocalDataSource dataSource;
    late HomeRepository repository;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      tick = 0;
      advancingClock = Clock(() {
        tick++;
        return DateTime(2026).add(Duration(seconds: tick));
      });
      dataSource = HomeLocalDataSource(db: db, clock: advancingClock);
      repository = HomeRepository(localDataSource: dataSource);
    });

    tearDown(() => db.close());

    test('writes through groceries and recent searches across single, batch, '
        'and update calls', () async {
      const nameStrategy = StringStrategy.alphanumeric(
        minLength: 1,
        maxLength: 20,
      );
      final inputStrategy = combine3(
        nameStrategy,
        listStrategy(nameStrategy, maxLength: 5),
        nameStrategy,
      );

      await forAll(inputStrategy, (input) async {
        final (singleName, batchNames, updatedName) = input;
        await db.delete(db.groceriesTable).go();
        await db.delete(db.recentSearchesTable).go();

        await repository.addGrocery(
          Grocery(
            id: const GroceryId(0),
            order: 0,
            name: singleName,
            updatedAt: DateTime(2026),
          ),
        );

        // Empty batch is a safe no-op.
        await repository.addGroceries(const []);

        await repository.addGroceries([
          for (var i = 0; i < batchNames.length; i++)
            Grocery(
              id: const GroceryId(0),
              order: i + 1,
              name: batchNames[i],
              updatedAt: DateTime(2026),
            ),
        ]);

        final inserted = await dataSource
            .watchGroceries(defaultShoppingListId)
            .first;
        expect(
          inserted.map((g) => g.name).toList(),
          equals([singleName, ...batchNames]),
        );

        final target = inserted.first;
        await repository.updateGrocery(
          target.copyWith(
            name: updatedName,
            completed: !target.completed,
            updatedAt: DateTime(2026, 1, 2),
          ),
        );

        final afterUpdate = await dataSource
            .watchGroceries(defaultShoppingListId)
            .first;
        expect(afterUpdate.first.name, equals(updatedName));
        expect(afterUpdate.first.completed, equals(!target.completed));
        expect(
          afterUpdate.skip(1).map((g) => g.name).toList(),
          equals(batchNames),
        );

        final searchRows = await db.select(db.recentSearchesTable).get();
        expect(
          searchRows.map((r) => r.query).toSet(),
          equals({singleName, ...batchNames, updatedName}),
        );
      }, iterations: 40);
    });
  });

  group('GroceryListNotifier.importGroceries', () {
    test(
      'deduplicates case-insensitively, preserves existing order, and writes '
      'recent searches',
      () async {
        final poolItemStrategy = combine2(
          elementOf(const [
            'Milk',
            'milk',
            'MILK',
            'Eggs',
            'eggs',
            'Bread',
            'Café',
            'café',
          ]),
          boolStrategy(),
        ).map((pair) => (name: pair.$1, completed: pair.$2));

        final inputStrategy = combine2(
          listStrategy(poolItemStrategy, maxLength: 6),
          listStrategy(poolItemStrategy, maxLength: 8),
        );

        await forAll(inputStrategy, (input) async {
          final (rawInitial, incoming) = input;
          SharedPreferences.setMockInitialValues({});

          final fixedClock = Clock.fixed(DateTime(2026));
          final db = AppDatabase(NativeDatabase.memory());
          final dataSource = HomeLocalDataSource(db: db, clock: fixedClock);

          // Seed a valid deduplicated initial list.
          final initialSeen = <String>{};
          final initial = <SharedGrocery>[
            for (final item in rawInitial)
              if (initialSeen.add(item.name.toLowerCase())) item,
          ];

          await dataSource.addGroceries([
            for (var i = 0; i < initial.length; i++)
              Grocery(
                id: const GroceryId(0),
                order: i,
                name: initial[i].name,
                completed: initial[i].completed,
                updatedAt: fixedClock.now(),
              ),
          ]);

          final container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              appClockProvider.overrideWithValue(fixedClock),
            ],
          );

          try {
            container.listen(groceryListNotifierProvider, (_, _) {});
            await container.read(activeListIdNotifierProvider.notifier).init();
            await container.read(groceryListNotifierProvider.future);

            final seenLower = {
              for (final item in initial) item.name.toLowerCase(),
            };
            final expectedAdded = <SharedGrocery>[
              for (final item in incoming)
                if (seenLower.add(item.name.toLowerCase())) item,
            ];

            final addedCount = await container
                .read(groceryListNotifierProvider.notifier)
                .importGroceries(incoming.lock);
            expect(addedCount, equals(expectedAdded.length));

            final expectedAll = [...initial, ...expectedAdded];
            final stateItems = container
                .read(groceryListNotifierProvider)
                .requireValue;
            final persistedItems = await dataSource
                .watchGroceries(defaultShoppingListId)
                .first;

            for (final list in [stateItems.toList(), persistedItems]) {
              expect(list.map((g) => g.order).toList(), [
                for (var i = 0; i < expectedAll.length; i++) i,
              ]);
              expect(
                list
                    .map((g) => (name: g.name, completed: g.completed))
                    .toList(),
                equals(expectedAll),
              );
              final lowerNames = list.map((g) => g.name.toLowerCase()).toList();
              expect(lowerNames.toSet(), hasLength(lowerNames.length));
            }

            final searchRows = await db.select(db.recentSearchesTable).get();
            expect(
              searchRows.map((r) => r.query).toSet(),
              equals({for (final item in expectedAdded) item.name}),
            );
          } finally {
            container.dispose();
            await db.close();
          }
        }, iterations: 35);
      },
    );
  });
}
