import 'package:flutter/foundation.dart';
import '../features/diagnosis/models/disease_detection.dart';
import '../features/weather/models/weather_data.dart';
import '../features/analytics/models/sensor_data.dart';

class AppState extends ChangeNotifier {
  // User State
  String? _userId;
  String? _userName;
  bool _isOnline = true;
  
  // Detection State
  DiseaseDetection? _currentDetection;
  List<DiseaseDetection> _detectionHistory = [];
  bool _isDetecting = false;
  
  // Weather State
  WeatherData? _currentWeather;
  double _diseaseRisk = 0.0;
  
  // Analytics State
  List<SensorData> _sensorData = [];
  bool _isLoadingAnalytics = false;
  
  // Collaboration State
  List<String> _collaborators = [];
  List<Map<String, dynamic>> _sharedAlerts = [];
  
  // Getters
  String? get userId => _userId;
  String? get userName => _userName;
  bool get isOnline => _isOnline;
  DiseaseDetection? get currentDetection => _currentDetection;
  List<DiseaseDetection> get detectionHistory => _detectionHistory;
  bool get isDetecting => _isDetecting;
  WeatherData? get currentWeather => _currentWeather;
  double get diseaseRisk => _diseaseRisk;
  List<SensorData> get sensorData => _sensorData;
  bool get isLoadingAnalytics => _isLoadingAnalytics;
  List<String> get collaborators => _collaborators;
  List<Map<String, dynamic>> get sharedAlerts => _sharedAlerts;
  
  // Setters
  void setUserId(String? id) {
    _userId = id;
    notifyListeners();
  }
  
  void setUserName(String? name) {
    _userName = name;
    notifyListeners();
  }
  
  void setOnlineStatus(bool status) {
    _isOnline = status;
    notifyListeners();
  }
  
  void setCurrentDetection(DiseaseDetection? detection) {
    _currentDetection = detection;
    if (detection != null) {
      _detectionHistory.insert(0, detection);
      if (_detectionHistory.length > 100) {
        _detectionHistory = _detectionHistory.take(100).toList();
      }
    }
    notifyListeners();
  }
  
  void setDetecting(bool detecting) {
    _isDetecting = detecting;
    notifyListeners();
  }
  
  void setCurrentWeather(WeatherData? weather) {
    _currentWeather = weather;
    notifyListeners();
  }
  
  void setDiseaseRisk(double risk) {
    _diseaseRisk = risk;
    notifyListeners();
  }
  
  void setSensorData(List<SensorData> data) {
    _sensorData = data;
    notifyListeners();
  }
  
  void setLoadingAnalytics(bool loading) {
    _isLoadingAnalytics = loading;
    notifyListeners();
  }
  
  void addCollaborator(String userId) {
    if (!_collaborators.contains(userId)) {
      _collaborators.add(userId);
      notifyListeners();
    }
  }
  
  void addSharedAlert(Map<String, dynamic> alert) {
    _sharedAlerts.insert(0, alert);
    notifyListeners();
  }
  
  void clearDetectionHistory() {
    _detectionHistory.clear();
    notifyListeners();
  }
}

