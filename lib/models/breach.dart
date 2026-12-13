class Breach {
  const Breach({
    required this.name,
    required this.year,
    required this.exposedData,
  });

  final String name;
  final String year;
  final List<String> exposedData;

  factory Breach.fromJson(Map<String, dynamic> json) => Breach(
        name: json['breach']?.toString() ?? 'Unknown',
        year: json['xposed_date']?.toString() ?? '',
        exposedData: (json['xposed_data']?.toString() ?? '')
            .split(';')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      );
}

class BreachReport {
  const BreachReport(this.breaches);

  final List<Breach> breaches;

  /// `ExposedBreaches` is null when the email was not found.
  factory BreachReport.fromJson(Map<String, dynamic> json) {
    final exposed = json['ExposedBreaches'] as Map<String, dynamic>?;
    final list = exposed?['breaches_details'] as List<dynamic>? ?? const [];
    return BreachReport(
      list.map((e) => Breach.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
