import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../data/remote/api_service.dart';
import 'database_helper.dart';

class OfflineSyncService {
  static final OfflineSyncService instance = OfflineSyncService._init();
  final DatabaseHelper _db = DatabaseHelper.instance;
  final ApiService _api = ApiService();
  Timer? _syncTimer;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  OfflineSyncService._init();

  Future<void> initialize() async {
    // Check connectivity
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (ConnectivityResult result) {
        if (result != ConnectivityResult.none) {
          startAutoSync();
        } else {
          stopAutoSync();
        }
      },
    );

    // Start auto-sync if online
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      startAutoSync();
    }
  }

  void startAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      const Duration(seconds: 60), // Sync every minute
      (_) => syncAll(),
    );
    // Immediate sync
    syncAll();
  }

  void stopAutoSync() {
    _syncTimer?.cancel();
  }

  Future<void> syncAll() async {
    try {
      await syncDetections();
      await syncWeatherData();
      await syncSensorData();
      await syncAlerts();
      await syncCollaborations();
      await syncChatMessages();
    } catch (e) {
      print('Sync error: $e');
    }
  }

  Future<void> syncDetections() async {
    final unsynced = await _db.getUnsyncedDetections();
    for (final detection in unsynced) {
      try {
        await _api.uploadDetection(detection);
        await _db.markDetectionSynced(detection['id']);
      } catch (e) {
        print('Failed to sync detection ${detection['id']}: $e');
      }
    }
  }

  Future<void> syncWeatherData() async {
    // Similar implementation for weather data
  }

  Future<void> syncSensorData() async {
    // Similar implementation for sensor data
  }

  Future<void> syncAlerts() async {
    // Similar implementation for alerts
  }

  Future<void> syncCollaborations() async {
    // Similar implementation for collaborations
  }

  Future<void> syncChatMessages() async {
    // Similar implementation for chat messages
  }

  void dispose() {
    _syncTimer?.cancel();
    _connectivitySubscription?.cancel();
  }
}

