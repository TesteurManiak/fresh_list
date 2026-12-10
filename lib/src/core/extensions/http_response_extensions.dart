import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

extension HttpResponseExtension on http.Response {
  bool get isSuccessful => statusCode >= 200 && statusCode < 300;

  Map<String, dynamic>? jsonBody() {
    try {
      final decoded = jsonDecode(body);
      log(body, name: 'HTTP Response Body');
      if (decoded case Map<String, dynamic>()) return decoded;
      throw const FormatException('Response body is not a JSON object');
    } on FormatException {
      return null;
    }
  }
}
