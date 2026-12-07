import '../data/models/reminder.dart';

/// The scheduler's answer for one reminder at one moment (spec 002).
sealed class ScheduleDecision {
  const ScheduleDecision();
}

/// Nothing to do now.
class NotDue extends ScheduleDecision {
  const NotDue();
}

/// A nudge is due now; it was scheduled for [scheduledFor].
class Due extends ScheduleDecision {
  const Due(this.scheduledFor);
  final DateTime scheduledFor;
}

/// It was due at [scheduledFor] but is too old to show (D22).
class Missed extends ScheduleDecision {
  const Missed(this.scheduledFor);
  final DateTime scheduledFor;
}

/// Decides whether the soft [reminder] is due at [now] (spec 002, checkpoint 5).
///
/// [latest] is the reminder's most recent instance, if any. [bedtimeMinutes] is
/// the time of day of the enabled bedtime reminder (starts the pause, D21).
ScheduleDecision decideSchedule({
  required Reminder reminder,
  required ReminderInstance? latest,
  required DateTime now,
  int? bedtimeMinutes,
}) {
  // Hard reminders are delivered natively (D9); screen time waits for Dev 1's fact (D6).
  if (reminder.priority != ReminderPriority.soft ||
      !reminder.enabled ||
      reminder.kind == ReminderKind.screenTime) {
    return const NotDue();
  }
  return const NotDue();
}
