import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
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

typedef _RecentSearchModel = ({int tick, Map<String, int> entries});

class _RecentSearchSut {
  new() : db = AppDatabase(NativeDatabase.memory()) {
    clock = Clock(() => now);
    dataSource = HomeLocalDataSource(db: db, clock: clock);
  }

  final AppDatabase db;
  DateTime now = DateTime(2026);
  late final Clock clock;
  late final HomeLocalDataSource dataSource;
}

@immutable
class _AddRecentSearchCommand
    extends PropertyCommand<_RecentSearchSut, _RecentSearchModel> {
  const new(this.query);

  final String query;

  @override
  String get description => 'AddRecentSearch("$query")';

  @override
  _RecentSearchModel updateModel(_RecentSearchModel model) {
    final nextTick = model.tick + 1;
    return (
      tick: nextTick,
      entries: Map.unmodifiable({...model.entries, query: nextTick}),
    );
  }

  @override
  Future<void> execute(
    _RecentSearchSut sut,
    _RecentSearchModel updatedModel,
  ) async {
    sut.now = DateTime(2026).add(Duration(seconds: updatedModel.tick));
    await sut.dataSource.addRecentSearch(query);
  }

  @override
  bool operator ==(Object other) =>
      other is _AddRecentSearchCommand && other.query == query;

  @override
  int get hashCode => Object.hash(_AddRecentSearchCommand, query);
}

@immutable
class _AddRecentSearchesBatchCommand
    extends PropertyCommand<_RecentSearchSut, _RecentSearchModel> {
  const new(this.queries);

  final List<String> queries;

  @override
  String get description => 'AddRecentSearches($queries)';

  @override
  _RecentSearchModel updateModel(_RecentSearchModel model) {
    if (queries.isEmpty) return model;
    final nextTick = model.tick + 1;
    return (
      tick: nextTick,
      entries: Map.unmodifiable({
        ...model.entries,
        for (final query in queries) query: nextTick,
      }),
    );
  }

  @override
  Future<void> execute(
    _RecentSearchSut sut,
    _RecentSearchModel updatedModel,
  ) async {
    if (queries.isEmpty) {
      await sut.dataSource.addRecentSearches(queries);
      return;
    }
    sut.now = DateTime(2026).add(Duration(seconds: updatedModel.tick));
    await sut.dataSource.addRecentSearches(queries);
  }

  @override
  bool operator ==(Object other) =>
      other is _AddRecentSearchesBatchCommand &&
      listEquals(other.queries, queries);

  @override
  int get hashCode =>
      Object.hash(_AddRecentSearchesBatchCommand, Object.hashAll(queries));
}

@immutable
class _DeleteRecentSearchCommand
    extends PropertyCommand<_RecentSearchSut, _RecentSearchModel> {
  const new(this.query);

  final String query;

  @override
  String get description => 'DeleteRecentSearch("$query")';

  @override
  bool precondition(_RecentSearchModel model) =>
      model.entries.containsKey(query);

  @override
  _RecentSearchModel updateModel(_RecentSearchModel model) => (
    tick: model.tick,
    entries: Map.unmodifiable({...model.entries}..remove(query)),
  );

  @override
  Future<void> execute(
    _RecentSearchSut sut,
    _RecentSearchModel updatedModel,
  ) async {
    await sut.dataSource.deleteRecentSearch(query);
  }

  @override
  bool operator ==(Object other) =>
      other is _DeleteRecentSearchCommand && other.query == query;

  @override
  int get hashCode => Object.hash(_DeleteRecentSearchCommand, query);
}

typedef _MultiListItem = ({String name, bool completed});
typedef _MultiListEntry = ({String name, List<_MultiListItem> items});
typedef _MultiListModel = List<_MultiListEntry>;

@immutable
class _CreateListCommand
    extends PropertyCommand<_GroceryDatasourceSut, _MultiListModel> {
  const new(this.name);

  final String name;

  @override
  String get description => 'CreateList("$name")';

  @override
  _MultiListModel updateModel(_MultiListModel model) => List.unmodifiable([
    ...model,
    (name: name, items: const <_MultiListItem>[]),
  ]);

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _MultiListModel updatedModel,
  ) async {
    await sut.dataSource.createShoppingList(name);
  }

  @override
  bool operator ==(Object other) =>
      other is _CreateListCommand && other.name == name;

  @override
  int get hashCode => Object.hash(_CreateListCommand, name);
}

@immutable
class _RenameListCommand
    extends PropertyCommand<_GroceryDatasourceSut, _MultiListModel> {
  const new(this.listIndex, this.newName);

  final int listIndex;
  final String newName;

  @override
  String get description => 'RenameList($listIndex, "$newName")';

  @override
  bool precondition(_MultiListModel model) =>
      listIndex >= 0 && listIndex < model.length;

  @override
  _MultiListModel updateModel(_MultiListModel model) {
    final next = [...model];
    next[listIndex] = (name: newName, items: next[listIndex].items);
    return List.unmodifiable(next);
  }

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _MultiListModel updatedModel,
  ) async {
    final lists = await sut.dataSource.watchShoppingLists().first;
    await sut.dataSource.renameShoppingList(lists[listIndex].list.id, newName);
  }

  @override
  bool operator ==(Object other) =>
      other is _RenameListCommand &&
      other.listIndex == listIndex &&
      other.newName == newName;

  @override
  int get hashCode => Object.hash(_RenameListCommand, listIndex, newName);
}

@immutable
class _DeleteListCommand
    extends PropertyCommand<_GroceryDatasourceSut, _MultiListModel> {
  const new(this.listIndex);

  final int listIndex;

  @override
  String get description => 'DeleteList($listIndex)';

  @override
  bool precondition(_MultiListModel model) =>
      model.length > 1 && listIndex >= 0 && listIndex < model.length;

  @override
  _MultiListModel updateModel(_MultiListModel model) =>
      List.unmodifiable([...model]..removeAt(listIndex));

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _MultiListModel updatedModel,
  ) async {
    final lists = await sut.dataSource.watchShoppingLists().first;
    await sut.dataSource.deleteShoppingList(lists[listIndex].list.id);
  }

  @override
  bool operator ==(Object other) =>
      other is _DeleteListCommand && other.listIndex == listIndex;

  @override
  int get hashCode => Object.hash(_DeleteListCommand, listIndex);
}

@immutable
class _AddGroceriesBatchCommand
    extends PropertyCommand<_GroceryDatasourceSut, _MultiListModel> {
  const new(this.listIndex, this.batch);

  final int listIndex;
  final List<_MultiListItem> batch;

  @override
  String get description =>
      'AddGroceriesBatch($listIndex, len=${batch.length})';

  @override
  bool precondition(_MultiListModel model) =>
      listIndex >= 0 && listIndex < model.length;

  @override
  _MultiListModel updateModel(_MultiListModel model) {
    final next = [...model];
    final target = next[listIndex];
    next[listIndex] = (
      name: target.name,
      items: List.unmodifiable([...target.items, ...batch]),
    );
    return List.unmodifiable(next);
  }

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _MultiListModel updatedModel,
  ) async {
    final lists = await sut.dataSource.watchShoppingLists().first;
    final listId = lists[listIndex].list.id;
    final startOrder = updatedModel[listIndex].items.length - batch.length;
    final now = sut.clock.now();
    await sut.dataSource.addGroceries([
      for (var i = 0; i < batch.length; i++)
        Grocery(
          id: const GroceryId(0),
          listId: listId,
          order: startOrder + i,
          name: batch[i].name,
          completed: batch[i].completed,
          updatedAt: now,
        ),
    ]);
  }

  @override
  bool operator ==(Object other) =>
      other is _AddGroceriesBatchCommand &&
      other.listIndex == listIndex &&
      listEquals(other.batch, batch);

  @override
  int get hashCode =>
      Object.hash(_AddGroceriesBatchCommand, listIndex, Object.hashAll(batch));
}

@immutable
class _UpdateGroceryCommand
    extends PropertyCommand<_GroceryDatasourceSut, _MultiListModel> {
  const new(
    this.listIndex,
    this.itemIndex,
    this.newName, {
    required this.completed,
  });

  final int listIndex;
  final int itemIndex;
  final String newName;
  final bool completed;

  @override
  String get description =>
      'UpdateGrocery($listIndex, $itemIndex, "$newName", '
      'completed: $completed)';

  @override
  bool precondition(_MultiListModel model) =>
      listIndex >= 0 &&
      listIndex < model.length &&
      itemIndex >= 0 &&
      itemIndex < model[listIndex].items.length;

  @override
  _MultiListModel updateModel(_MultiListModel model) {
    final next = [...model];
    final targetList = next[listIndex];
    final nextItems = [...targetList.items];
    nextItems[itemIndex] = (name: newName, completed: completed);
    next[listIndex] = (
      name: targetList.name,
      items: List.unmodifiable(nextItems),
    );
    return List.unmodifiable(next);
  }

  @override
  Future<void> execute(
    _GroceryDatasourceSut sut,
    _MultiListModel updatedModel,
  ) async {
    final lists = await sut.dataSource.watchShoppingLists().first;
    final listId = lists[listIndex].list.id;
    final items = await sut.dataSource.watchGroceries(listId).first;
    final existing = items[itemIndex];
    await sut.dataSource.updateGrocery(
      existing.copyWith(
        name: newName,
        completed: completed,
        updatedAt: sut.clock.now(),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _UpdateGroceryCommand &&
      other.listIndex == listIndex &&
      other.itemIndex == itemIndex &&
      other.newName == newName &&
      other.completed == completed;

  @override
  int get hashCode => Object.hash(
    _UpdateGroceryCommand,
    listIndex,
    itemIndex,
    newName,
    completed,
  );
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

        await forAll(combine2(historyStrategy, needleStrategy), (input) async {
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
            await db
                .into(db.recentSearchesTable)
                .insert(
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
        }, iterations: 40);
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

        await forAll(combine2(localMapStrategy, incomingListStrategy), (
          input,
        ) async {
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

            await db
                .into(db.groceriesTable)
                .insert(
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
        }, iterations: 40);
      },
    );

    test('maintains contiguous order and list state across CRUD and reorder '
        'commands', () async {
      final addCommandStrategy = combine2(
        stringStrategy(
          minLength: 1,
          maxLength: 30,
        ).where((s) => s.trim().isNotEmpty),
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
                ).map((pair) => _ReorderGroceryCommand(pair.$1, pair.$2)),
          (model) => model.isEmpty
              ? null
              : intStrategy(
                  min: 0,
                  max: model.length - 1,
                ).map(_ToggleGroceryCommand.new),
          (model) => model.isEmpty
              ? null
              : intStrategy(
                  min: 0,
                  max: model.length - 1,
                ).map(_DeleteGroceryCommand.new),
          (model) => model.isEmpty
              ? null
              : elementOf(const [_ClearGroceriesCommand()]),
        ],
        checkInvariant: (sut, model) async {
          final groceries = await sut.dataSource
              .watchGroceries(defaultShoppingListId)
              .first;

          expect(groceries.map((g) => g.order).toList(), [
            for (var i = 0; i < model.length; i++) i,
          ]);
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
    });

    test('maintains recent searches upsert recency and top-k ordering across '
        'commands', () async {
      const queryPool = ['milk', 'eggs', '100% organic', 'a_b', r'c\d'];

      await forAllCommands<_RecentSearchSut, _RecentSearchModel>(
        createSut: _RecentSearchSut.new,
        createModel: () => (tick: 0, entries: const {}),
        commands: [
          elementOf(queryPool).map(_AddRecentSearchCommand.new),
          listStrategy(
            elementOf(queryPool),
            maxLength: 4,
          ).map(_AddRecentSearchesBatchCommand.new),
        ],
        rules: [
          (model) => model.entries.isEmpty
              ? null
              : elementOf(model.entries.keys.toList(growable: false))
                    .map(_DeleteRecentSearchCommand.new),
        ],
        checkInvariant: (sut, model) async {
          final rows = await sut.db.select(sut.db.recentSearchesTable).get();
          final actualMap = {for (final r in rows) r.query: r.timestamp};
          final expectedMap = {
            for (final e in model.entries.entries)
              e.key: DateTime(2026).add(Duration(seconds: e.value)),
          };
          expect(actualMap, equals(expectedMap));

          final watched = await sut.dataSource.watchRecentSearches('').first;
          final expectedTopTimestamps =
              (expectedMap.values.toList()..sort((a, b) => b.compareTo(a)))
                  .take(kMaxRecentSearches)
                  .toList();

          expect(
            watched.map((r) => r.timestamp).toList(),
            equals(expectedTopTimestamps),
          );
          expect(
            watched.map((r) => r.query).toSet(),
            hasLength(watched.length),
          );
          for (final entry in watched) {
            expect(expectedMap[entry.query], equals(entry.timestamp));
          }
        },
        tearDownSut: (sut) => sut.db.close(),
        iterations: 35,
        maxCommands: 15,
        maxShrinkEvaluations: 150,
        shrinkTimeout: const Duration(seconds: 5),
      );
    });

    test('maintains multi-list isolation, item counts, batch inserts, updates, '
        'and cascade deletes', () async {
      const nameStrategy = StringStrategy.alphanumeric(
        minLength: 1,
        maxLength: 16,
      );
      final itemStrategy = combine2(
        nameStrategy,
        boolStrategy(),
      ).map((pair) => (name: pair.$1, completed: pair.$2));

      await forAllCommands<_GroceryDatasourceSut, _MultiListModel>(
        createSut: _GroceryDatasourceSut.new,
        createModel: () => const [(name: AppConstants.appName, items: [])],
        commands: [nameStrategy.map(_CreateListCommand.new)],
        rules: [
          (model) => combine2(
            intStrategy(min: 0, max: model.length - 1),
            nameStrategy,
          ).map((pair) => _RenameListCommand(pair.$1, pair.$2)),
          (model) => model.length <= 1
              ? null
              : intStrategy(
                  min: 0,
                  max: model.length - 1,
                ).map(_DeleteListCommand.new),
          (model) => combine2(
            intStrategy(min: 0, max: model.length - 1),
            listStrategy(itemStrategy, maxLength: 4),
          ).map((pair) => _AddGroceriesBatchCommand(pair.$1, pair.$2)),
          (model) {
            final nonEmptyLists = [
              for (var i = 0; i < model.length; i++)
                if (model[i].items.isNotEmpty) i,
            ];
            if (nonEmptyLists.isEmpty) return null;
            return elementOf(nonEmptyLists).flatMap(
              (listIndex) =>
                  combine3(
                    intStrategy(min: 0, max: model[listIndex].items.length - 1),
                    nameStrategy,
                    boolStrategy(),
                  ).map(
                    (t) => _UpdateGroceryCommand(
                      listIndex,
                      t.$1,
                      t.$2,
                      completed: t.$3,
                    ),
                  ),
            );
          },
        ],
        checkInvariant: (sut, model) async {
          final summaries = await sut.dataSource.watchShoppingLists().first;
          expect(
            summaries
                .map((s) => (name: s.list.name, count: s.itemCount))
                .toList(),
            equals([
              for (final entry in model)
                (name: entry.name, count: entry.items.length),
            ]),
          );

          final firstId = await sut.dataSource.getFirstShoppingListId();
          expect(firstId, equals(summaries.first.list.id));

          for (var i = 0; i < summaries.length; i++) {
            final groceries = await sut.dataSource
                .watchGroceries(summaries[i].list.id)
                .first;
            expect(groceries.map((g) => g.order).toList(), [
              for (var j = 0; j < model[i].items.length; j++) j,
            ]);
            expect(
              groceries
                  .map((g) => (name: g.name, completed: g.completed))
                  .toList(),
              equals(model[i].items),
            );
          }

          final allRows = await sut.db.select(sut.db.groceriesTable).get();
          final expectedTotal = model.fold<int>(
            0,
            (sum, entry) => sum + entry.items.length,
          );
          expect(allRows, hasLength(expectedTotal));
        },
        tearDownSut: (sut) => sut.db.close(),
        iterations: 30,
        maxCommands: 15,
        maxShrinkEvaluations: 150,
        shrinkTimeout: const Duration(seconds: 5),
      );
    });
  });
}
