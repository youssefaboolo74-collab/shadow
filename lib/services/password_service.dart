import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class PasswordService {
  PasswordService(this._client);
  final http.Client _client;

  /// k-anonymity: only the first 5 characters of the SHA-1 hash are sent.
  Future<int> timesLeaked(String password) async {
    final hash = sha1.convert(utf8.encode(password)).toString().toUpperCase();
    final body = await safeGet(
      _client,
      Uri.https('api.pwnedpasswords.com', '/range/${hash.substring(0, 5)}'),
    );
    return countInRange(body, hash.substring(5));
  }

  static int countInRange(String body, String suffix) {
    for (final line in const LineSplitter().convert(body)) {
      final parts = line.split(':');
      if (parts.length == 2 && parts[0] == suffix) {
        return int.tryParse(parts[1].trim()) ?? 0;
      }
    }
    return 0;
  }
}
