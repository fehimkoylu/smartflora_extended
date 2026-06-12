# Smart Flora Dashboard

An IoT-based smart greenhouse monitoring and automation application built with Flutter, developed as a course project for the **Mobile Application Development** course at **Erciyes University, Department of Computer Engineering** (2025-2026 Spring).

---

## Overview

Smart Flora Dashboard simulates a real-time greenhouse environment with three plant cultivation zones. It displays live sensor readings (temperature, humidity, light intensity), visualizes historical data on line charts, provides manual actuator controls (irrigation pump, ventilation fan), and supports user-defined automation rules that trigger actions based on sensor thresholds — all running on-device with local SQLite persistence.

### Zones

| Zone | Name | Description |
|------|------|-------------|
| Zone 1 | Gilaburu Plantation | Viburnum opulus — native to the Kayseri region |
| Zone 2 | Rose Propagation | Local rose species cultivated for rose water and oil |
| Zone 3 | Endemic Species | Rare flora native to the foothills of Mount Erciyes |

---

## Features

### Real-Time Sensor Monitoring
- Live temperature (°C), humidity (%), and light intensity (Lx) readings per zone
- Data streamed via Dart `async*` generators simulating IoT hardware (2-second intervals with realistic fluctuations)
- Circular gauge widgets displaying current values with progress indicators

### Historical Data Visualization
- Line charts (fl_chart) showing temperature trends over time with curved lines and area fill
- Up to 50 historical readings retained per zone in memory, full logs persisted in SQLite

### Actuator Control
- Manual toggle for irrigation pump per zone
- Manual toggle for ventilation fan per zone
- Visual status indicators (Running / Idle)

### Automation Rule Engine
- Define custom rules: **IF** [target sensor] [condition] [threshold] **THEN** [action]
- Supported targets: Temperature, Humidity, Light
- Supported conditions: Less Than, Greater Than
- Supported actions: Start/Stop Pump, Start/Stop Fan
- Rules evaluated automatically on every new sensor reading
- Toggle rules active/inactive, delete via long press
- Real-time SnackBar notifications when a rule fires (e.g., "HUMIDITY lessThan 25.3 — Pompa baslatildi")

### Data Persistence
- SQLite database with three tables: `sensor_logs`, `automation_rules`, `action_logs`
- Sensor readings and rule configurations persist across app restarts
- Web platform fallback with in-memory mock storage (`kIsWeb`)

---

## Architecture

The project follows a **4-layer Provider architecture**, separating UI from business logic for maintainability, testability, and scalability.

```
┌─────────────────────────────────────────────┐
│              Presentation Layer              │
│   Screens (Dashboard, ZoneDetail, Automation)│
│   Widgets (SensorGauge, ZoneCard)            │
├─────────────────────────────────────────────┤
│              Business Logic Layer            │
│   Providers (SensorProvider, RuleProvider)  │
├─────────────────────────────────────────────┤
│              Infrastructure Layer            │
│   Services (MockSensorService, Database)    │
├─────────────────────────────────────────────┤
│               Data Layer                     │
│   Models (SensorData, Zone, AutomationRule)  │
└─────────────────────────────────────────────┘
```

### Provider Setup

- `ChangeNotifierProvider<SensorProvider>` — holds sensor state, actuator state, and stream subscriptions
- `ChangeNotifierProxyProvider<SensorProvider, RuleProvider>` — depends on SensorProvider for rule evaluation against live data
- `Consumer<SensorProvider>` — partial rebuilds in DashboardScreen
- `context.watch<T>()` — rebuild on change; `context.read<T>()` — call methods without rebuild

### Data Flows

```
Sensor Stream Flow:
  MockSensorService.getSensorStream() → SensorProvider.listen()
    → _latestData / _historicalData updated → notifyListeners()
    → UI rebuilds (Consumer) → DB insertLog()

Automation Flow:
  SensorProvider.notifyListeners() → RuleProvider._evaluateRules()
    → condition met? → _executeAction() → SensorProvider.togglePump/Fan()
    → notifyListeners() → UI shows actuator change + SnackBar

Persistence Flow:
  All sensor logs, rules, action logs → DatabaseService (SQLite / mock)
```

---

## Project Structure

```
lib/
├── main.dart                          # App entry, MultiProvider setup, theming
├── models/
│   ├── sensor_data.dart               # SensorData + Zone models, serialization
│   └── automation_rule.dart           # AutomationRule model, enum definitions
├── providers/
│   ├── sensor_provider.dart           # Sensor state, stream subscriptions, actuator control
│   └── rule_provider.dart             # Rule evaluation engine, CRUD operations
├── screens/
│   ├── dashboard_screen.dart          # Main screen, responsive GridView of zones
│   ├── zone_detail_screen.dart        # Zone detail: gauges, actuators, chart
│   └── automation_screen.dart         # Rule management: add/toggle/delete rules
├── services/
│   ├── database_service.dart          # SQLite singleton, CRUD for 3 tables
│   └── mock_sensor_service.dart       # async* generator simulating IoT sensors
└── widgets/
    ├── sensor_gauge.dart              # Circular progress gauge widget
    └── zone_card.dart                 # Zone summary card with status chip

lecture_notes/
├── topic_1_architecture.md            # Professional Flutter Architecture & Provider
├── topic_2_streams.md                 # Real-time Data with Dart Streams
├── topic_3_sqlite.md                  # Local Persistence with SQLite
├── topic_4_charts.md                  # Data Visualization with fl_chart
└── topic_5_automation.md              # Business Logic & Edge Automation
```

---

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `provider` | ^6.1.5+1 | State management — ChangeNotifier, Consumer, ProxyProvider |
| `sqflite` | ^2.4.2+1 | SQLite local database for sensor logs, rules, action logs |
| `path` | ^1.9.1 | File path utilities for SQLite database path |
| `fl_chart` | ^1.2.0 | Line chart visualization for historical temperature data |
| `intl` | ^0.20.2 | Internationalization and date formatting |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |

**Dev dependencies:** `flutter_test`, `flutter_lints` ^6.0.0

**Target SDK:** Dart ^3.11.0

---

## Lecture Notes

This project was developed alongside five lecture topics that map directly to the core technical concepts implemented in the codebase.

### Topic 1 — Professional Flutter Architecture & Provider

Separating UI from business logic is critical for maintainability, testability, and scalability. The project uses a **4-layer architecture**:

1. **Models** — Pure data classes with serialization (`SensorData`, `Zone`, `AutomationRule`)
2. **Services** — Infrastructure layer for data access (`MockSensorService` for streams, `DatabaseService` for persistence)
3. **Providers** — Bridge between services and UI; hold application state, call `notifyListeners()` on changes
4. **Screens/Widgets** — Declarative UI that consumes providers

Provider usage patterns:
- `context.watch<T>()` — Subscribe and rebuild on change (e.g., `context.watch<SensorProvider>()` in DashboardScreen)
- `context.read<T>()` — Call methods without triggering rebuild (e.g., button callbacks)
- `Consumer<T>` — Partial rebuilds to avoid unnecessary widget tree updates
- `ChangeNotifierProxyProvider` — RuleProvider depends on SensorProvider for live sensor data access

### Topic 2 — Real-time Data with Dart Streams

Streams represent sequences of asynchronous events, ideal for IoT sensor data that arrives continuously.

**Mocking IoT hardware** with `async*` generators:

```dart
Stream<SensorData> getSensorStream(String zoneId) async* {
  while (true) {
    await Future.delayed(Duration(seconds: 2));
    yield SensorData(
      temperature: _currentStates[zoneId]!.temperature + (Random().nextDouble() - 0.5),
      humidity: ...,
      lightIntensity: ...,
      timestamp: DateTime.now(),
    );
  }
}
```

**Provider integration**: Subscribe in the provider constructor, update state on each event, call `notifyListeners()`, and critically — cancel all subscriptions in `dispose()` to prevent memory leaks.

### Topic 3 — Local Persistence with SQLite

Edge computing applications need local storage when network connectivity is unreliable. SQLite provides reliable on-device persistence.

**Database lifecycle**: Open (`openDatabase` + `path`), Migrate (`onInit` for table initialization), CRUD operations.

Three tables defined on initialization:

| Table | Purpose |
|-------|---------|
| `sensor_logs` | Historical sensor readings for graphing |
| `automation_rules` | User-defined automation rules persisting across restarts |
| `action_logs` | Audit trail of rule-triggered actuator actions |

Best practice: Limit log size (e.g., 1000 entries) to prevent excessive storage usage. The project caps in-memory history at 50 entries while keeping the full log in SQLite.

### Topic 4 — Data Visualization with fl_chart

Raw numbers are difficult to interpret at a glance; charts reveal trends — for example, a greenhouse gradually getting hotter over time.

**Implementation with fl_chart**: Add `FlSpot(x, y)` objects for data points, render with `LineChart`, `LineChartData`, and `LineChartBarData`:

```dart
LineChart(LineChartData(
  lineBarsData: [
    LineChartBarData(
      spots: historicalData.asMap().entries.map((e) =>
        FlSpot(e.key.toDouble(), e.value.temperature)).toList(),
      isCurved: true,
      color: Colors.red,
      belowBarData: BarAreaData(show: true),
    )
  ],
))
```

**Challenges addressed**:
- *Performance*: Re-rendering every second is heavy — mitigated by limiting history to 50 entries and using const where possible
- *Scaling*: Chart coordinates calculated dynamically from data min/max range

### Topic 5 — Business Logic & Edge Automation

Edge automation means acting without human intervention — essential for smart greenhouses where conditions can change rapidly.

**Rule evaluation logic**: RuleProvider listens to SensorProvider and evaluates all active rules on every new sensor reading:

```
if (sensorValue < threshold && rule.condition == lessThan) {
  execute(rule.action);
}
```

**Separation of Concerns**: The UI doesn't know *why* a pump turned on — it only knows the state changed. This enables:
- Changing automation logic without touching UI code
- Testing business logic independently from presentation
- Adding complex multi-sensor rules in the future

**Actuator Feedback Loop**: Rule triggers action → Provider updates `isPumpOn` state → UI is notified immediately → User sees actuator status change + SnackBar notification.

---

## Getting Started

### Prerequisites

- Flutter SDK (Dart ^3.11.0 or later)
- Android Studio / VS Code with Flutter extensions
- An emulator or physical device

### Installation

```bash
# Clone the repository
git clone https://github.com/<username>/smartflora_extended.git
cd smartflora_extended

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## Author

**Fehim KÖYLÜ**  
Erciyes University — Computer Engineering Department  
fehimkoylu@erciyes.edu.tr  
2025-2026 Spring — Mobile Application Development Course