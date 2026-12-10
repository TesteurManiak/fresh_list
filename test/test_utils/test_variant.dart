import 'package:flutter_test/flutter_test.dart';
import 'package:meta/meta.dart';

@isTest
void testVariant(
  String description,
  dynamic Function() body, {
  required TestVariant<Object?> variant,
  Timeout? timeout,
  bool? skip,
  dynamic tags,
  int? retry,
}) {
  assert(variant.values.isNotEmpty, 'Variant must have at least one value');

  for (final value in variant.values) {
    final variationDesc = variant.describeValue(value);
    final combinedDesc = variationDesc.isNotEmpty
        ? '$description (variant: $variationDesc)'
        : description;

    test(
      combinedDesc,
      () async {
        Object? memento;
        try {
          memento = await variant.setUp(value);
          await body();
        } finally {
          await variant.tearDown(value, memento);
        }
      },
      timeout: timeout,
      skip: skip,
      tags: tags,
      retry: retry,
    );
  }
}
