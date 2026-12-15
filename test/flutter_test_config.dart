import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

const _testFontAssetPrefix = '__test_google_fonts__/';

const _appGoogleFontFamilies = <String>[
  'Google Sans',
  'Google Sans Code',
  'Roboto',
  'Unbounded',
];

const _fontWeightVariants = <String>[
  'Thin',
  'ThinItalic',
  'ExtraLight',
  'ExtraLightItalic',
  'Light',
  'LightItalic',
  'Regular',
  'Italic',
  'Medium',
  'MediumItalic',
  'SemiBold',
  'SemiBoldItalic',
  'Bold',
  'BoldItalic',
  'ExtraBold',
  'ExtraBoldItalic',
  'Black',
  'BlackItalic',
];

/// Configures the test environment for all tests under `test/`.
///
/// Disables `google_fonts` runtime HTTP fetching and preloads stub font assets
/// before tests run so widget tests don't log font-loading errors or schedule
/// asynchronous font-change callbacks during test teardown.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  await _installGoogleFontsTestAssets();
  await _precacheAppGoogleFonts();

  await testMain();
}

Future<void> _installGoogleFontsTestAssets() async {
  final manifest = <Object?, Object?>{};

  try {
    final existingBytes = await rootBundle.load('AssetManifest.bin');
    final decoded = const StandardMessageCodec().decodeMessage(existingBytes);
    if (decoded is Map<Object?, Object?>) {
      manifest.addAll(decoded);
    }
  } catch (_) {
    // Allow running with --no-test-assets where AssetManifest.bin is absent.
  }

  for (final family in _appGoogleFontFamilies) {
    final apiFamily = family.replaceAll(' ', '');
    for (final variant in _fontWeightVariants) {
      final assetPath = '$_testFontAssetPrefix$apiFamily-$variant.ttf';
      manifest.putIfAbsent(
        assetPath,
        () => <Object?>[
          <String, Object?>{'asset': assetPath},
        ],
      );
    }
  }

  final patchedManifest = const StandardMessageCodec().encodeMessage(manifest);
  final emptyFont = ByteData(0);

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
        if (message == null) return null;
        final key = utf8.decode(
          message.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
        );

        if (key == 'AssetManifest.bin') {
          return patchedManifest;
        }
        if (key.startsWith(_testFontAssetPrefix)) {
          return emptyFont;
        }

        final completer = Completer<ByteData?>();
        ui.PlatformDispatcher.instance.sendPlatformMessage(
          'flutter/assets',
          message,
          completer.complete,
        );
        return completer.future;
      });
}

Future<void> _precacheAppGoogleFonts() async {
  await GoogleFonts.pendingFonts([
    for (final family in _appGoogleFontFamilies)
      for (final weight in ui.FontWeight.values)
        for (final style in ui.FontStyle.values)
          GoogleFonts.getFont(family, fontWeight: weight, fontStyle: style),
  ]);
}
