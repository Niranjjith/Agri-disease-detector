import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart' as provider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'features/home/pages/home_page.dart';
import 'state/app_state.dart';
import 'data/local/database_helper.dart';
import 'data/local/offline_sync_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (optional - app works without it)
  bool firebaseInitialized = false;
  try {
    await Firebase.initializeApp();
    firebaseInitialized = true;
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization error: $e');
    print('App will continue without Firebase features (push notifications disabled)');
  }
  
  // Initialize Hive for local storage
  try {
    await Hive.initFlutter();
  } catch (e) {
    print('Hive initialization error: $e');
  }
  
  // Initialize Database
  try {
    await DatabaseHelper.instance.initDatabase();
  } catch (e) {
    print('Database initialization error: $e');
  }
  
  // Initialize Offline Sync Service
  try {
    await OfflineSyncService.instance.initialize();
  } catch (e) {
    print('Offline sync initialization error: $e');
  }
  
  // Initialize Notifications
  try {
    await NotificationService.instance.initialize();
  } catch (e) {
    print('Notification initialization error: $e');
  }
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  
  runApp(
    ProviderScope(
      child: provider.MultiProvider(
        providers: [
          provider.ChangeNotifierProvider(create: (_) => AppState()),
        ],
        child: const AgriDiseaseApp(),
      ),
    ),
  );
}

class AgriDiseaseApp extends StatelessWidget {
  const AgriDiseaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agri Disease Detection',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
