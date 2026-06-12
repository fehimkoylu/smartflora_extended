# Topic 1: Professional Flutter Architecture & Provider

## Overview
In professional software development, separating the User Interface (UI) from the Business Logic (Logic) is crucial for maintainability, testability, and scalability. This project uses the **Provider** package, which is a wrapper around `InheritedWidget` to make state management easier and more robust.

## Multi-Layered Architecture
1.  **Models:** Define the data structures (e.g., `SensorData`, `Zone`, `AutomationRule`).
2.  **Services:** Handle external interactions like database (`sqflite`) or data simulation (`Streams`).
3.  **Providers:** Act as a bridge between Services and UI. They hold the application state and notify the UI when changes occur using `notifyListeners()`.
4.  **Screens/Widgets:** Declarative UI that builds based on the current state provided by the Providers.

## Using Provider
To access state in the UI, we use:
-   `context.watch<T>()`: To rebuild the widget when the state changes.
-   `context.read<T>()`: To call methods on the provider without rebuilding (e.g., in button callbacks).
-   `Consumer<T>`: A widget that builds part of the UI only when the specific provider changes.

```dart
// Example: Accessing sensor data in a widget
final sensorProvider = context.watch<SensorProvider>();
final data = sensorProvider.getLatestData(zoneId);
```
**Fehim KÖYLÜ**
**Erciyes University**
Computer Engineering Department
2025-2026 Spring Mobile Application Development Course
fehimkoylu@erciyes.edu.tr
11.06.2026