enum RuleCondition { lessThan, greaterThan }
enum RuleTarget { humidity, temperature, light }
enum RuleAction { startPump, stopPump, startFan, stopFan }

class AutomationRule {
  final int? id;
  final String zoneId;
  final RuleTarget target;
  final RuleCondition condition;
  final double threshold;
  final RuleAction action;
  bool isActive;

  AutomationRule({
    this.id,
    required this.zoneId,
    required this.target,
    required this.condition,
    required this.threshold,
    required this.action,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'zoneId': zoneId,
      'target': target.index,
      'condition': condition.index,
      'threshold': threshold,
      'action': action.index,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory AutomationRule.fromMap(Map<String, dynamic> map) {
    return AutomationRule(
      id: map['id'],
      zoneId: map['zoneId'],
      target: RuleTarget.values[map['target']],
      condition: RuleCondition.values[map['condition']],
      threshold: map['threshold'],
      action: RuleAction.values[map['action']],
      isActive: map['isActive'] == 1,
    );
  }
}
