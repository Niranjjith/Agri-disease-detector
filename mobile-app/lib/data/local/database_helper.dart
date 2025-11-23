import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('agri_disease.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> initDatabase() async {
    await database;
  }

  Future<void> _createDB(Database db, int version) async {
    // Disease Detections Table
    await db.execute('''
      CREATE TABLE detections (
        id TEXT PRIMARY KEY,
        disease_name TEXT NOT NULL,
        confidence REAL NOT NULL,
        image_path TEXT,
        latitude REAL,
        longitude REAL,
        timestamp INTEGER NOT NULL,
        synced INTEGER DEFAULT 0,
        bounding_boxes TEXT
      )
    ''');

    // Weather Data Table
    await db.execute('''
      CREATE TABLE weather_data (
        id TEXT PRIMARY KEY,
        temperature REAL,
        humidity REAL,
        rainfall REAL,
        wind_speed REAL,
        disease_risk REAL,
        timestamp INTEGER NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Sensor Data Table
    await db.execute('''
      CREATE TABLE sensor_data (
        id TEXT PRIMARY KEY,
        sensor_type TEXT NOT NULL,
        value REAL NOT NULL,
        unit TEXT,
        timestamp INTEGER NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Alerts Table
    await db.execute('''
      CREATE TABLE alerts (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        severity TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        read INTEGER DEFAULT 0,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Collaboration Table
    await db.execute('''
      CREATE TABLE collaborations (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        farm_id TEXT,
        role TEXT,
        timestamp INTEGER NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Chat Messages Table
    await db.execute('''
      CREATE TABLE chat_messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_detections_timestamp ON detections(timestamp)');
    await db.execute('CREATE INDEX idx_detections_synced ON detections(synced)');
    await db.execute('CREATE INDEX idx_weather_timestamp ON weather_data(timestamp)');
    await db.execute('CREATE INDEX idx_sensor_timestamp ON sensor_data(timestamp)');
  }

  // Detection Methods
  Future<int> insertDetection(Map<String, dynamic> detection) async {
    final db = await database;
    return await db.insert('detections', detection);
  }

  Future<List<Map<String, dynamic>>> getUnsyncedDetections() async {
    final db = await database;
    return await db.query(
      'detections',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  Future<void> markDetectionSynced(String id) async {
    final db = await database;
    await db.update(
      'detections',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Weather Methods
  Future<int> insertWeatherData(Map<String, dynamic> weather) async {
    final db = await database;
    return await db.insert('weather_data', weather);
  }

  // Sensor Methods
  Future<int> insertSensorData(Map<String, dynamic> sensor) async {
    final db = await database;
    return await db.insert('sensor_data', sensor);
  }

  // Alert Methods
  Future<int> insertAlert(Map<String, dynamic> alert) async {
    final db = await database;
    return await db.insert('alerts', alert);
  }

  Future<List<Map<String, dynamic>>> getUnreadAlerts() async {
    final db = await database;
    return await db.query(
      'alerts',
      where: 'read = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

