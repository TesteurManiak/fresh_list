import 'package:flutter/widgets.dart';

class HighlightTextSpan extends TextSpan {
  new({
    required String text,
    required this.highlight,
    this.highlightStyle,
    super.style,
  }) : super(
         text: highlight == null ? text : null,
         children: highlight == null
             ? null
             : _buildSpans(text, highlight, highlightStyle),
       );

  final Pattern? highlight;
  final TextStyle? highlightStyle;

  static List<TextSpan> _buildSpans(
    String text,
    Pattern highlight,
    TextStyle? highlightStyle,
  ) {
    final effectiveHighlightStyle =
        highlightStyle ?? const TextStyle(fontWeight: .bold);

    final effectivePattern = switch (highlight) {
      final String query when query.isEmpty => null,
      final String query => RegExp(RegExp.escape(query), caseSensitive: false),
      _ => highlight,
    };

    if (effectivePattern == null) return [TextSpan(text: text)];

    return _buildSpansForPattern(
      text,
      effectivePattern,
      effectiveHighlightStyle,
    ).toList();
  }

  static Iterable<TextSpan> _buildSpansForPattern(
    String text,
    Pattern highlight,
    TextStyle highlightStyle,
  ) sync* {
    var currentIndex = 0;

    for (final match in highlight.allMatches(text)) {
      if (match.start == match.end || match.start < currentIndex) continue;
      if (match.start > currentIndex) {
        yield TextSpan(text: text.substring(currentIndex, match.start));
      }
      yield TextSpan(
        text: text.substring(match.start, match.end),
        style: highlightStyle,
      );
      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      yield TextSpan(text: text.substring(currentIndex));
    }
  }
}
