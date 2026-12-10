import 'dart:convert';
import 'dart:io' as io;

import 'package:http/http.dart' as http;

extension HttpResponseExtension on http.Response {
  /// Returns `true` if the response status code indicates success (2xx).
  bool get isSuccessful =>
      statusCode >= io.HttpStatus.ok &&
      statusCode < io.HttpStatus.multipleChoices;

  /// Parses the response body as a JSON object and returns it as a map.
  ///
  /// Returns `null` if the body is not a valid JSON object.
  Map<String, dynamic>? jsonBody() {
    try {
      final decoded = jsonDecode(body);
      if (decoded case Map<String, dynamic>()) return decoded;
      throw const FormatException('Response body is not a JSON object');
    } on FormatException {
      return null;
    }
  }
}
