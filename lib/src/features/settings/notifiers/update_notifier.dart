import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Updates are distributed through GitHub releases, which are only available on
/// Android.
final canCheckForUpdatesProvider = Provider<bool>((_) {
  return Platform.isAndroid;
});
