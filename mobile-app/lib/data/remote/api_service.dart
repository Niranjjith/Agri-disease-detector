import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import '../../core/constants/app_constants.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  // Disease Detection
  Future<Map<String, dynamic>> predictDisease(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(imagePath),
      });
      
      final response = await _dio.post(
        '${AppConstants.aiModelUrl}/predict',
        data: formData,
      );
      
      return response.data;
    } catch (e) {
      throw Exception('Failed to predict disease: $e');
    }
  }

  Future<Map<String, dynamic>> predictDiseaseStream(List<int> imageBytes) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(imageBytes, filename: 'frame.jpg'),
      });
      
      final response = await _dio.post(
        '${AppConstants.aiModelUrl}/predict',
        data: formData,
      );
      
      return response.data;
    } catch (e) {
      throw Exception('Failed to predict disease: $e');
    }
  }

  Future<void> uploadDetection(Map<String, dynamic> detection) async {
    try {
      await _dio.post('/api/detections', data: detection);
    } catch (e) {
      throw Exception('Failed to upload detection: $e');
    }
  }

  // Weather API
  Future<Map<String, dynamic>> getWeatherData(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${AppConstants.openWeatherMapUrl}/weather?lat=$lat&lon=$lon&appid=${AppConstants.weatherApiKey}&units=metric',
        ),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Weather API error: $e');
    }
  }

  Future<Map<String, dynamic>> getDiseaseRiskForecast(
    double lat,
    double lon,
    Map<String, dynamic> weatherData,
  ) async {
    try {
      final response = await _dio.post(
        '/api/weather/disease-risk',
        data: {
          'latitude': lat,
          'longitude': lon,
          'weather': weatherData,
        },
      );
      
      return response.data;
    } catch (e) {
      throw Exception('Failed to get disease risk: $e');
    }
  }

  // NDVI/Satellite Data
  Future<Map<String, dynamic>> getNdviData(double lat, double lon) async {
    try {
      final response = await _dio.get(
        '/api/satellite/ndvi',
        queryParameters: {
          'lat': lat,
          'lon': lon,
        },
      );
      
      return response.data;
    } catch (e) {
      throw Exception('Failed to get NDVI data: $e');
    }
  }

  // Sensor Data
  Future<List<Map<String, dynamic>>> getSensorData(String farmId) async {
    try {
      final response = await _dio.get('/api/sensors/$farmId');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw Exception('Failed to get sensor data: $e');
    }
  }

  // Collaboration
  Future<List<Map<String, dynamic>>> getCollaborators(String farmId) async {
    try {
      final response = await _dio.get('/api/collaborations/$farmId');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw Exception('Failed to get collaborators: $e');
    }
  }

  Future<void> shareAlert(Map<String, dynamic> alert) async {
    try {
      await _dio.post('/api/collaborations/share', data: alert);
    } catch (e) {
      throw Exception('Failed to share alert: $e');
    }
  }

  // Chat
  Future<List<Map<String, dynamic>>> getChatMessages(String conversationId) async {
    try {
      final response = await _dio.get('/api/chat/$conversationId');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw Exception('Failed to get chat messages: $e');
    }
  }

  Future<void> sendChatMessage(Map<String, dynamic> message) async {
    try {
      await _dio.post('/api/chat/send', data: message);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
}

