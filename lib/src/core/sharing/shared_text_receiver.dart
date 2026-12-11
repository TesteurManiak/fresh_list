import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/sharing/gen/shared_text_api.g.dart';

/// Holds plain text shared into FreshList from another Android app via
/// `Intent.ACTION_SEND`.
final sharedTextProvider = NotifierProvider<SharedTextNotifier, String?>(
  SharedTextNotifier.new,
);

class SharedTextNotifier extends Notifier<String?>
    implements SharedTextFlutterApi {
  final _flutterRegistrar = SharedTextFlutterApiRegistrar();

  @override
  String? build() {
    if (kIsWeb || !Platform.isAndroid) return null;

    _flutterRegistrar.register(this);
    ref.onDispose(() => _flutterRegistrar.unregister(this));

    final initial = SharedTextHostApiForNativeInterop.getInstance()
        ?.getInitialSharedText();

    if (initial == null) return null;
    return initial.trim().isNotEmpty ? initial : null;
  }

  @override
  void onSharedText(String text) {
    if (text.trim().isNotEmpty) state = text;
  }

  void clear() => state = null;
}
