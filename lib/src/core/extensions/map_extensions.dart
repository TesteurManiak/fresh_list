extension JsonExtensions on Map<String, dynamic> {
  /// Decodes the current map using the provided [decoder] function.
  ///
  /// Returns the decoded object if successful, or `null` if decoding fails.
  T? decode<T>(T Function(Map<String, dynamic>) decoder) {
    try {
      return decoder(this);
    } on FormatException {
      return null;
      // Can be thrown if the map cannot be decoded by the provided decoder.
      // ignore: avoid_catching_errors
    } on TypeError {
      return null;
    }
  }
}
