enum ScanType { email, password, image }

class Scan {
  const Scan({required this.type, required this.findings, this.createdAt});

  final ScanType type;

  /// Number of breaches (email), times seen in leaks (password)
  /// or private items found (image).
  final int findings;

  /// Null until the server sets the time.
  final DateTime? createdAt;

  factory Scan.fromJson(Map<String, dynamic> json, {DateTime? createdAt}) =>
      Scan(
        type: ScanType.values.byName(json['type'] as String),
        findings: (json['findings'] as num).toInt(),
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {'type': type.name, 'findings': findings};
}
