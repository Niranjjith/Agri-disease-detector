class WeatherData {
  final double temperature;
  final double humidity;
  final double? rainfall;
  final double windSpeed;
  final String condition;
  final DateTime timestamp;
  final double? diseaseRisk;

  WeatherData({
    required this.temperature,
    required this.humidity,
    this.rainfall,
    required this.windSpeed,
    required this.condition,
    required this.timestamp,
    this.diseaseRisk,
  });

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'rainfall': rainfall,
      'wind_speed': windSpeed,
      'condition': condition,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'disease_risk': diseaseRisk,
    };
  }

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: (json['temperature'] ?? json['temp'] ?? 0.0).toDouble(),
      humidity: (json['humidity'] ?? 0.0).toDouble(),
      rainfall: json['rainfall']?.toDouble() ?? json['rain']?['1h']?.toDouble(),
      windSpeed: (json['wind_speed'] ?? json['wind']?['speed'] ?? 0.0).toDouble(),
      condition: json['condition'] ?? json['weather']?[0]?['main'] ?? 'Unknown',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      diseaseRisk: json['disease_risk']?.toDouble(),
    );
  }
}

