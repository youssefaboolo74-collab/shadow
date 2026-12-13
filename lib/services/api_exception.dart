import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// GET with a timeout, turning network failures into readable messages.
Future<String> safeGet(http.Client client, Uri uri) async {
  try {
    final response = await client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) return response.body;
    if (response.statusCode == 429) {
      throw const ApiException('Too many requests. Try again later.');
    }
    throw ApiException('Server error (${response.statusCode}).');
  } on TimeoutException {
    throw const ApiException('The request timed out.');
  } on SocketException {
    throw const ApiException('No internet connection.');
  } on http.ClientException {
    throw const ApiException('Could not reach the server.');
  }
}
