class SensorData {
  final double temperature;
  final double humidity;
  final double lightIntensity;
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.lightIntensity,
    required this.timestamp,
  });

  Map<String, dynamic> toMap(String zoneId) {
    return {
      'zoneId': zoneId,
      'temperature': temperature,
      'humidity': humidity,
      'lightIntensity': lightIntensity,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      temperature: map['temperature'],
      humidity: map['humidity'],
      lightIntensity: map['lightIntensity'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

enum ZoneType { gilaburu, rose, endemic }

class Zone {
  final String id;
  final String name;
  final ZoneType type;
  final String description;
  bool isPumpOn;
  bool isFanOn;

  Zone({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    this.isPumpOn = false,
    this.isFanOn = false,
  });
}
