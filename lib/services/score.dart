import '../models/scan.dart';

int penaltyFor(Scan scan) {
  if (scan.findings == 0) return 0;
  return switch (scan.type) {
    ScanType.email => (scan.findings * 10).clamp(0, 40),
    ScanType.password => 30,
    ScanType.image => 10,
  };
}

/// The newest scan of each type. [scans] must be newest first.
Map<ScanType, Scan> latestScans(List<Scan> scans) {
  final latest = <ScanType, Scan>{};
  for (final scan in scans) {
    latest.putIfAbsent(scan.type, () => scan);
  }
  return latest;
}

int? privacyScore(List<Scan> scans) {
  if (scans.isEmpty) return null;
  return 100 -
      latestScans(scans)
          .values
          .fold<int>(0, (sum, s) => sum + penaltyFor(s));
}

/// Short description of a result, used on the dashboard and in the history.
String resultText(Scan scan) {
  final n = scan.findings;
  return switch (scan.type) {
    ScanType.email => n == 0 ? 'No breaches found' : 'Found in $n breaches',
    ScanType.password => n == 0 ? 'Not found in leaks' : 'Password has leaked',
    ScanType.image => n == 0 ? 'Nothing sensitive' : '$n private items found',
  };
}
