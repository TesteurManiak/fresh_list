import 'package:flutter/widgets.dart';
import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/widgets/text_spans/highlight_text_span.dart';

void main() {
  const defaultStyle = TextStyle(fontWeight: FontWeight.bold);

  List<(String?, TextStyle?)> extractChildren(HighlightTextSpan span) {
    return [
      for (final child in span.children!.cast<TextSpan>())
        (child.text, child.style),
    ];
  }

  String flipAsciiCase(String input) {
    final buffer = StringBuffer();
    for (final codeUnit in input.codeUnits) {
      if (codeUnit >= 0x41 && codeUnit <= 0x5A) {
        buffer.writeCharCode(codeUnit + 32);
      } else if (codeUnit >= 0x61 && codeUnit <= 0x7A) {
        buffer.writeCharCode(codeUnit - 32);
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    return buffer.toString();
  }

  group('HighlightTextSpan', () {
    test('losslessly partitions text and preserves match invariants', () async {
      final inputStrategy = combine2(
        stringStrategy(maxLength: 120),
        stringStrategy(maxLength: 25),
      );

      await forAll(inputStrategy, (pair) {
        final (text, query) = pair;
        final span = HighlightTextSpan(text: text, highlight: query);
        final children = span.children!.cast<TextSpan>().toList();

        expect(children.map((c) => c.text!).join(), equals(text));

        if (query.isEmpty) {
          expect(extractChildren(span), [(text, null)]);
          return;
        }

        final pattern = RegExp(RegExp.escape(query), caseSensitive: false);
        for (var i = 0; i < children.length; i++) {
          final child = children[i];
          final childText = child.text!;
          expect(childText, isNotEmpty);

          if (child.style == defaultStyle) {
            expect(
              pattern.matchAsPrefix(childText)?.end,
              equals(childText.length),
            );
          } else {
            expect(child.style, isNull);
            expect(pattern.hasMatch(childText), isFalse);
            if (i > 0) {
              expect(children[i - 1].style, isNotNull);
            }
          }
        }
      });
    });

    test('discovers case-insensitive ASCII substrings in context', () async {
      final inputStrategy = combine3(
        stringStrategy(maxLength: 30),
        stringStrategy(minLength: 1, maxLength: 20),
        stringStrategy(maxLength: 30),
      );

      await forAll(inputStrategy, (triple) {
        final (prefix, needle, suffix) = triple;
        final text = '$prefix${flipAsciiCase(needle)}$suffix';
        final span = HighlightTextSpan(text: text, highlight: needle);
        final children = span.children!.cast<TextSpan>().toList();

        expect(children.map((c) => c.text!).join(), equals(text));
        expect(children.any((c) => c.style == defaultStyle), isTrue);
      });
    });

    test('renders plain text when highlight is null', () {
      final span = HighlightTextSpan(text: 'Almond milk', highlight: null);
      expect(span.text, 'Almond milk');
      expect(span.children, isNull);
    });

    test('handles Unicode characters whose lowercasing changes length', () {
      final span = HighlightTextSpan(text: 'İstanbul milk', highlight: 'milk');
      expect(extractChildren(span), [
        ('İstanbul ', null),
        ('milk', defaultStyle),
      ]);
    });

    test('ignores zero-length RegExp matches', () {
      final emptyPattern = HighlightTextSpan(
        text: 'Milk',
        highlight: RegExp(''),
      );
      expect(extractChildren(emptyPattern), [('Milk', null)]);

      final optionalPattern = HighlightTextSpan(
        text: 'baab',
        highlight: RegExp('a*'),
      );
      expect(extractChildren(optionalPattern), [
        ('b', null),
        ('aa', defaultStyle),
        ('b', null),
      ]);
    });

    test('supports custom highlightStyle and generic Pattern', () {
      const customStyle = TextStyle(fontStyle: FontStyle.italic);
      final span = HighlightTextSpan(
        text: '2 apples and 3 pears',
        highlight: RegExp(r'\d+'),
        highlightStyle: customStyle,
      );
      expect(extractChildren(span), [
        ('2', customStyle),
        (' apples and ', null),
        ('3', customStyle),
        (' pears', null),
      ]);
    });
  });
}
