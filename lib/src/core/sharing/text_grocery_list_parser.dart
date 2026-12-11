import 'package:fresh_list/src/core/sharing/shared_grocery_list_codec.dart';

/// Parses plain-text grocery lists (e.g. from Apple Reminders, messaging apps,
/// or FreshList's clipboard export) into [SharedGrocery] records.
abstract final class TextGroceryListParser {
  static final _lineBreak = RegExp(r'\r\n|\r|\n');
  static final _checkedBox = RegExp(r'^(?:[-*]\s*)?\[\s*[xX✓✔]\s*\]\s*');
  static final _uncheckedBox = RegExp(r'^(?:[-*]\s*)?\[\s*\]\s*');
  static final _checkedSymbol = RegExp(r'^[☑✓✔✅●]\s*');
  static final _uncheckedSymbol = RegExp(r'^[☐○◯]\s*');
  static final _bullet = RegExp(r'^(?:[-*–—](?:\s+|$)|•\s*)');
  static final _numbered = RegExp(r'^\d+[.)](?:\s+|$)');

  /// Extracts unique grocery items from [text], preserving first-seen order
  /// and bounding output to [SharedGroceryListCodec.maxItems].
  static List<SharedGrocery> parse(String text) {
    final result = <SharedGrocery>[];
    final seen = <String>{};

    for (final rawLine in text.split(_lineBreak)) {
      if (result.length >= SharedGroceryListCodec.maxItems) break;

      final parsed = _parseLine(rawLine);
      if (parsed == null) continue;
      if (!seen.add(parsed.name.toLowerCase())) continue;

      result.add(parsed);
    }

    return result;
  }

  static SharedGrocery? _parseLine(String rawLine) {
    var line = rawLine.trim();
    if (line.isEmpty) return null;

    var completed = false;
    if (_checkedBox.matchAsPrefix(line) case final m?) {
      completed = true;
      line = line.substring(m.end);
    } else if (_uncheckedBox.matchAsPrefix(line) case final m?) {
      line = line.substring(m.end);
    } else if (_checkedSymbol.matchAsPrefix(line) case final m?) {
      completed = true;
      line = line.substring(m.end);
    } else if (_uncheckedSymbol.matchAsPrefix(line) case final m?) {
      line = line.substring(m.end);
    } else if (_bullet.matchAsPrefix(line) case final m?) {
      line = line.substring(m.end);
    } else if (_numbered.matchAsPrefix(line) case final m?) {
      line = line.substring(m.end);
    }

    var name = line.trim();
    if (name.isEmpty) return null;

    if (name.length > SharedGroceryListCodec.maxNameLength) {
      name = name.substring(0, SharedGroceryListCodec.maxNameLength).trim();
      if (name.isEmpty) return null;
    }

    return (name: name, completed: completed);
  }
}
