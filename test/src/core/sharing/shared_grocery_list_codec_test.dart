import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/models/grocery.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/core/sharing/shared_grocery_list_codec.dart';

void main() {
  Grocery grocery(
    String name, {
    bool completed = false,
    int id = 1,
    int order = 0,
    int listId = 0,
  }) => Grocery(
    id: GroceryId(id),
    listId: GroceryListId(listId),
    order: order,
    name: name,
    updatedAt: DateTime(2026).add(Duration(seconds: id)),
    completed: completed,
  );

  group('SharedGroceryListCodec', () {
    test(
      'round-trips arbitrary valid Grocery lists and strips local metadata',
      () async {
        final nameStrategy = stringStrategy(
          minLength: 1,
          maxLength: SharedGroceryListCodec.maxNameLength,
        ).where((s) => s.trim().isNotEmpty);

        final groceryStrategy =
            combine4(
              nameStrategy,
              elementOf([false, true]),
              intStrategy(min: 0, max: 10000),
              intStrategy(min: 0, max: 500),
            ).map(
              (parts) => grocery(
                parts.$1,
                completed: parts.$2,
                id: parts.$3,
                order: parts.$4,
                listId: parts.$3 % 10,
              ),
            );

        await forAll(listStrategy(groceryStrategy, maxLength: 40), (items) {
          final encoded = SharedGroceryListCodec.encode(items);
          final decoded = SharedGroceryListCodec.decode(encoded);
          expect(decoded, [
            for (final g in items)
              (name: g.name.trim(), completed: g.completed),
          ]);
        });
      },
    );

    test('rejects blank or whitespace-only item names', () async {
      final blankNameStrategy = stringStrategy(
        maxLength: 20,
        charset: ' \t\n\r',
      );

      await forAll(blankNameStrategy, (blankName) {
        final bytes = SharedGroceryListCodec.encode([grocery(blankName)]);
        expect(
          () => SharedGroceryListCodec.decode(bytes),
          throwsFormatException,
        );
      });
    });

    test('rejects overlong item names', () async {
      final overlongNameStrategy = stringStrategy(
        minLength: SharedGroceryListCodec.maxNameLength + 1,
        maxLength: SharedGroceryListCodec.maxNameLength + 50,
      ).where((s) => s.trim().isNotEmpty);

      await forAll(overlongNameStrategy, (overlongName) {
        final bytes = SharedGroceryListCodec.encode([grocery(overlongName)]);
        expect(
          () => SharedGroceryListCodec.decode(bytes),
          throwsFormatException,
        );
      });
    });

    test('rejects unsupported schema versions', () async {
      final unsupportedVersionStrategy = intStrategy(
        min: -50,
        max: 50,
      ).where((v) => v != SharedGroceryListCodec.version);

      await forAll(unsupportedVersionStrategy, (version) {
        final payload = jsonEncode({'version': version, 'items': <Object>[]});
        expect(
          () => SharedGroceryListCodec.decode(
            Uint8List.fromList(utf8.encode(payload)),
          ),
          throwsFormatException,
        );
      });
    });

    test('rejects structurally malformed payloads', () {
      const item = '{"name": "a", "completed": false}';
      final invalid = [
        'not json',
        '{"version": 1}',
        '{"version": 1, "items": [{"name": 3, "completed": false}]}',
        '{"version": 1, "items": [${List.filled(501, item).join(',')}]}',
      ];

      for (final payload in invalid) {
        expect(
          () => SharedGroceryListCodec.decode(
            Uint8List.fromList(utf8.encode(payload)),
          ),
          throwsFormatException,
          reason: payload.length > 80 ? payload.substring(0, 80) : payload,
        );
      }
    });
  });
}
