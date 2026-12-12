import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/database/recent_searches_table.drift.dart';
import 'package:fresh_list/src/features/home/data/sources/home_local_datasource.dart';

void main() {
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

  Future<void> seedSearches(List<String> queries) async {
    for (var i = 0; i < queries.length; i++) {
      await db.into(db.recentSearchesTable).insert(
        RecentSearchesTableCompanion.insert(
          query: queries[i],
          timestamp: DateTime(2026, 1, 1, 0, i),
        ),
      );
    }
  }

  test('watchRecentSearches matches case-insensitive substrings', () async {
    await seedSearches(['Whole Milk', 'Almond milk', 'Bread']);

    final results = await dataSource.watchRecentSearches('MILK').first;
    expect(results.map((r) => r.query), ['Almond milk', 'Whole Milk']);
  });

  test('watchRecentSearches escapes SQL LIKE wildcards', () async {
    await seedSearches([
      '2% Milk',
      '2 Apples',
      'foo_bar',
      'fooxbar',
      r'a\b',
      'ab',
    ]);

    final percentResults = await dataSource.watchRecentSearches('2%').first;
    expect(percentResults.map((r) => r.query), ['2% Milk']);

    final underscoreResults = await dataSource
        .watchRecentSearches('foo_')
        .first;
    expect(underscoreResults.map((r) => r.query), ['foo_bar']);

    final backslashResults = await dataSource
        .watchRecentSearches(r'a\b')
        .first;
    expect(backslashResults.map((r) => r.query), [r'a\b']);
  });
}
