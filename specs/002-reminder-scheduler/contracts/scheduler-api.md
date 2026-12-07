# Contract: reminder scheduler API

```dart
// lib/domain/reminder_scheduler.dart
sealed class ScheduleDecision {}
class NotDue extends ScheduleDecision {}
class Due extends ScheduleDecision { final DateTime scheduledFor; }
class Missed extends ScheduleDecision { final DateTime scheduledFor; }

ScheduleDecision decideSchedule({
  required Reminder reminder,
  required ReminderInstance? latest, // ReminderRepository.getLatestInstance(reminder.id)
  required DateTime now,              // clock.now()
  int? bedtimeMinutes,                // timeOfDayMinutes of the enabled bedtime reminder
});
```

**Caller loop (spec 006 brain):** for each enabled reminder, call `decideSchedule`. On `Due`, create a
pending instance and pass the nudge to the suppression policy and the state machine (spec 003). On
`Missed`, create an instance with status `dismissed`.
