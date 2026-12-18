import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/update_checker/version.dart';

void main() {
  final partStrategy = intStrategy(min: 0, max: 10000);
  final versionStrategy =
      combine4(partStrategy, partStrategy, partStrategy, partStrategy).map(
        (parts) => Version(
          major: parts.$1,
          minor: parts.$2,
          patch: parts.$3,
          build: parts.$4,
        ),
      );

  group('Version', () {
    test(
      'parse and toString round-trip with optional prefix, build, and space',
      () async {
        final inputStrategy = combine4(
          versionStrategy,
          elementOf(['', 'v', 'V']),
          elementOf([false, true]),
          elementOf(['', ' ', '  \t\n']),
        );

        await forAll(inputStrategy, (input) {
          final (version, prefix, includeBuild, space) = input;
          final buildSuffix = includeBuild ? '+${version.build}' : '';
          final formatted =
              '$space$prefix${version.major}.${version.minor}.${version.patch}'
              '$buildSuffix$space';

          final parsed = Version.parse(formatted);
          final expected = Version(
            major: version.major,
            minor: version.minor,
            patch: version.patch,
            build: includeBuild ? version.build : 0,
          );

          expect(parsed, equals(expected));
          expect(
            parsed.toString(),
            '${expected.major}.${expected.minor}.${expected.patch}'
            '+${expected.build}',
          );
          expect(Version.parse(parsed.toString()), equals(parsed));
        });
      },
    );

    test('satisfies total ordering and equality laws', () async {
      final tripleStrategy = combine3(
        versionStrategy,
        versionStrategy,
        versionStrategy,
      );

      int compareTuples(Version x, Version y) {
        final majorCmp = x.major.compareTo(y.major);
        if (majorCmp != 0) return majorCmp;
        final minorCmp = x.minor.compareTo(y.minor);
        if (minorCmp != 0) return minorCmp;
        final patchCmp = x.patch.compareTo(y.patch);
        if (patchCmp != 0) return patchCmp;
        return x.build.compareTo(y.build);
      }

      await forAll(tripleStrategy, (triple) {
        final (a, b, c) = triple;

        // Reflexivity
        expect(a.compareTo(a), 0);
        expect(a == a, isTrue);
        expect(a <= a, isTrue);
        expect(a >= a, isTrue);
        expect(a < a, isFalse);
        expect(a > a, isFalse);

        // Antisymmetry & operator consistency
        expect(a.compareTo(b).sign, -b.compareTo(a).sign);
        expect(a < b, b > a);
        expect(a <= b, b >= a);
        expect(a == b, a.compareTo(b) == 0);
        if (a == b) {
          expect(a.hashCode, b.hashCode);
        }

        // Lexicographical tuple equivalence
        expect(a.compareTo(b).sign, compareTuples(a, b).sign);

        // Transitivity
        if (a <= b && b <= c) {
          expect(a <= c, isTrue);
        }
        if (a < b && b < c) {
          expect(a < c, isTrue);
        }
      });
    });

    test('tryParse matches parse on arbitrary strings', () async {
      await forAll(stringStrategy(maxLength: 32), (raw) {
        final tryResult = Version.tryParse(raw);
        Version? parseResult;
        Object? parseError;
        try {
          parseResult = Version.parse(raw);
        } on FormatException catch (error) {
          parseError = error;
        }

        if (tryResult == null) {
          expect(parseError, isA<FormatException>());
        } else {
          expect(parseError, isNull);
          expect(tryResult, equals(parseResult));
        }
      });
    });
  });
}
