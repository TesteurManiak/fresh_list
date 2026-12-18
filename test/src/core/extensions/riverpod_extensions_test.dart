import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/extensions/riverpod_extensions.dart';

void main() {
  group('RefExtensions.cacheFor', () {
    testWidgets('keeps autoDispose provider alive until ttl expires', (
      tester,
    ) async {
      final ttlStrategy = durationStrategy(
        min: const Duration(milliseconds: 10),
        max: const Duration(minutes: 5),
      );

      await forAllWidgets(
        tester,
        ttlStrategy,
        (tester, ttl) async {
          var buildCount = 0;
          final cachedProvider = Provider.autoDispose<int>((ref) {
            ref.cacheFor(ttl);
            return ++buildCount;
          });

          final container = ProviderContainer();
          try {
            final sub = container.listen(cachedProvider, (_, _) {});
            expect(sub.read(), equals(1));
            expect(buildCount, equals(1));
            sub.close();

            // 1ms before TTL expires, provider is still kept alive.
            await tester.pump(ttl - const Duration(milliseconds: 1));
            expect(container.read(cachedProvider), equals(1));
            expect(buildCount, equals(1));

            // At TTL, link.close() runs and auto-disposes the provider.
            await tester.pump(const Duration(milliseconds: 1));
            await tester.pump();
            expect(container.read(cachedProvider), equals(2));
            expect(buildCount, equals(2));
          } finally {
            container.dispose();
          }
        },
        iterations: 40,
        maxShrinkEvaluations: 100,
      );
    });

    testWidgets('cancels pending cacheFor timer on early container disposal', (
      tester,
    ) async {
      var buildCount = 0;
      final cachedProvider = Provider.autoDispose<int>((ref) {
        ref.cacheFor(const Duration(minutes: 10));
        return ++buildCount;
      });

      final container = ProviderContainer();
      final sub = container.listen(cachedProvider, (_, _) {});
      expect(sub.read(), equals(1));
      sub.close();

      // Dispose before the 10-minute timer fires; testWidgets asserts no
      // pending timers remain on teardown.
      container.dispose();
      await tester.pump();
    });
  });
}
