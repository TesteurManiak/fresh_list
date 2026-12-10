import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/update_checker/version.dart';

import '../../../test_utils/test_variant.dart';

void main() {
  group('Version', () {
    group('parse', () {
      final validVersionVariant = ValueVariant<String>({'2.1.3+7', 'v2.1.3+7'});

      testVariant('valid version string', () {
        final versionString = validVersionVariant.currentValue!;
        final version = Version.parse(versionString);

        final cleanedUpVersionString = versionString.replaceAll(
          RegExp('^v'),
          '',
        );

        expect(version.toString(), cleanedUpVersionString);
      }, variant: validVersionVariant);
    });
  });
}
