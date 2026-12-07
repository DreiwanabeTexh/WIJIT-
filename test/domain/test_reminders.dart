import 'package:wijit/data/models/reminder.dart';

/// Shared sample reminders for domain tests.

/// Tuesday 8 Dec 2026 at [h]:[m] (day 0), or [day] days later (negative = earlier).
DateTime at(int h, [int m = 0, int day = 0]) =>
    DateTime(2026, 12, 8 + day, h, m);

final created = at(9);

Reminder reminder({
  ReminderKind kind = ReminderKind.water,
  ReminderPriority priority = ReminderPriority.soft,
  ReminderScheduleType type = ReminderScheduleType.interval,
  int? interval = 60,
  int? time,
  Set<int> days = const {},
  DateTime? oneOffAt,
  bool enabled = true,
}) => Reminder(
  id: 1,
  title: kind.name,
  kind: kind,
  priority: priority,
  scheduleType: type,
  intervalMinutes: type == ReminderScheduleType.interval ? interval : null,
  timeOfDayMinutes: time,
  repeatDays: days,
  scheduledAt: oneOffAt,
  enabled: enabled,
  createdAt: created,
  updatedAt: created,
);
