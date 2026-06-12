import 'package:flutter/material.dart';
import '../models/sensor_data.dart';

class ZoneCard extends StatelessWidget {
  final Zone zone;
  final SensorData? data;
  final VoidCallback onTap;

  const ZoneCard({
    super.key,
    required this.zone,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      zone.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildStatusChip(),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                zone.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              _buildSensorSummary(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    bool isAlert = (zone.isPumpOn || zone.isFanOn);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAlert ? Colors.orange.withOpacity(0.2) : Colors.green.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAlert ? 'Active' : 'Stable',
        style: TextStyle(
          color: isAlert ? Colors.orange : Colors.green,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildSensorSummary(BuildContext context) {
    if (data == null) return const LinearProgressIndicator();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sensorItem(context, Icons.thermostat, '${data!.temperature.toStringAsFixed(1)}°C', Colors.red),
        _sensorItem(context, Icons.water_drop, '${data!.humidity.toStringAsFixed(1)}%', Colors.blue),
        _sensorItem(context, Icons.light_mode, '${data!.lightIntensity.toStringAsFixed(0)} Lx', Colors.amber),
      ],
    );
  }

  Widget _sensorItem(BuildContext context, IconData icon, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
