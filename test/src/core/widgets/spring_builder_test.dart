import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/widgets/spring_builder.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SpringBuilder', () {
    testWidgets('starts at initial value and springs to updated targets', (
      tester,
    ) async {
      final target = ValueNotifier<double>(0);
      addTearDown(target.dispose);

      final recordedValues = <double>[];

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ValueListenableBuilder(
            valueListenable: target,
            builder: (context, value, _) => SpringBuilder(
              spring: Springs.expressiveFastSpatial,
              value: value,
              builder: (context, animatedValue, _) {
                recordedValues.add(animatedValue);
                return SizedBox(width: 100 + animatedValue * 50, height: 40);
              },
            ),
          ),
        ),
      );

      expect(recordedValues.last, 0);

      recordedValues.clear();
      target.value = 1;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(recordedValues.last, greaterThan(0));

      // Underdamped expressive spatial spring overshoots 1.0 before settling.
      await tester.pumpAndSettle();
      expect(recordedValues.any((v) => v > 1.0), isTrue);
      expect(recordedValues.last, 1);
    });

    testWidgets('animates from initial `from` value on mount', (tester) async {
      var latest = -1.0;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: SpringBuilder(
            spring: Springs.expressiveFastEffects,
            from: 0,
            value: 1,
            builder: (context, animatedValue, _) {
              latest = animatedValue;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(latest, 0);
      await tester.pump(const Duration(milliseconds: 32));
      expect(latest, greaterThan(0));
      expect(latest, lessThan(1));

      await tester.pumpAndSettle();
      expect(latest, 1);
    });

    testWidgets('snaps immediately when MediaQuery.disableAnimations is true', (
      tester,
    ) async {
      final target = ValueNotifier<double>(0);
      addTearDown(target.dispose);

      var latest = -1.0;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: .ltr,
            child: ValueListenableBuilder(
              valueListenable: target,
              builder: (context, value, _) => SpringBuilder(
                spring: Springs.expressiveFastSpatial,
                from: -1,
                value: value,
                builder: (context, animatedValue, _) {
                  latest = animatedValue;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );

      // Even with `from: -1`, disabled animations snap straight to `value`.
      expect(latest, 0);

      target.value = 1;
      await tester.pump();
      expect(latest, 1);
    });
  });
}
