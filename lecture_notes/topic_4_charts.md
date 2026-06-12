# Topic 4: Data Visualization with fl_chart

## Visualizing IoT Data
Raw numbers are hard to read. Charts help users identify trends (e.g., Is the greenhouse getting hotter over the last hour?).

## Using fl_chart
`fl_chart` is a powerful library for Flutter. To create a line chart, we need a list of `FlSpot` objects, which represent (x, y) coordinates.

```dart
LineChart(
  LineChartData(
    lineBarsData: [
      LineChartBarData(
        spots: history.map((e) => FlSpot(index, e.temperature)).toList(),
        isCurved: true,
        color: Colors.red,
      ),
    ],
  ),
)
```

## Challenges
-   **Performance:** Re-rendering charts every second can be heavy. Use `const` where possible and only rebuild when data actually changes.
-   **Scaling:** Coordinates must be calculated based on the data range (min/max).
**Fehim KÖYLÜ**
**Erciyes University**
Computer Engineering Department
2025-2026 Spring Mobile Application Development Course
fehimkoylu@erciyes.edu.tr
11.06.2026