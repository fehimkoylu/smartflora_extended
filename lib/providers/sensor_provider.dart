import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';
import '../models/automation_rule.dart';
import '../services/mock_sensor_service.dart';
import '../services/database_service.dart';

class SensorProvider with ChangeNotifier {
  final MockSensorService _sensorService = MockSensorService();
  final DatabaseService _dbService = DatabaseService();

  final Map<String, SensorData> _latestData = {};
  final Map<String, List<SensorData>> _historicalData = {};
  final Map<String, StreamSubscription> _subscriptions = {};
  
  List<Zone> _zones = [];

  List<Zone> get zones => _zones;

  SensorProvider() {
    _zones = _sensorService.getInitialZones();
    for (var zone in _zones) {
      _startListening(zone.id);
      _loadHistory(zone.id);
    }
  }

  SensorData? getLatestData(String zoneId) => _latestData[zoneId];
  List<SensorData> getHistory(String zoneId) => _historicalData[zoneId] ?? [];

  void _startListening(String zoneId) {
    _subscriptions[zoneId]?.cancel();
    _subscriptions[zoneId] = _sensorService.getSensorStream(zoneId).listen((data) {
      _latestData[zoneId] = data;
      
      // Update local history list for immediate UI feedback
      if (!_historicalData.containsKey(zoneId)) {
        _historicalData[zoneId] = [];
      }
      _historicalData[zoneId]!.insert(0, data);
      if (_historicalData[zoneId]!.length > 50) {
        _historicalData[zoneId]!.removeLast();
      }

      // Persist to database
      _dbService.insertLog(zoneId, data);
      
      notifyListeners();
    });
  }

  Future<void> _loadHistory(String zoneId) async {
    final history = await _dbService.getLogs(zoneId);
    _historicalData[zoneId] = history;
    notifyListeners();
  }

  void togglePump(String zoneId) {
    final zoneIndex = _zones.indexWhere((z) => z.id == zoneId);
    if (zoneIndex != -1) {
      _zones[zoneIndex].isPumpOn = !_zones[zoneIndex].isPumpOn;
      notifyListeners();
    }
  }

  void toggleFan(String zoneId) {
    final zoneIndex = _zones.indexWhere((z) => z.id == zoneId);
    if (zoneIndex != -1) {
      _zones[zoneIndex].isFanOn = !_zones[zoneIndex].isFanOn;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (var sub in _subscriptions.values) {
      sub.cancel();
    }
    super.dispose();
  }
}
