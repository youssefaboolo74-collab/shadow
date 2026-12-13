import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/breach.dart';
import 'api_exception.dart';

class BreachService {
  BreachService(this._client);
  final http.Client _client;

  Future<BreachReport> checkEmail(String email) async {
    final uri = Uri.https(
      'api.xposedornot.com',
      '/v1/breach-analytics',
      {'email': email},
    );
    final body = await safeGet(_client, uri);
    try {
      return BreachReport.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    }
  }
}
