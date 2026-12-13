import 'package:flutter_test/flutter_test.dart';
import 'package:shadow/models/breach.dart';
import 'package:shadow/models/scan.dart';
import 'package:shadow/services/password_service.dart';
import 'package:shadow/services/score.dart';

void main() {
  test('email not found parses as empty report', () {
    expect(BreachReport.fromJson({'ExposedBreaches': null}).breaches, isEmpty);
  });

  test('breach fields are parsed', () {
    final breach = Breach.fromJson(
        {'breach': 'Demo', 'xposed_date': '2020', 'xposed_data': 'A;B'});
    expect(breach.exposedData, ['A', 'B']);
  });

  test('finds hash suffix in range response', () {
    expect(PasswordService.countInRange('AAA:1\r\nBBB:7', 'BBB'), 7);
    expect(PasswordService.countInRange('AAA:1', 'CCC'), 0);
  });

  test('only the latest scan of each type affects the score', () {
    expect(
      privacyScore(const [
        Scan(type: ScanType.email, findings: 2),
        Scan(type: ScanType.password, findings: 5),
        Scan(type: ScanType.email, findings: 9),
      ]),
      50,
    );
  });
}
