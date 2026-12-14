enum ScanType { email, password, image }

class Scan {
  const Scan({required this.type, required this.findings});

  final ScanType type;

  /// Number of breaches (email) times seen in leaks (password)
  /// or private items found (image).
  final int findings;

  factory Scan.fromJson(Map<String, dynamic> json) => Scan(
        type: ScanType.values.byName(json['type'] as String),
        findings: (json['findings'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {'type': type.name, 'findings': findings};
}
