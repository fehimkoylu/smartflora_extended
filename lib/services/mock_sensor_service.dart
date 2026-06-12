import 'dart:async';
import 'dart:math';
import '../models/sensor_data.dart';

class MockSensorService {
  final _random = Random();

  // Internal state to simulate gradual changes
  final Map<String, SensorData> _currentStates = {};

  Stream<SensorData> getSensorStream(String zoneId) async* {
    // Initialize state if not exists
    if (!_currentStates.containsKey(zoneId)) {
      _currentStates[zoneId] = SensorData(
        temperature: 22.0 + _random.nextDouble() * 5,
        humidity: 40.0 + _random.nextDouble() * 20,
        lightIntensity: 500.0 + _random.nextDouble() * 200,
        timestamp: DateTime.now(),
      );
    }

    while (true) {
      await Future.delayed(const Duration(seconds: 2));

      final current = _currentStates[zoneId]!;

      // Simulate small fluctuations
      final nextTemp = current.temperature + (_random.nextDouble() - 0.5);
      final nextHumidity = (current.humidity + (_random.nextDouble() - 0.5))
          .clamp(0.0, 100.0);
      final nextLight =
          (current.lightIntensity + (_random.nextDouble() - 0.5) * 10).clamp(
            0.0,
            2000.0,
          );

      final nextData = SensorData(
        temperature: nextTemp,
        humidity: nextHumidity,
        lightIntensity: nextLight,
        timestamp: DateTime.now(),
      );

      _currentStates[zoneId] = nextData;
      yield nextData;
    }
  }

  List<Zone> getInitialZones() {
    return [
      Zone(
        id: 'zone_1',
        name: 'Gilaburu Plantation',
        type: ZoneType.gilaburu,
        description: 'Viburnum opulus cultivation area in Kayseri region.',
      ),
      Zone(
        id: 'zone_2',
        name: 'Rose Propagation',
        type: ZoneType.rose,
        description: 'Special local rose species for oil and water extraction.',
      ),
      Zone(
        id: 'zone_3',
        name: 'Endemic Species',
        type: ZoneType.endemic,
        description: 'Rare endemic flora from the Erciyes mountain foothills.',
      ),
    ];
  }
}
