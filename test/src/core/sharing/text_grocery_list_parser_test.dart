import 'package:dart_prop_test_experiment/dart_prop_test_experiment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/sharing/shared_grocery_list_codec.dart';
import 'package:fresh_list/src/core/sharing/text_grocery_list_parser.dart';

void main() {
  group('TextGroceryListParser', () {
    test('satisfies universal invariants on arbitrary raw strings', () async {
      await forAll(stringStrategy(maxLength: 500), (raw) {
        final parsed = TextGroceryListParser.parse(raw);

        expect(
          parsed.length,
          lessThanOrEqualTo(SharedGroceryListCodec.maxItems),
        );

        final seenLower = <String>{};
        for (final item in parsed) {
          expect(item.name, isNotEmpty);
          expect(item.name, equals(item.name.trim()));
          expect(
            item.name.length,
            lessThanOrEqualTo(SharedGroceryListCodec.maxNameLength),
          );
          expect(seenLower.add(item.name.toLowerCase()), isTrue);
        }
      });
    });

    test(
      'parses prefixes, line breaks, and first-seen deduplication',
      () async {
        const checkedPrefixes = [
          '- [x] ',
          '* [X] ',
          '[x] ',
          '[✓] ',
          '☑ ',
          '✓ ',
          '✔ ',
          '✅ ',
          '● ',
        ];
        const uncheckedPrefixes = [
          '',
          '- ',
          '* ',
          '• ',
          '– ',
          '— ',
          '1. ',
          '2) ',
          '- [ ] ',
          '[ ] ',
          '☐ ',
          '○ ',
          '◯ ',
        ];

        final nameStrategy = combine2(
          stringStrategy(
            minLength: 1,
            maxLength: 1,
            charset:
                StringStrategy.asciiLowercase + StringStrategy.asciiUppercase,
          ),
          stringStrategy(maxLength: 60).map(
            (s) => s.replaceAll(RegExp(r'[\r\n]'), ' ').trimRight(),
          ),
        ).map((parts) => '${parts.$1}${parts.$2}');

        final prefixPairStrategy = oneOf([
          elementOf(uncheckedPrefixes)
              .map((p) => (prefix: p, completed: false)),
          elementOf(checkedPrefixes)
              .map((p) => (prefix: p, completed: true)),
        ]);

        final lineStrategy = combine4(
          nameStrategy,
          prefixPairStrategy,
          elementOf(['', '  ', '\t ']),
          elementOf(['\n', '\r\n', '\r', '\n   \n']),
        );

        final entryStrategy = combine2(
          lineStrategy,
          elementOf(['none', 'none', 'upper', 'lower']),
        );

        await forAll(listStrategy(entryStrategy, maxLength: 15), (entries) {
          final buffer = StringBuffer();
          final expected = <SharedGrocery>[];
          final seen = <String>{};

          void emitLine({
            required String name,
            required String prefix,
            required bool completed,
            required String pad,
            required String sep,
          }) {
            buffer.write('$pad$prefix$name$pad$sep');
            if (seen.add(name.toLowerCase())) {
              expected.add((name: name, completed: completed));
            }
          }

          for (final (line, dupMode) in entries) {
            final (name, prefixPair, pad, sep) = line;
            emitLine(
              name: name,
              prefix: prefixPair.prefix,
              completed: prefixPair.completed,
              pad: pad,
              sep: sep,
            );

            if (dupMode != 'none') {
              final dupName = dupMode == 'upper'
                  ? name.toUpperCase()
                  : name.toLowerCase();
              // Flip prefix/completion to ensure first-seen status wins.
              final dupPrefix = prefixPair.completed ? '- ' : '- [x] ';
              emitLine(
                name: dupName,
                prefix: dupPrefix,
                completed: !prefixPair.completed,
                pad: pad,
                sep: sep,
              );
            }
          }

          expect(TextGroceryListParser.parse(buffer.toString()), expected);
        });
      },
    );

    test('caps item count and truncates overly long names', () {
      final longName = 'a' * (SharedGroceryListCodec.maxNameLength + 25);
      final manyLines = [
        longName,
        for (var i = 1; i <= SharedGroceryListCodec.maxItems + 10; i++)
          'Item $i',
      ].join('\n');

      final parsed = TextGroceryListParser.parse(manyLines);
      expect(parsed.length, SharedGroceryListCodec.maxItems);
      expect(parsed.first.name.length, SharedGroceryListCodec.maxNameLength);
    });
  });
}
