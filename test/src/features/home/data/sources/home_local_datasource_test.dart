import 'package:clock/clock.dart';
import 'package:dart_prop_test_experiment/dart_prop_test_experiment.dart';
import 'package:drift/drift.dart'
    show OrderingTerm, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/database/groceries_table.drift.dart';
import 'package:fresh_list/src/core/database/recent_searches_table.drift.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';

typedef _GroceryModel = List<({String name, bool completed})>;

class _GroceryDatasourceSut {
  new()
    : db = AppDatabase(NativeDatabase.memory()),
      clock = Clock.fixed(DateTime(2026)) {
    dataSource = HomeLocalDataSource(db: db, clock: clock);
  }

  final AppDatabase db;
  final Clock clock;
  late final HomeLocalDataSource dataSource;
}

@immutable
class _AddGroceryCommand
    extends PropertyCommand<_GroceryDatasourceSut, _GroceryModel> {
  const new(this.name, {required this.completed});

  final String name;
  final bool completed;

  @override
  String get description => 'Add("$name", completed: $completed)';

  @override
  _GroceryModel updateModel(_GroceryModel model) =>
      List.unmodifiable([...model, (name: name, completed: completed)]);

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _GroceryModel updatedModel,
  ) async {
    await sut.dataSource.addGrocery(
      Grocery(
        id: const GroceryId(0),
        order: updatedModel.length - 1,
        name: name,
        completed: completed,
        updatedAt: sut.clock.now(),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _AddGroceryCommand &&
      other.name == name &&
      other.completed == completed;

  @override
  int get hashCode => Object.hash(_AddGroceryCommand, name, completed);
}

@immutable
class _ReorderGroceryCommand
    extends PropertyCommand<_GroceryDatasourceSut, _GroceryModel> {
  const new(this.oldIndex, this.newIndex);

  final int oldIndex;
  final int newIndex;

  @override
  String get description => 'Reorder($oldIndex -> $newIndex)';

  @override
  bool precondition(_GroceryModel model) =>
      oldIndex >= 0 &&
      oldIndex < model.length &&
      newIndex >= 0 &&
      newIndex < model.length;

  @override
  _GroceryModel updateModel(_GroceryModel model) {
    if (oldIndex == newIndex) return model;
    final next = [...model];
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    return List.unmodifiable(next);
  }

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _GroceryModel updatedModel,
  ) async {
    if (oldIndex == newIndex) return;
    final items = await sut.dataSource
        .watchGroceries(defaultShoppingListId)
        .first;
    await sut.dataSource.reorderGroceries(
      id: items[oldIndex].id,
      listId: defaultShoppingListId,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _ReorderGroceryCommand &&
      other.oldIndex == oldIndex &&
      other.newIndex == newIndex;

  @override
  int get hashCode => Object.hash(_ReorderGroceryCommand, oldIndex, newIndex);
}

@immutable
class _ToggleGroceryCommand
    extends PropertyCommand<_GroceryDatasourceSut, _GroceryModel> {
  const new(this.index);

  final int index;

  @override
  String get description => 'Toggle($index)';

  @override
  bool precondition(_GroceryModel model) => index >= 0 && index < model.length;

  @override
  _GroceryModel updateModel(_GroceryModel model) {
    final next = [...model];
    final target = next[index];
    next[index] = (name: target.name, completed: !target.completed);
    return List.unmodifiable(next);
  }

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _GroceryModel updatedModel,
  ) async {
    final items = await sut.dataSource
        .watchGroceries(defaultShoppingListId)
        .first;
    final target = items[index];
    await sut.dataSource.setGroceryCompleted(
      target.id,
      completed: !target.completed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _ToggleGroceryCommand && other.index == index;

  @override
  int get hashCode => Object.hash(_ToggleGroceryCommand, index);
}

@immutable
class _DeleteGroceryCommand
    extends PropertyCommand<_GroceryDatasourceSut, _GroceryModel> {
  const new(this.index);

  final int index;

  @override
  String get description => 'Delete($index)';

  @override
  bool precondition(_GroceryModel model) => index >= 0 && index < model.length;

  @override
  _GroceryModel updateModel(_GroceryModel model) =>
      List.unmodifiable([...model]..removeAt(index));

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _GroceryModel updatedModel,
  ) async {
    final items = await sut.dataSource
        .watchGroceries(defaultShoppingListId)
        .first;
    final target = items[index];
    await sut.dataSource.deleteGrocery(
      id: target.id,
      listId: defaultShoppingListId,
      order: target.order,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _DeleteGroceryCommand && other.index == index;

  @override
  int get hashCode => Object.hash(_DeleteGroceryCommand, index);
}

@immutable
class _ClearGroceriesCommand
    extends PropertyCommand<_GroceryDatasourceSut, _GroceryModel> {
  const new();

  @override
  String get description => 'Clear()';

  @override
  bool precondition(_GroceryModel model) => model.isNotEmpty;

  @override
  _GroceryModel updateModel(_GroceryModel model) =>
      const <({String name, bool completed})>[];

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _GroceryModel updatedModel,
  ) async {
    await sut.dataSource.clearGroceries(defaultShoppingListId);
  }

  @override
  bool operator ==(Object other) => other is _ClearGroceriesCommand;

  @override
  int get hashCode => (_ClearGroceriesCommand).hashCode;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('HomeLocalDataSource', () {
    late AppDatabase db;
    late HomeLocalDataSource dataSource;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      dataSource = HomeLocalDataSource(
        db: db,
        clock: Clock.fixed(DateTime(2026)),
      );
    });

    tearDown(() => db.close());

    test(
      'watchRecentSearches escapes SQL LIKE wildcards and orders by recency',
      () async {
        const wildcardCharset = r'abAB12%_\ ';
        final historyStrategy = listStrategy(
          stringStrategy(minLength: 1, maxLength: 12, charset: wildcardCharset),
          maxLength: 10,
        );
        final needleStrategy = stringStrategy(
          minLength: 1,
          maxLength: 5,
          charset: wildcardCharset,
        );

        await forAll(
          combine2(historyStrategy, needleStrategy),
          (input) async {
            final (rawHistory, needle) = input;
            await db.delete(db.recentSearchesTable).go();

            final uniqueHistory = <String>[];
            final seen = <String>{};
            for (final query in rawHistory) {
              if (seen.add(query)) {
                uniqueHistory.add(query);
              }
            }

            for (var i = 0; i < uniqueHistory.length; i++) {
              await db.into(db.recentSearchesTable).insert(
                    RecentSearchesTableCompanion.insert(
                      query: uniqueHistory[i],
                      timestamp: DateTime(2026, 1, 1, 0, i),
                    ),
                  );
            }

            final actual = await dataSource.watchRecentSearches(needle).first;
            final lowerNeedle = needle.toLowerCase();
            final expected = uniqueHistory.reversed
                .where((q) => q.toLowerCase().contains(lowerNeedle))
                .take(kMaxRecentSearches)
                .toList();

            expect(actual.map((r) => r.query).toList(), equals(expected));
          },
          iterations: 40,
        );
      },
    );

    test(
      'mergeRemoteItems applies Last-Write-Wins and batch deduplication',
      () async {
        final baseTime = DateTime(2026, 6);
        final localCreatedAt = DateTime(2026);
        final itemFieldsStrategy = combine4(
          stringStrategy(minLength: 1, maxLength: 20),
          elementOf([false, true]),
          intStrategy(min: 0, max: 20),
          intStrategy(min: 0, max: 15),
        );

        final localMapStrategy = mapStrategy(
          intStrategy(min: 1, max: 5),
          itemFieldsStrategy,
          maxLength: 5,
        );
        final incomingListStrategy = listStrategy(
          combine2(intStrategy(min: 1, max: 6), itemFieldsStrategy),
          maxLength: 10,
        );

        await forAll(
          combine2(localMapStrategy, incomingListStrategy),
          (input) async {
            final (localEntries, incomingEntries) = input;
            await db.delete(db.groceriesTable).go();

            final expected =
                <
                  int,
                  ({
                    String name,
                    bool completed,
                    int order,
                    DateTime createdAt,
                    DateTime updatedAt,
                  })
                >{};

            for (final entry in localEntries.entries) {
              final id = entry.key;
              final (name, completed, order, seconds) = entry.value;
              final updatedAt = baseTime.add(Duration(seconds: seconds));

              await db.into(db.groceriesTable).insert(
                    GroceriesTableCompanion.insert(
                      id: Value(id),
                      listId: defaultShoppingListId,
                      order: order,
                      name: name,
                      completed: completed,
                      createdAt: localCreatedAt,
                      updatedAt: updatedAt,
                    ),
                  );
              expected[id] = (
                name: name,
                completed: completed,
                order: order,
                createdAt: localCreatedAt,
                updatedAt: updatedAt,
              );
            }

            final incomingGroceries = <Grocery>[
              for (final (id, fields) in incomingEntries)
                Grocery(
                  id: GroceryId(id),
                  order: fields.$3,
                  name: fields.$1,
                  completed: fields.$2,
                  updatedAt: baseTime.add(Duration(seconds: fields.$4)),
                ),
            ];

            final latestIncoming = <int, Grocery>{};
            for (final remote in incomingGroceries) {
              final prev = latestIncoming[remote.id];
              if (prev == null || remote.updatedAt.isAfter(prev.updatedAt)) {
                latestIncoming[remote.id] = remote;
              }
            }

            for (final remote in latestIncoming.values) {
              final local = expected[remote.id];
              if (local == null) {
                expected[remote.id] = (
                  name: remote.name,
                  completed: remote.completed,
                  order: remote.order,
                  createdAt: remote.updatedAt,
                  updatedAt: remote.updatedAt,
                );
              } else if (remote.updatedAt.isAfter(local.updatedAt)) {
                expected[remote.id] = (
                  name: remote.name,
                  completed: remote.completed,
                  order: remote.order,
                  createdAt: local.createdAt,
                  updatedAt: remote.updatedAt,
                );
              }
            }

            await dataSource.mergeRemoteItems(incomingGroceries);

            final rows = await (db.select(
              db.groceriesTable,
            )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

            final sortedIds = expected.keys.toList()..sort();
            expect(rows.map((r) => r.id).toList(), equals(sortedIds));
            for (final row in rows) {
              final exp = expected[row.id]!;
              expect(row.name, equals(exp.name));
              expect(row.completed, equals(exp.completed));
              expect(row.order, equals(exp.order));
              expect(row.createdAt, equals(exp.createdAt));
              expect(row.updatedAt, equals(exp.updatedAt));
            }
          },
          iterations: 40,
        );
      },
    );

    test(
      'maintains contiguous order and list state across CRUD and reorder '
      'commands',
      () async {
        final addCommandStrategy = combine2(
          stringStrategy(minLength: 1, maxLength: 30)
              .where((s) => s.trim().isNotEmpty),
          elementOf([false, true]),
        ).map((pair) => _AddGroceryCommand(pair.$1, completed: pair.$2));

        await forAllCommands<_GroceryDatasourceSut, _GroceryModel>(
          createSut: _GroceryDatasourceSut.new,
          createModel: () => const [],
          commands: [addCommandStrategy],
          rules: [
            (model) => model.isEmpty
                ? null
                : combine2(
                    intStrategy(min: 0, max: model.length - 1),
                    intStrategy(min: 0, max: model.length - 1),
                  ).map(
                    (pair) => _ReorderGroceryCommand(pair.$1, pair.$2),
                  ),
            (model) => model.isEmpty
                ? null
                : intStrategy(min: 0, max: model.length - 1)
                    .map(_ToggleGroceryCommand.new),
            (model) => model.isEmpty
                ? null
                : intStrategy(min: 0, max: model.length - 1)
                    .map(_DeleteGroceryCommand.new),
            (model) => model.isEmpty
                ? null
                : elementOf(const [_ClearGroceriesCommand()]),
          ],
          checkInvariant: (sut, model) async {
            final groceries = await sut.dataSource
                .watchGroceries(defaultShoppingListId)
                .first;

            expect(
              groceries.map((g) => g.order).toList(),
              [for (var i = 0; i < model.length; i++) i],
            );
            expect(
              groceries
                  .map((g) => (name: g.name, completed: g.completed))
                  .toList(),
              equals(model),
            );
          },
          tearDownSut: (sut) => sut.db.close(),
          iterations: 30,
          maxCommands: 15,
          maxShrinkEvaluations: 150,
          shrinkTimeout: const Duration(seconds: 5),
        );
      },
    );
  });
}
