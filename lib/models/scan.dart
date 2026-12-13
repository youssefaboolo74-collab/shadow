enum ScanType { email, password }

class Scan {
  const Scan({required this.type, required this.findings});

  final ScanType type;

  /// Number of breaches (email) or times seen in leaks (password).
  final int findings;

  factory Scan.fromJson(Map<String, dynamic> json) => Scan(
        type: ScanType.values.byName(json['type'] as String),
        findings: (json['findings'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {'type': type.name, 'findings': findings};
}
