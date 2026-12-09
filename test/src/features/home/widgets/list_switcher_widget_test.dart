import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/l10n/gen/app_localizations.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/database/database.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/features/home/home_view.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/grocery_list_notifier.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('haptic_feedback'),
          (_) async => false,
        );
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeView(),
      ),
    );
  }

  testWidgets('switches and creates lists from HomeView AppBar', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(activeListIdNotifierProvider.notifier).init();

    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);

    // Add an item to the default list.
    await container.read(groceryListNotifierProvider.notifier).createGrocery(
          Grocery(
            id: const GroceryId(0),
            name: 'Milk',
            updatedAt: DateTime(2026),
            order: 0,
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);

    // Open the list switcher from the AppBar trigger.
    await tester.tap(find.byKey(const Key('list_switcher_trigger')));
    await tester.pumpAndSettle();

    expect(find.text('Your lists'), findsOneWidget);
    expect(find.text('New list'), findsOneWidget);

    // Create a new list.
    await tester.tap(find.text('New list'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Camping');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    // Active list title updates and new list is empty.
    expect(find.text('Camping'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);

    // Switch back to the default list via the switcher.
    await tester.tap(find.byKey(const Key('list_switcher_trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppConstants.appName));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);

    // Long-pressing the title opens inline renaming.
    await tester.longPress(find.byKey(const Key('list_switcher_trigger')));
    await tester.pumpAndSettle();

    final inlineField = find.byKey(const Key('list_title_inline_field'));
    expect(inlineField, findsOneWidget);

    await tester.enterText(inlineField, 'Weekly Groceries');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Weekly Groceries'), findsOneWidget);
    expect(inlineField, findsNothing);
  });

  testWidgets('swipes to delete a list from ListSwitcherSheet', (tester) async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(activeListIdNotifierProvider.notifier).init();

    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    // Create a second list via the switcher.
    await tester.tap(find.byKey(const Key('list_switcher_trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New list'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Camping');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    // Open the switcher and swipe Camping to delete it.
    await tester.tap(find.byKey(const Key('list_switcher_trigger')));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const Key('ListSwitcherTile-1')),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ListSwitcherTile-1')), findsNothing);
  });
}
