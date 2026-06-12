# Topic 5: Business Logic & Edge Automation

## Edge Intelligence
One of the goals of a Smart Greenhouse is to act without human intervention. This is called "Edge Automation".

## Rule Evaluation
In our project, the `RuleProvider` listens to the `SensorProvider`. Every time a new sensor reading arrives, the rules are evaluated.

```dart
// Logic pseudocode
if (sensorValue < threshold && rule.condition == lessThan) {
  execute(rule.action);
}
```

## Separation of Concerns
The UI doesn't know *why* the pump turned on. It only knows that the state changed and it should show the "Pump ON" icon. This separation allows us to:
1.  Change the automation logic without touching the UI code.
2.  Test the automation logic independently.
3.  Add complex multi-sensor rules easily.

## Actuator Feedback Loop
When a rule triggers an action (like `startPump`), the provider updates the `isPumpOn` state, which immediately notifies the UI.
**Fehim KÖYLÜ**
**Erciyes University**
Computer Engineering Department
2025-2026 Spring Mobile Application Development Course
fehimkoylu@erciyes.edu.tr
11.06.2026