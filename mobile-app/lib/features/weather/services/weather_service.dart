import '../../../data/remote/api_service.dart';
import '../models/weather_data.dart';
import '../../../core/constants/app_constants.dart';

class WeatherService {
  final ApiService _apiService = ApiService();

  Future<double> calculateDiseaseRisk(WeatherData weather) async {
    double risk = 0.0;

    // Temperature risk
    if (weather.temperature < AppConstants.optimalTempMin ||
        weather.temperature > AppConstants.optimalTempMax) {
      risk += 0.2;
    }

    // Humidity risk
    if (weather.humidity < AppConstants.optimalHumidityMin ||
        weather.humidity > AppConstants.optimalHumidityMax) {
      risk += 0.3;
    }

    // Rainfall risk (excessive rain increases disease risk)
    if (weather.rainfall != null && weather.rainfall! > 10) {
      risk += 0.2;
    }

    // Wind risk (high wind can spread diseases)
    if (weather.windSpeed > 15) {
      risk += 0.1;
    }

    // High humidity + moderate temperature = ideal for fungal diseases
    if (weather.humidity > 70 && 
        weather.temperature >= 20 && 
        weather.temperature <= 28) {
      risk += 0.2;
    }

    return risk.clamp(0.0, 1.0);
  }

  Future<Map<String, dynamic>> getDiseaseRiskForecast(
    double lat,
    double lon,
  ) async {
    try {
      final weatherJson = await _apiService.getWeatherData(lat, lon);
      final weather = WeatherData.fromJson(weatherJson);
      
      final risk = await calculateDiseaseRisk(weather);
      
      return {
        'risk': risk,
        'weather': weather.toJson(),
        'recommendations': _getRecommendations(risk, weather),
      };
    } catch (e) {
      throw Exception('Failed to get disease risk forecast: $e');
    }
  }

  List<String> _getRecommendations(double risk, WeatherData weather) {
    final recommendations = <String>[];

    if (risk > AppConstants.highRiskThreshold) {
      recommendations.add('High disease risk detected. Consider preventive measures.');
      recommendations.add('Apply fungicides if conditions persist.');
    }

    if (weather.humidity > 70) {
      recommendations.add('High humidity detected. Ensure proper ventilation.');
    }

    if (weather.temperature < AppConstants.optimalTempMin) {
      recommendations.add('Low temperature may stress crops. Monitor closely.');
    }

    if (weather.rainfall != null && weather.rainfall! > 10) {
      recommendations.add('Heavy rainfall detected. Check for waterlogging.');
    }

    return recommendations;
  }
}

