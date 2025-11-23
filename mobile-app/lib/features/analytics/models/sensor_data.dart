class SensorData {
  final String id;
  final String sensorType;
  final double value;
  final String unit;
  final DateTime timestamp;

  SensorData({
    required this.id,
    required this.sensorType,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sensor_type': sensorType,
      'value': value,
      'unit': unit,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      id: json['id'] ?? '',
      sensorType: json['sensor_type'] ?? json['sensorType'] ?? '',
      value: (json['value'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}

