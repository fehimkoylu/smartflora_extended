import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/automation_rule.dart';
import '../providers/rule_provider.dart';

class AutomationScreen extends StatefulWidget {
  final String zoneId;

  const AutomationScreen({super.key, required this.zoneId});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  @override
  void initState() {
    super.initState();
    // Register a listener for rule execution notifications after the widget
    // tree has been built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RuleProvider>();
      provider.lastExecutionMessage.addListener(_showExecutionNotification);
    });
  }

  @override
  void dispose() {
    // Remove the listener when this widget is disposed.
    final provider = context.read<RuleProvider>();
    provider.lastExecutionMessage.removeListener(_showExecutionNotification);
    super.dispose();
  }

  /// Shows a snackbar when a rule execution notification is emitted.
  void _showExecutionNotification() {
    final provider = context.read<RuleProvider>();
    final message = provider.lastExecutionMessage.value;
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  /// Builds the automation screen UI and subscribes to the current rule list.
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Automation Rules')),
      body: Consumer<RuleProvider>(
        builder: (context, provider, child) {
          final rules = provider.getRules(widget.zoneId);

          if (rules.isEmpty) {
            return _buildEmptyState(context, provider);
          }

          return ListView.builder(
            itemCount: rules.length,
            itemBuilder: (context, index) {
              final rule = rules[index];
              return ListTile(
                leading: Icon(_getTargetIcon(rule.target)),
                title: Text(
                  '${rule.target.name} ${rule.condition.name} ${rule.threshold}',
                ),
                subtitle: Text('Action: ${rule.action.name}'),
                trailing: Switch(
                  value: rule.isActive,
                  onChanged: (_) => provider.toggleRuleStatus(rule),
                ),
                onLongPress: () => provider.deleteRule(rule),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _showAddRuleDialog(context, context.read<RuleProvider>()),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Builds the empty state UI when no automation rules exist for the zone.
  Widget _buildEmptyState(BuildContext context, RuleProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.rule, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No rules defined yet.'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showAddRuleDialog(context, provider),
            child: const Text('Add First Rule'),
          ),
        ],
      ),
    );
  }

  /// Returns an icon that matches the selected sensor target.
  IconData _getTargetIcon(RuleTarget target) {
    switch (target) {
      case RuleTarget.temperature:
        return Icons.thermostat;
      case RuleTarget.humidity:
        return Icons.water_drop;
      case RuleTarget.light:
        return Icons.light_mode;
    }
  }

  /// Opens a dialog that allows the user to define a new automation rule.
  void _showAddRuleDialog(BuildContext context, RuleProvider provider) {
    RuleTarget selectedTarget = RuleTarget.humidity;
    RuleCondition selectedCondition = RuleCondition.lessThan;
    RuleAction selectedAction = RuleAction.startPump;
    double threshold = 30.0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('New Automation Rule'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<RuleTarget>(
                    value: selectedTarget,
                    items: RuleTarget.values
                        .map(
                          (t) =>
                              DropdownMenuItem(value: t, child: Text(t.name)),
                        )
                        .toList(),
                    onChanged: (v) => setDialogState(() => selectedTarget = v!),
                    decoration: const InputDecoration(
                      labelText: 'Target Sensor',
                    ),
                  ),
                  DropdownButtonFormField<RuleCondition>(
                    value: selectedCondition,
                    items: RuleCondition.values
                        .map(
                          (c) =>
                              DropdownMenuItem(value: c, child: Text(c.name)),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setDialogState(() => selectedCondition = v!),
                    decoration: const InputDecoration(labelText: 'Condition'),
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Threshold Value',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => threshold = double.tryParse(v) ?? 30.0,
                  ),
                  DropdownButtonFormField<RuleAction>(
                    value: selectedAction,
                    items: RuleAction.values
                        .map(
                          (a) =>
                              DropdownMenuItem(value: a, child: Text(a.name)),
                        )
                        .toList(),
                    onChanged: (v) => setDialogState(() => selectedAction = v!),
                    decoration: const InputDecoration(labelText: 'Action'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await provider.addRule(
                    AutomationRule(
                      zoneId: widget.zoneId,
                      target: selectedTarget,
                      condition: selectedCondition,
                      threshold: threshold,
                      action: selectedAction,
                    ),
                  );

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('✓ Kural başarıyla kaydedildi!'),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save Rule'),
              ),
            ],
          );
        },
      ),
    );
  }
}
