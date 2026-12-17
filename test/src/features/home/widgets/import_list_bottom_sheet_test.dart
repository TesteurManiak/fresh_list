import 'package:dart_prop_test_experiment/dart_prop_test_experiment.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/l10n/gen/app_localizations.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/core/sharing/shared_text_receiver.dart';
import 'package:fresh_list/src/core/sharing/text_grocery_list_parser.dart';
import 'package:fresh_list/src/features/home/home_view.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/grocery_list_notifier.dart';
import 'package:fresh_list/src/features/home/widgets/import_list_bottom_sheet.dart';
import 'package:fresh_list/src/features/home/widgets/shared_text_listener.dart';
import 'package:fresh_list/src/features/settings/settings_view.dart';
import 'package:fresh_list/src/router/router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../test_utils/testable_app.dart';

void main() {
  late AppDatabase db;
  String? clipboardText;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clipboardText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('haptic_feedback'),
        (_) async => false,
      )
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') {
          return clipboardText == null
              ? null
              : <String, Object?>{'text': clipboardText};
        }
        return null;
      });
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(const MethodChannel('haptic_feedback'), null)
      ..setMockMethodCallHandler(SystemChannels.platform, null);
    await db.close();
  });

  testWidgets('imports list from SettingsView via text input and clipboard', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(activeListIdNotifierProvider.notifier).init();

    await tester.pumpWidget(
      TestableApp(container: container, child: const SettingsView()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Import list'), findsOneWidget);
    await tester.tap(find.text('Import list'));
    await tester.pumpAndSettle();

    // Initially empty: button disabled and 0 items detected.
    expect(find.text('No items detected'), findsOneWidget);
    final importButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Import'),
    );
    expect(importButton.onPressed, isNull);

    // Tapping paste when clipboard is empty shows feedback.
    await tester.tap(find.text('Paste from clipboard'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Clipboard is empty'), findsOneWidget);

    // Wait for the snackbar to dismiss so it doesn't cover the Import button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Populate clipboard and paste.
    clipboardText = '- Milk\n- [x] Eggs';
    await tester.tap(find.text('Paste from clipboard'));
    await tester.pumpAndSettle();

    expect(find.text('2 items ready to import'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Import'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('2 items added'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final rows = await db.select(db.groceriesTable).get();
    expect(rows.map((g) => (g.name, g.completed)), [
      ('Milk', false),
      ('Eggs', true),
    ]);
  });

  testWidgets('opens pre-filled import sheet when sharedTextProvider updates', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(activeListIdNotifierProvider.notifier).init();

    await tester.pumpWidget(
      TestableApp(
        container: container,
        child: const SharedTextListener(child: HomeView()),
      ),
    );
    await tester.pumpAndSettle();

    // Pre-populate one existing item to verify deduplication.
    await container
        .read(groceryListNotifierProvider.notifier)
        .createGrocery(
          Grocery(
            id: const GroceryId(0),
            name: 'Milk',
            updatedAt: DateTime(2026),
            order: 0,
          ),
        );
    await tester.pumpAndSettle();

    // Simulate incoming Android share intent.
    container.read(sharedTextProvider.notifier).state = 'Milk\nBread\nButter';
    await tester.pumpAndSettle();

    expect(find.text('Import list'), findsOneWidget);
    expect(find.text('3 items ready to import'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Import'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Milk was already present, so only 2 new items were added.
    expect(find.text('2 items added'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Bread'), findsOneWidget);
    expect(find.text('Butter'), findsOneWidget);
  });

  testWidgets(
    'presents a second share that arrives while the import sheet is open',
    (tester) async {
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      await container.read(activeListIdNotifierProvider.notifier).init();

      await tester.pumpWidget(
        TestableApp(
          container: container,
          child: const SharedTextListener(child: HomeView()),
        ),
      );
      await tester.pumpAndSettle();

      // First share opens the sheet.
      container.read(sharedTextProvider.notifier).state = 'Apples';
      await tester.pumpAndSettle();
      expect(find.text('1 item ready to import'), findsOneWidget);

      // Second share arrives while the first sheet is still open.
      container.read(sharedTextProvider.notifier).state = 'Bananas\nOranges';
      await tester.pump();

      // Dismiss the first sheet without importing.
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();

      // The queued second share opens immediately afterwards.
      expect(find.text('Import list'), findsOneWidget);
      expect(find.text('2 items ready to import'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Import'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('2 items added'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Bananas'), findsOneWidget);
      expect(find.text('Oranges'), findsOneWidget);
    },
  );

  testWidgets(
    'opens import sheet on top of SettingsView via root router shell',
    (tester) async {
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      await container.read(activeListIdNotifierProvider.notifier).init();

      final router = container.read(routerProvider(false));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      router.go('/settings');
      await tester.pumpAndSettle();
      expect(find.byType(SettingsView), findsOneWidget);

      container.read(sharedTextProvider.notifier).state = 'Pasta\nTomatoes';
      await tester.pumpAndSettle();

      expect(find.text('Import list'), findsWidgets);
      expect(find.text('2 items ready to import'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Import'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('2 items added'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      final rows = await db.select(db.groceriesTable).get();
      expect(rows.map((g) => g.name), ['Pasta', 'Tomatoes']);
    },
  );

  testWidgets(
    'reactively updates parsed count and Import button across arbitrary text',
    (tester) async {
      await forAllWidgets(
        tester,
        stringStrategy(maxLength: 200),
        (tester, rawText) async {
          await tester.pumpWidget(
            const TestableApp(
              child: Scaffold(
                body: SingleChildScrollView(
                  child: ImportListBottomSheet(),
                ),
              ),
            ),
          );

          await tester.enterText(find.byType(TextField), rawText);
          await tester.pump();

          final expectedCount = TextGroceryListParser.parse(rawText).length;
          final expectedLabel = switch (expectedCount) {
            0 => 'No items detected',
            1 => '1 item ready to import',
            _ => '$expectedCount items ready to import',
          };

          expect(find.text(expectedLabel), findsOneWidget);

          final importButton = tester.widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Import'),
          );
          expect(importButton.onPressed != null, equals(expectedCount > 0));
        },
        iterations: 30,
        maxShrinkEvaluations: 100,
        postCandidatePump: const WidgetPumpStrategy.singleFrame(),
      );
    },
  );
}
