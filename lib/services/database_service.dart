import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';
import '../models/automation_rule.dart';

/// Singleton service that manages persistence for sensor logs, automation rules,
/// and action logs. Uses sqflite on native platforms and mock storage on web.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  // Mock storage for web
  final List<Map<String, dynamic>> _mockSensorLogs = [];
  final List<Map<String, dynamic>> _mockAutomationRules = [];
  final List<Map<String, dynamic>> _mockActionLogs = [];

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  /// Returns the initialized database instance for native platforms.
  /// On web, this throws because mock storage is used instead.
  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Use mock storage on web');
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Opens the local SQLite database and initializes it if necessary.
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'smart_flora.db');
    return await openDatabase(path, version: 1, onCreate: _onInit);
  }

  /// Initializes the required database tables during initial database setup.
  Future<void> _onInit(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sensor_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        zoneId TEXT,
        temperature REAL,
        humidity REAL,
        lightIntensity REAL,
        timestamp TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE automation_rules(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        zoneId TEXT,
        target INTEGER,
        condition INTEGER,
        threshold REAL,
        action INTEGER,
        isActive INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE action_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        zoneId TEXT,
        ruleId INTEGER,
        action TEXT,
        sensorValue REAL,
        threshold REAL,
        timestamp TEXT
      )
    ''');
  }

  // Sensor Logs Methods

  /// Inserts a new sensor log entry for the specified zone.
  /// Uses mock storage when running on the web.
  Future<void> insertLog(String zoneId, SensorData data) async {
    if (kIsWeb) {
      _mockSensorLogs.add({
        ...data.toMap(zoneId),
        'id': _mockSensorLogs.length + 1,
      });
      return;
    }
    final db = await database;
    await db.insert('sensor_logs', data.toMap(zoneId));
  }

  /// Reads the latest sensor log entries for a zone, ordered by timestamp.
  Future<List<SensorData>> getLogs(String zoneId, {int limit = 50}) async {
    if (kIsWeb) {
      return _mockSensorLogs
          .where((log) => log['zoneId'] == zoneId)
          .take(limit)
          .map((map) => SensorData.fromMap(map))
          .toList();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sensor_logs',
      where: 'zoneId = ?',
      whereArgs: [zoneId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );

    return List.generate(maps.length, (i) {
      return SensorData.fromMap(maps[i]);
    });
  }

  // Automation Rules Methods

  /// Inserts a new automation rule and returns the generated rule id.
  Future<int> insertRule(AutomationRule rule) async {
    if (kIsWeb) {
      final id = _mockAutomationRules.length + 1;
      _mockAutomationRules.add({...rule.toMap(), 'id': id});
      return id;
    }
    final db = await database;
    return await db.insert('automation_rules', rule.toMap());
  }

  /// Loads all automation rules for a single zone.
  Future<List<AutomationRule>> getRules(String zoneId) async {
    if (kIsWeb) {
      return _mockAutomationRules
          .where((rule) => rule['zoneId'] == zoneId)
          .map((map) => AutomationRule.fromMap(map))
          .toList();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'automation_rules',
      where: 'zoneId = ?',
      whereArgs: [zoneId],
    );

    return List.generate(maps.length, (i) {
      return AutomationRule.fromMap(maps[i]);
    });
  }

  /// Updates an existing automation rule in the database.
  Future<void> updateRule(AutomationRule rule) async {
    if (kIsWeb) {
      final index = _mockAutomationRules.indexWhere((r) => r['id'] == rule.id);
      if (index != -1) {
        _mockAutomationRules[index] = rule.toMap();
      }
      return;
    }
    final db = await database;
    await db.update(
      'automation_rules',
      rule.toMap(),
      where: 'id = ?',
      whereArgs: [rule.id],
    );
  }

  /// Deletes an automation rule by its database id.
  Future<void> deleteRule(int id) async {
    if (kIsWeb) {
      _mockAutomationRules.removeWhere((r) => r['id'] == id);
      return;
    }
    final db = await database;
    await db.delete('automation_rules', where: 'id = ?', whereArgs: [id]);
  }

  // Action Log Methods

  /// Appends a rule execution log entry for diagnostics and history.
  Future<void> insertActionLog(
    String zoneId,
    int? ruleId,
    String action,
    double sensorValue,
    double threshold,
  ) async {
    final log = {
      'zoneId': zoneId,
      'ruleId': ruleId,
      'action': action,
      'sensorValue': sensorValue,
      'threshold': threshold,
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (kIsWeb) {
      _mockActionLogs.add({...log, 'id': _mockActionLogs.length + 1});
      return;
    }
    final db = await database;
    await db.insert('action_logs', log);
  }

  /// Retrieves logged rule execution actions for a given zone.
  Future<List<Map<String, dynamic>>> getActionLogs(
    String zoneId, {
    int limit = 100,
  }) async {
    if (kIsWeb) {
      return _mockActionLogs
          .where((log) => log['zoneId'] == zoneId)
          .take(limit)
          .toList();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'action_logs',
      where: 'zoneId = ?',
      whereArgs: [zoneId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps;
  }
}
