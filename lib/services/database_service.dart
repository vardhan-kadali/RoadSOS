import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    
    String path = join(await getDatabasesPath(), 'roadsos.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE incidents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT,
            latitude REAL,
            longitude REAL,
            risk_score INTEGER,
            severity TEXT,
            impact_force REAL,
            rotation_force REAL,
            speed_change REAL,
            inactivity_duration REAL,
            explanations TEXT,
            ai_source TEXT,
            synced INTEGER,
            false_alarm INTEGER
          )
        ''');
      },
    );
  }

  Future<int> insertIncident(Map<String, dynamic> incident) async {
    await init();
    return await _db!.insert('incidents', incident);
  }

  Future<List<Map<String, dynamic>>> getPendingIncidents() async {
    await init();
    return await _db!.query(
      'incidents',
      where: 'synced = ? AND false_alarm = ?',
      whereArgs: [0, 0],
    );
  }

  Future<List<Map<String, dynamic>>> getAllIncidents() async {
    await init();
    return await _db!.query('incidents', orderBy: 'timestamp DESC');
  }

  Future<void> markSynced(int id) async {
    await init();
    await _db!.update(
      'incidents',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markFalseAlarm(int id) async {
    await init();
    await _db!.update(
      'incidents',
      {'false_alarm': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
