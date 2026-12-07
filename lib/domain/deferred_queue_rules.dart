import '../data/models/reminder.dart';

/// The queue rules (spec 006). Pure functions; the brain applies them.

/// When a nudge held at [heldAt] stops being worth showing (D7, D23).
///
/// Returns null when it should not be queued at all: screen time only matters
/// while you are on the phone, and a nudge that is already stale is dropped.
DateTime? heldExpiry({
  required Reminder reminder,
  required DateTime scheduledFor,
  required DateTime heldAt,
}) {
  if (reminder.kind == ReminderKind.screenTime) return null;
  final expiry = reminder.scheduleType == ReminderScheduleType.interval
      // A fresh one is due one interval after this was held (D20), and replaces it.
      ? heldAt.add(Duration(minutes: reminder.intervalMinutes!))
      : scheduledFor.add(const Duration(hours: 2));
  return expiry.isAfter(heldAt) ? expiry : null;
}
