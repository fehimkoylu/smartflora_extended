# Topic 2: Real-time Data with Dart Streams

## What are Streams?
A `Stream` in Dart is a sequence of asynchronous events. It's like a pipe where data enters one end and listeners receive it at the other. In IoT scenarios, sensor data (Temperature, Humidity) is naturally represented as a Stream because it arrives periodically.

## Mocking IoT Data
Since we don't have physical hardware, we use `async*` (async generator) and `yield` to define a stream of fake data that mimics real sensors.

```dart
Stream<SensorData> getSensorStream(String zoneId) async* {
  while (true) {
    await Future.delayed(Duration(seconds: 2));
    yield SensorData(...); // Generate new random reading
  }
}
```

## Listening to Streams in Provider
The `SensorProvider` subscribes to these streams and updates its internal state. It's important to cancel subscriptions in the `dispose()` method to avoid memory leaks.

```dart
_subscriptions[zoneId] = _sensorService.getSensorStream(zoneId).listen((data) {
  _latestData[zoneId] = data;
  notifyListeners(); // Tell the UI to rebuild
});
```
**Fehim KÖYLÜ**
**Erciyes University**
Computer Engineering Department
2025-2026 Spring Mobile Application Development Course
fehimkoylu@erciyes.edu.tr
11.06.2026