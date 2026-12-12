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

    if (highlight case String()) {
      if (highlight.isEmpty) return [TextSpan(text: text)];
      return _buildSpansForString(
        text,
        highlight,
        effectiveHighlightStyle,
      ).toList();
    } else if (highlight case RegExp()) {
      return _buildSpansForRegExp(
        text,
        highlight,
        effectiveHighlightStyle,
      ).toList();
    }
    throw UnsupportedError(
      'Unsupported Pattern type: ${highlight.runtimeType}',
    );
  }

  static Iterable<TextSpan> _buildSpansForString(
    String text,
    String highlight,
    TextStyle highlightStyle,
  ) sync* {
    final lowerText = text.toLowerCase();
    final lowerHighlight = highlight.toLowerCase();

    int currentIndex = 0;
    int matchIndex = lowerText.indexOf(lowerHighlight, currentIndex);

    while (matchIndex != -1) {
      if (matchIndex > currentIndex) {
        yield TextSpan(text: text.substring(currentIndex, matchIndex));
      }

      yield TextSpan(
        text: text.substring(matchIndex, matchIndex + highlight.length),
        style: highlightStyle,
      );

      currentIndex = matchIndex + highlight.length;
      matchIndex = lowerText.indexOf(lowerHighlight, currentIndex);
    }

    if (currentIndex < text.length) {
      yield TextSpan(text: text.substring(currentIndex));
    }
  }

  static Iterable<TextSpan> _buildSpansForRegExp(
    String text,
    RegExp highlight,
    TextStyle highlightStyle,
  ) sync* {
    int currentIndex = 0;

    for (final match in highlight.allMatches(text)) {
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
