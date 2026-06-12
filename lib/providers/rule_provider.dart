import 'package:flutter/foundation.dart';
import '../models/automation_rule.dart';
import '../models/sensor_data.dart';
import '../services/database_service.dart';
import 'sensor_provider.dart';

/// Provider that loads automation rules, evaluates them against incoming
/// sensor data, and persists rule updates to the database.
class RuleProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final Map<String, List<AutomationRule>> _rules = {};
  final ValueNotifier<String?> lastExecutionMessage = ValueNotifier(null);

  /// Starts a RuleProvider and loads rules for each zone from storage.
  /// Also subscribes to sensor updates to evaluate active rules.
  RuleProvider(SensorProvider sensorProvider) {
    // Initialize rules for all zones
    for (var zone in sensorProvider.zones) {
      _loadRules(zone.id);
    }

    // Listen to sensor updates to trigger rules
    sensorProvider.addListener(() {
      for (var zone in sensorProvider.zones) {
        final data = sensorProvider.getLatestData(zone.id);
        if (data != null) {
          _evaluateRules(zone, data, sensorProvider);
        }
      }
    });
  }

  /// Returns all automation rules defined for a specific zone.
  List<AutomationRule> getRules(String zoneId) => _rules[zoneId] ?? [];

  /// Loads existing rules for the provided zone from the database.
  Future<void> _loadRules(String zoneId) async {
    _rules[zoneId] = await _dbService.getRules(zoneId);
    notifyListeners();
  }

  /// Adds a new automation rule, persists it, and updates the in-memory cache.
  Future<void> addRule(AutomationRule rule) async {
    final id = await _dbService.insertRule(rule);
    final newRule = AutomationRule(
      id: id,
      zoneId: rule.zoneId,
      target: rule.target,
      condition: rule.condition,
      threshold: rule.threshold,
      action: rule.action,
      isActive: rule.isActive,
    );

    if (!_rules.containsKey(rule.zoneId)) {
      _rules[rule.zoneId] = [];
    }
    _rules[rule.zoneId]!.add(newRule);
    notifyListeners();
  }

  /// Toggles the active status of a rule and persists the change.
  Future<void> toggleRuleStatus(AutomationRule rule) async {
    rule.isActive = !rule.isActive;
    await _dbService.updateRule(rule);
    notifyListeners();
  }

  /// Deletes a rule from the database and removes it from cache.
  Future<void> deleteRule(AutomationRule rule) async {
    if (rule.id != null) {
      await _dbService.deleteRule(rule.id!);
      _rules[rule.zoneId]?.removeWhere((r) => r.id == rule.id);
      notifyListeners();
    }
  }

  /// Evaluates all active rules for a zone against the latest sensor reading.
  /// If a rule condition is met, its action is executed.
  void _evaluateRules(
    Zone zone,
    SensorData data,
    SensorProvider sensorProvider,
  ) {
    final zoneRules = _rules[zone.id] ?? [];
    for (var rule in zoneRules) {
      if (!rule.isActive) continue;

      double currentValue;
      switch (rule.target) {
        case RuleTarget.temperature:
          currentValue = data.temperature;
          break;
        case RuleTarget.humidity:
          currentValue = data.humidity;
          break;
        case RuleTarget.light:
          currentValue = data.lightIntensity;
          break;
      }

      bool conditionMet = false;
      if (rule.condition == RuleCondition.greaterThan) {
        conditionMet = currentValue > rule.threshold;
      } else {
        conditionMet = currentValue < rule.threshold;
      }

      if (conditionMet) {
        _executeAction(zone, rule, data, sensorProvider);
      }
    }
  }

  /// Executes a matched automation rule, logs the action, and publishes a
  /// notification message for the UI.
  void _executeAction(
    Zone zone,
    AutomationRule rule,
    SensorData data,
    SensorProvider provider,
  ) async {
    String actionName = '';
    switch (rule.action) {
      case RuleAction.startPump:
        if (!zone.isPumpOn) provider.togglePump(zone.id);
        actionName = 'Pompa başlatıldı';
        break;
      case RuleAction.stopPump:
        if (zone.isPumpOn) provider.togglePump(zone.id);
        actionName = 'Pompa durduruldu';
        break;
      case RuleAction.startFan:
        if (!zone.isFanOn) provider.toggleFan(zone.id);
        actionName = 'Fan başlatıldı';
        break;
      case RuleAction.stopFan:
        if (zone.isFanOn) provider.toggleFan(zone.id);
        actionName = 'Fan durduruldu';
        break;
    }

    // Get sensor value
    double sensorValue;
    switch (rule.target) {
      case RuleTarget.temperature:
        sensorValue = data.temperature;
        break;
      case RuleTarget.humidity:
        sensorValue = data.humidity;
        break;
      case RuleTarget.light:
        sensorValue = data.lightIntensity;
        break;
    }

    // Generate notification message
    final message =
        '${rule.target.name.toUpperCase()} ${rule.condition.name}: $sensorValue - $actionName';

    // Log to database
    await _dbService.insertActionLog(
      zone.id,
      rule.id,
      actionName,
      sensorValue,
      rule.threshold,
    );

    // Notify listeners
    lastExecutionMessage.value = message;
    notifyListeners();
  }
}
