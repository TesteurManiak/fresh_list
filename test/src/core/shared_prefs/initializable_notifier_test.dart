import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/mixins/initializable_notifier.dart';
import 'package:fresh_list/src/core/shared_prefs/shared_prefs.dart';

class _TestInitializableNotifier extends Notifier<int>
    with InitializableNotifier<int> {
  new({required this.onPerformInit, this.autoInitOnBuild = false});

  final Future<void> Function() onPerformInit;
  final bool autoInitOnBuild;

  @override
  int build() {
    if (autoInitOnBuild) {
      initOnBuild();
    }
    return 0;
  }

  @override
  Future<void> performInit() async {
    await onPerformInit();
    state = state + 1;
  }
}

void main() {
  group('SharedPrefsKey', () {
    test('every key uses SPFreshList_ prefix and is unique', () {
      for (final entry in SharedPrefsKey.values) {
        expect(entry.key, startsWith('SPFreshList_'));
        expect(entry.key, equals('SPFreshList_${entry.name}'));
      }

      final uniqueKeys = SharedPrefsKey.values.map((k) => k.key).toSet();
      expect(uniqueKeys, hasLength(SharedPrefsKey.values.length));
    });
  });

  group('InitializableNotifier', () {
    test('init is idempotent across sequential calls', () async {
      var initCalls = 0;
      final provider = NotifierProvider<_TestInitializableNotifier, int>(
        () => _TestInitializableNotifier(
          onPerformInit: () async {
            initCalls++;
          },
        ),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(provider.notifier);
      await notifier.init();
      await notifier.init();
      await notifier.init();

      expect(initCalls, equals(1));
      expect(container.read(provider), equals(1));
    });

    test('concurrent init calls share the in-flight future', () async {
      var initCalls = 0;
      final completer = Completer<void>();
      final provider = NotifierProvider<_TestInitializableNotifier, int>(
        () => _TestInitializableNotifier(
          onPerformInit: () {
            initCalls++;
            return completer.future;
          },
        ),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(provider.notifier);
      final first = notifier.init();
      final second = notifier.init();

      expect(identical(first, second), isTrue);
      expect(initCalls, equals(1));

      completer.complete();
      await Future.wait([first, second]);

      // Subsequent calls remain idempotent after completion.
      await notifier.init();
      expect(initCalls, equals(1));
      expect(container.read(provider), equals(1));
    });

    test('init clears in-flight future on error so retries succeed', () async {
      var initCalls = 0;
      var shouldFail = true;
      final provider = NotifierProvider<_TestInitializableNotifier, int>(
        () => _TestInitializableNotifier(
          onPerformInit: () async {
            initCalls++;
            if (shouldFail) {
              throw StateError('transient init failure');
            }
          },
        ),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(provider.notifier);
      await expectLater(notifier.init(), throwsStateError);
      expect(initCalls, equals(1));
      expect(container.read(provider), equals(0));

      shouldFail = false;
      await notifier.init();
      expect(initCalls, equals(2));
      expect(container.read(provider), equals(1));

      // Once succeeded, subsequent calls do not re-run performInit.
      await notifier.init();
      expect(initCalls, equals(2));
    });

    test(
      'initOnBuild defers init to microtask and resets on invalidation',
      () async {
        var initCalls = 0;
        final provider =
            NotifierProvider.autoDispose<_TestInitializableNotifier, int>(
              () => _TestInitializableNotifier(
                autoInitOnBuild: true,
                onPerformInit: () async {
                  initCalls++;
                },
              ),
            );

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final sub = container.listen(provider, (_, _) {});
        addTearDown(sub.close);

        // Synchronous build returns initial state before microtask runs.
        expect(container.read(provider), equals(0));
        expect(initCalls, equals(0));

        await Future<void>.delayed(Duration.zero);
        expect(initCalls, equals(1));
        expect(container.read(provider), equals(1));

        // Invalidating disposes the previous instance and resets flags.
        container.invalidate(provider);
        expect(container.read(provider), equals(0));

        await Future<void>.delayed(Duration.zero);
        expect(initCalls, equals(2));
        expect(container.read(provider), equals(1));
      },
    );
  });
}
