import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/sharing/shared_grocery_list_codec.dart';
import 'package:fresh_list/src/core/sharing/text_grocery_list_parser.dart';

void main() {
  test('parses plain newline-separated items with LF and CRLF', () {
    const input = 'Milk\nEggs\r\nBread\rButter';
    expect(TextGroceryListParser.parse(input), [
      (name: 'Milk', completed: false),
      (name: 'Eggs', completed: false),
      (name: 'Bread', completed: false),
      (name: 'Butter', completed: false),
    ]);
  });

  test('parses FreshList clipboard export and common bullet prefixes', () {
    const input = '''
- Milk
* Eggs
• Bread
– Cheese
— Apples
1. Bananas
2) Tomatoes
''';
    expect(TextGroceryListParser.parse(input), [
      (name: 'Milk', completed: false),
      (name: 'Eggs', completed: false),
      (name: 'Bread', completed: false),
      (name: 'Cheese', completed: false),
      (name: 'Apples', completed: false),
      (name: 'Bananas', completed: false),
      (name: 'Tomatoes', completed: false),
    ]);
  });

  test('preserves completion from Markdown and Unicode checkboxes', () {
    const input = '''
- [ ] Milk
- [x] Eggs
* [X] Bread
[ ] Butter
[x] Coffee
☐ Tea
☑ Sugar
✓ Salt
○ Pepper
✅ Flour
''';
    expect(TextGroceryListParser.parse(input), [
      (name: 'Milk', completed: false),
      (name: 'Eggs', completed: true),
      (name: 'Bread', completed: true),
      (name: 'Butter', completed: false),
      (name: 'Coffee', completed: true),
      (name: 'Tea', completed: false),
      (name: 'Sugar', completed: true),
      (name: 'Salt', completed: true),
      (name: 'Pepper', completed: false),
      (name: 'Flour', completed: true),
    ]);
  });

  test('ignores blank lines, trims whitespace, and deduplicates', () {
    const input = '''

   -   Milk   
  milk
  [x] MILK
  -   
  Eggs

''';
    expect(TextGroceryListParser.parse(input), [
      (name: 'Milk', completed: false),
      (name: 'Eggs', completed: false),
    ]);
  });

  test('caps item count and truncates overly long names', () {
    final longName = 'a' * (SharedGroceryListCodec.maxNameLength + 25);
    final manyLines = [
      longName,
      for (var i = 1; i <= SharedGroceryListCodec.maxItems + 10; i++) 'Item $i',
    ].join('\n');

    final parsed = TextGroceryListParser.parse(manyLines);
    expect(parsed.length, SharedGroceryListCodec.maxItems);
    expect(parsed.first.name.length, SharedGroceryListCodec.maxNameLength);
  });
}
