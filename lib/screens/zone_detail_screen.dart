import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/sensor_data.dart';
import '../providers/sensor_provider.dart';
import '../widgets/sensor_gauge.dart';
import 'automation_screen.dart';

class ZoneDetailScreen extends StatelessWidget {
  final Zone zone;

  const ZoneDetailScreen({super.key, required this.zone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(zone.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AutomationScreen(zoneId: zone.id),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<SensorProvider>(
        builder: (context, provider, child) {
          final data = provider.getLatestData(zone.id);
          final history = provider.getHistory(zone.id);

          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRealtimeSection(context, data),
                const SizedBox(height: 24),
                _buildControlSection(context, provider),
                const SizedBox(height: 24),
                _buildChartSection(context, history),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRealtimeSection(BuildContext context, SensorData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Real-time Sensors', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SensorGauge(
              value: data.temperature,
              label: 'Temp',
              unit: '°C',
              color: Colors.red,
              max: 50,
            ),
            SensorGauge(
              value: data.humidity,
              label: 'Humidity',
              unit: '%',
              color: Colors.blue,
              max: 100,
            ),
            SensorGauge(
              value: data.lightIntensity,
              label: 'Light',
              unit: 'Lx',
              color: Colors.amber,
              max: 2000,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlSection(BuildContext context, SensorProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Actuators Control', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.water_drop_outlined, color: Colors.blue),
              title: const Text('Irrigation Pump'),
              subtitle: Text(zone.isPumpOn ? 'Status: Running' : 'Status: Idle'),
              value: zone.isPumpOn,
              onChanged: (_) => provider.togglePump(zone.id),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.air, color: Colors.cyan),
              title: const Text('Ventilation Fan'),
              subtitle: Text(zone.isFanOn ? 'Status: Running' : 'Status: Idle'),
              value: zone.isFanOn,
              onChanged: (_) => provider.toggleFan(zone.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(BuildContext context, List<SensorData> history) {
    if (history.length < 2) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Historical Logs (Temperature)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  spots: history.reversed.toList().asMap().entries.map((e) {
                    return FlSpot(e.key.toDouble(), e.value.temperature);
                  }).toList(),
                  isCurved: true,
                  color: Colors.red,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: true, color: Colors.red.withOpacity(0.1)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
