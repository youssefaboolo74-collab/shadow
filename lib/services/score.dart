import '../models/scan.dart';

int penaltyFor(Scan scan) {
  if (scan.findings == 0) return 0;
  return switch (scan.type) {
    ScanType.email => (scan.findings * 10).clamp(0, 40),
    ScanType.password => 30,
    ScanType.image => 10,
  };
}

/// [scans] must be newest first; only the latest scan of each type counts.
int? privacyScore(List<Scan> scans) {
  if (scans.isEmpty) return null;
  final latest = <ScanType, Scan>{};
  for (final scan in scans) {
    latest.putIfAbsent(scan.type, () => scan);
  }
  return 100 - latest.values.fold<int>(0, (sum, s) => sum + penaltyFor(s));
}
