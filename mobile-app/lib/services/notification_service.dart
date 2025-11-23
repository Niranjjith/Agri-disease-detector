import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/constants/app_constants.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  FirebaseMessaging? _firebaseMessaging;
  bool _firebaseAvailable = false;

  NotificationService._init();

  Future<void> initialize() async {
    // Initialize local notifications (works without Firebase)
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Configure notification channels
    await _createNotificationChannels();

    // Initialize Firebase Messaging only if Firebase is available
    try {
      if (Firebase.apps.isNotEmpty) {
        _firebaseMessaging = FirebaseMessaging.instance;
        _firebaseAvailable = true;
        
        // Request permissions
        await _firebaseMessaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        print('Firebase Messaging initialized successfully');
      } else {
        print('Firebase not available - local notifications only');
      }
    } catch (e) {
      print('Firebase Messaging initialization error: $e');
      print('App will use local notifications only');
    }
  }

  Future<void> _createNotificationChannels() async {
    const diseaseChannel = AndroidNotificationChannel(
      AppConstants.diseaseAlertChannel,
      'Disease Alerts',
      description: 'Notifications for disease detections',
      importance: Importance.high,
    );

    const weatherChannel = AndroidNotificationChannel(
      AppConstants.weatherAlertChannel,
      'Weather Alerts',
      description: 'Notifications for weather-based risks',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(diseaseChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(weatherChannel);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    await showLocalNotification(
      title: message.notification?.title ?? 'New Alert',
      body: message.notification?.body ?? '',
      payload: message.data.toString(),
    );
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = AppConstants.generalChannel,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.generalChannel,
      'General Notifications',
      channelDescription: 'General app notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> showDiseaseAlert({
    required String diseaseName,
    required double confidence,
    String? location,
  }) async {
    await showLocalNotification(
      title: 'Disease Detected!',
      body: '$diseaseName detected with ${(confidence * 100).toStringAsFixed(0)}% confidence${location != null ? ' at $location' : ''}',
      channelId: AppConstants.diseaseAlertChannel,
    );
  }

  Future<void> showWeatherAlert({
    required String message,
    required String severity,
  }) async {
    await showLocalNotification(
      title: 'Weather Alert',
      body: message,
      channelId: AppConstants.weatherAlertChannel,
    );
  }

  Future<String?> getFCMToken() async {
    if (_firebaseAvailable && _firebaseMessaging != null) {
      try {
        return await _firebaseMessaging!.getToken();
      } catch (e) {
        print('Error getting FCM token: $e');
        return null;
      }
    }
    return null;
  }
}

