class TemperatureReport {
  const TemperatureReport({
    required this.location,
    required this.temperature,
    required this.unit,
    required this.updatedAt,
    required this.windSpeed,
    required this.fromCache,
  });

  final String location;
  final double temperature;
  final String unit;
  final DateTime updatedAt;
  final double windSpeed;
  final bool fromCache;

  factory TemperatureReport.fromApi(Map<String, Object?> json) {
    return TemperatureReport(
      location: json['location'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      unit: json['unit'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      windSpeed: (json['windSpeed'] as num).toDouble(),
      fromCache: false,
    );
  }

  factory TemperatureReport.fromJson(Map<String, Object?> json) {
    return TemperatureReport(
      location: json['location'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      unit: json['unit'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      windSpeed: (json['windSpeed'] as num).toDouble(),
      fromCache: json['fromCache'] as bool? ?? false,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'location': location,
      'temperature': temperature,
      'unit': unit,
      'updatedAt': updatedAt.toIso8601String(),
      'windSpeed': windSpeed,
      'fromCache': fromCache,
    };
  }

  TemperatureReport asCached() {
    return TemperatureReport(
      location: location,
      temperature: temperature,
      unit: unit,
      updatedAt: updatedAt,
      windSpeed: windSpeed,
      fromCache: true,
    );
  }
}
