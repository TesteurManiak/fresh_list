import 'package:flutter/widgets.dart';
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

  test('renders plain text when highlight is null', () {
    final span = HighlightTextSpan(text: 'Almond milk', highlight: null);
    expect(span.text, 'Almond milk');
    expect(span.children, isNull);
  });

  test('renders unhighlighted span when String highlight is empty', () {
    final span = HighlightTextSpan(text: 'Almond milk', highlight: '');
    expect(extractChildren(span), [('Almond milk', null)]);
  });

  test('highlights case-insensitive String matches', () {
    final span = HighlightTextSpan(text: 'Milk and milk', highlight: 'MILK');
    expect(extractChildren(span), [
      ('Milk', defaultStyle),
      (' and ', null),
      ('milk', defaultStyle),
    ]);
  });

  test('escapes regex metacharacters in String highlight', () {
    final span = HighlightTextSpan(
      text: 'Whole Milk (2%) [organic] 1+1',
      highlight: '(2%)',
    );
    expect(extractChildren(span), [
      ('Whole Milk ', null),
      ('(2%)', defaultStyle),
      (' [organic] 1+1', null),
    ]);

    final unbalanced = HighlightTextSpan(
      text: 'Whole Milk (2%)',
      highlight: '(',
    );
    expect(extractChildren(unbalanced), [
      ('Whole Milk ', null),
      ('(', defaultStyle),
      ('2%)', null),
    ]);
  });

  test('handles Unicode characters whose lowercasing changes length', () {
    final span = HighlightTextSpan(
      text: 'İstanbul milk',
      highlight: 'milk',
    );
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
}
