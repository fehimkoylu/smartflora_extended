import 'package:flutter/material.dart';

class SensorGauge extends StatelessWidget {
  final double value;
  final String label;
  final String unit;
  final Color color;
  final double max;

  const SensorGauge({
    super.key,
    required this.value,
    required this.label,
    required this.unit,
    required this.color,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    double progress = (value / max).clamp(0.0, 1.0);

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 70,
              width: 70,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: color.withOpacity(0.1),
                color: color,
              ),
            ),
            Text(
              '${value.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('$label ($unit)', style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
