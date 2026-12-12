import '../data/models/reminder.dart';
import '../platform/nudge_settings.dart';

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
/// [activeHours] is the user's window for this reminder: outside it nothing is
/// due (null = no limit, task A). [screenOnSince] is when the current unbroken
/// phone use began (Dev 1's fact), for screen time (task B, D6).
ScheduleDecision decideSchedule({
  required Reminder reminder,
  required ReminderInstance? latest,
  required DateTime now,
  int? bedtimeMinutes,
  ActiveHours? activeHours,
  DateTime? screenOnSince,
}) {
  // Hard reminders are delivered natively (D9).
  if (reminder.priority != ReminderPriority.soft || !reminder.enabled) {
    return const NotDue();
  }
  // An open nudge (pending, shown, snoozed) is still being handled (FR-003).
  if (latest != null && _isOpen(latest.status)) return const NotDue();
  if (activeHours != null && !activeHours.contains(now)) return const NotDue();
  if (reminder.kind == ReminderKind.screenTime) {
    return _screenTime(reminder, latest, now, screenOnSince);
  }

  final due = _nextDue(reminder, latest, now, bedtimeMinutes);
  if (due == null || now.isBefore(due)) return const NotDue();
  if (!now.isBefore(_expiry(reminder, due))) return Missed(due);
  return Due(due);
}

/// D6: due once the current session has lasted the reminder's minutes, once
/// per session. The instance's time marks the session it belongs to, and a
/// session never goes stale while it lasts, so screen time is never missed.
ScheduleDecision _screenTime(
  Reminder reminder,
  ReminderInstance? latest,
  DateTime now,
  DateTime? screenOnSince,
) {
  if (screenOnSince == null) return const NotDue();
  final due = screenOnSince.add(Duration(minutes: reminder.intervalMinutes!));
  if (now.isBefore(due)) return const NotDue();
  if (latest != null && !latest.scheduledFor.isBefore(due)) {
    return const NotDue(); // already nudged in this session
  }
  return Due(due);
}

/// D7 + D22: an interval nudge goes stale when the next one would be due;
/// bedtime and other timed nudges 2 hours after their time.
DateTime _expiry(Reminder reminder, DateTime due) =>
    reminder.scheduleType == ReminderScheduleType.interval
    ? due.add(Duration(minutes: reminder.intervalMinutes!))
    : due.add(const Duration(hours: 2));

bool _isOpen(ReminderInstanceStatus status) =>
    status == ReminderInstanceStatus.pending ||
    status == ReminderInstanceStatus.shown ||
    status == ReminderInstanceStatus.snoozed;

/// When the next nudge of [reminder] is (or was) due; null if never again.
DateTime? _nextDue(
  Reminder reminder,
  ReminderInstance? latest,
  DateTime now,
  int? bedtimeMinutes,
) {
  switch (reminder.scheduleType) {
    case ReminderScheduleType.interval:
      // D20: one interval after the last one was handled, or after it was created.
      final handledAt = latest == null
          ? reminder.createdAt
          : latest.actedAt ?? latest.updatedAt;
      final due = handledAt.add(Duration(minutes: reminder.intervalMinutes!));
      return _afterPause(due, bedtimeMinutes);
    case ReminderScheduleType.oneOff:
      return latest == null ? reminder.scheduledAt : null;
    case ReminderScheduleType.dailyTime:
    case ReminderScheduleType.weeklyDays:
      // R3: only the most recent occurrence counts, if it is newer than the last one.
      final occurrence = _latestOccurrence(reminder, now);
      final after = latest?.scheduledFor ?? reminder.createdAt;
      return occurrence != null && occurrence.isAfter(after)
          ? occurrence
          : null;
  }
}

/// The most recent time at or before [now] the timed [reminder] was set for.
DateTime? _latestOccurrence(Reminder reminder, DateTime now) {
  final minutes = reminder.timeOfDayMinutes!;
  for (var back = 0; back <= 7; back++) {
    final day = DateTime(now.year, now.month, now.day - back);
    final time = DateTime(
      day.year,
      day.month,
      day.day,
      minutes ~/ 60,
      minutes % 60,
    );
    final onDay =
        reminder.scheduleType == ReminderScheduleType.dailyTime ||
        reminder.repeatDays.contains(time.weekday);
    if (onDay && !time.isAfter(now)) return time;
  }
  return null;
}

/// Morning end of the pause (D18).
const _morningMinutes = 6 * 60;

/// How long before bedtime water and stretch stop: the wind-down (D44).
const _windDownMinutes = 60;

/// D21 + D44: an interval nudge due from an hour before bedtime until 06:00
/// waits for 06:00. With no bedtime reminder there is no pause.
DateTime _afterPause(DateTime due, int? bedtimeMinutes) {
  if (bedtimeMinutes == null) return due;
  final start = (bedtimeMinutes - _windDownMinutes) % (24 * 60);
  // A morning bedtime (06:00 to noon, someone who sleeps by day) would pause
  // nearly the whole day; it pauses nothing instead.
  if (start >= _morningMinutes && start < 12 * 60) return due;
  final m = due.hour * 60 + due.minute;
  final beforeMorning = m < _morningMinutes;
  // Usually the pause crosses midnight (22:00 -> 06:00); one that starts
  // after midnight (bedtime 01:00 -> 00:00) pauses only until 06:00.
  final paused = start >= _morningMinutes
      ? m >= start || beforeMorning
      : m >= start && beforeMorning;
  if (!paused) return due;
  final morningDay = beforeMorning ? due.day : due.day + 1;
  return DateTime(due.year, due.month, morningDay, 6);
}
