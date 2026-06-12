# Topic 3: Local Persistence with SQLite

## Why Local Databases?
In Edge Computing, devices often need to store data locally if the internet connection is unstable. `sqflite` provides a robust way to store structured data on the device.

## Database Lifecycle
1.  **Open:** Using `openDatabase` and specifying a path.
2.  **Migrate:** The `onInit` callback handles table initialization when the app first runs.
3.  **CRUD Operations:** Create, Read, Update, Delete.

## Implementation Details
We store two types of data:
-   **Sensor Logs:** Growing list of historical data for graphing.
-   **Automation Rules:** User-defined configurations that must persist between app restarts.

```dart
Future<void> _onInit(Database db, int version) async {
  await db.execute('CREATE TABLE sensor_logs(...)');
  await db.execute('CREATE TABLE automation_rules(...)');
}
```

*Note: In professional apps, we usually limit the size of logs (e.g., keep last 1000 entries) to prevent the database from taking too much storage.*
**Fehim KÖYLÜ**
**Erciyes University**
Computer Engineering Department
2025-2026 Spring Mobile Application Development Course
fehimkoylu@erciyes.edu.tr
11.06.2026