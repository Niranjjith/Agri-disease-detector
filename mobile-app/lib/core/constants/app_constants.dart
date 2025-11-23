class AppConstants {
  // API Endpoints
  static const String baseUrl = 'https://api.agridisease.com';
  static const String aiModelUrl = 'http://localhost:8000';
  static const String wsUrl = 'wss://api.agridisease.com/ws';
  
  // Weather API
  static const String weatherApiKey = 'YOUR_WEATHER_API_KEY';
  static const String openWeatherMapUrl = 'https://api.openweathermap.org/data/2.5';
  
  // Google Earth Engine / Sentinel-2
  static const String earthEngineUrl = 'https://earthengine.googleapis.com';
  
  // Model Paths
  static const String tfliteModelPath = 'assets/models/model.tflite';
  static const String tfliteLabelsPath = 'assets/models/labels.txt';
  
  // Image Processing
  static const int imageSize = 224;
  static const double confidenceThreshold = 0.5;
  
  // Real-time Detection
  static const int detectionIntervalMs = 500; // Detect every 500ms
  static const int maxDetectionFps = 2; // Max 2 detections per second
  
  // Disease Risk Thresholds
  static const double highRiskThreshold = 0.7;
  static const double mediumRiskThreshold = 0.4;
  
  // Weather Risk Factors
  static const double optimalTempMin = 20.0;
  static const double optimalTempMax = 30.0;
  static const double optimalHumidityMin = 40.0;
  static const double optimalHumidityMax = 70.0;
  
  // NDVI Thresholds
  static const double healthyNdviMin = 0.3;
  static const double healthyNdviMax = 1.0;
  static const double stressNdviThreshold = 0.2;
  
  // Sync Intervals
  static const int syncIntervalSeconds = 60; // Sync every minute
  static const int offlineQueueMaxSize = 100;
  
  // Notification Channels
  static const String diseaseAlertChannel = 'disease_alerts';
  static const String weatherAlertChannel = 'weather_alerts';
  static const String generalChannel = 'general';
  
  // Cache Durations
  static const int weatherCacheHours = 1;
  static const int ndviCacheHours = 6;
  
  // Map Settings
  static const double defaultZoom = 15.0;
  static const double maxZoom = 20.0;
  static const double minZoom = 10.0;
}

