import '../../data/models/medication.dart';
import '../../data/models/reminder.dart';
import '../../data/models/schedule_event.dart';
import '../../platform/nudge_settings.dart';
import 'reminder_types.dart';
import 'ui_prefs.dart';

/// One row of the Sanctuary "Today" list.
class TodayItem {
  const TodayItem({
    required this.key,
    required this.minutes,
    required this.type,
    required this.title,
    this.medId,
    this.doseIndex,
  });

  /// Stable id for the done mark, e.g. `med:3:0`, `rem:5`, `evt:2`.
  final String key;
  final int minutes;
  final WjType type;
  final String title;
  final int? medId, doseIndex;
}

/// Builds today's plan from the stored reminders, medications and events.
/// Soft nudges show their next slot inside their active hours.
List<TodayItem> buildToday({
  required DateTime now,
  required List<Reminder> reminders,
  required List<Medication> meds,
  required List<ScheduleEvent> events,
  required UiPrefs prefs,
}) {
  final items = <TodayItem>[];
  final nowMin = now.hour * 60 + now.minute;
  final weekday = now.weekday;

  for (final r in reminders.where((r) => r.enabled)) {
    final type = typeForKind(r.kind);
    if (type == null) continue;
    if (type.info.soft) {
      final extra = prefs.extraFor(r.id);
      int? slot;
      if (r.scheduleType == ReminderScheduleType.interval &&
          r.intervalMinutes != null) {
        final start = extra.start ?? defaultActiveHours.startMinute;
        final end = extra.end ?? defaultActiveHours.endMinute;
        for (var t = start; t <= end; t += r.intervalMinutes!) {
          if (t >= nowMin) {
            slot = t;
            break;
          }
        }
      } else if (r.timeOfDayMinutes != null) {
        slot = r.timeOfDayMinutes;
      }
      if (slot != null) {
        items.add(
          TodayItem(
            key: 'rem:${r.id}:$slot',
            minutes: slot,
            type: type,
            title: r.title,
          ),
        );
      }
    } else if (type == WjType.alarm && r.timeOfDayMinutes != null) {
      final today = switch (r.scheduleType) {
        ReminderScheduleType.weeklyDays => r.repeatDays.contains(weekday),
        ReminderScheduleType.dailyTime => true,
        _ => false,
      };
      if (today) {
        items.add(
          TodayItem(
            key: 'rem:${r.id}',
            minutes: r.timeOfDayMinutes!,
            type: type,
            title: r.title,
          ),
        );
      }
    }
  }

  for (final m in meds.where((m) => m.enabled)) {
    if (m.repeatDays.isNotEmpty && !m.repeatDays.contains(weekday)) continue;
    for (var i = 0; i < m.scheduleMinutesOfDay.length; i++) {
      final dosage = m.dosage.trim().isEmpty ? '' : ' (${m.dosage.trim()})';
      items.add(
        TodayItem(
          key: 'med:${m.id}:$i',
          minutes: m.scheduleMinutesOfDay[i],
          type: WjType.meds,
          title: 'Take ${m.name}$dosage',
          medId: m.id,
          doseIndex: i,
        ),
      );
    }
  }

  for (final e in events.where((e) => e.enabled)) {
    final d = e.eventDate;
    final sameDay = e.recurYearly
        ? (d.month == now.month && d.day == now.day)
        : (d.year == now.year && d.month == now.month && d.day == now.day);
    if (!sameDay) continue;
    items.add(
      TodayItem(
        key: 'evt:${e.id}',
        minutes: e.isAllDay ? 9 * 60 : d.hour * 60 + d.minute,
        type: e.isBirthday ? WjType.birthday : WjType.event,
        title: e.title,
      ),
    );
  }

  items.sort((a, b) => a.minutes.compareTo(b.minutes));
  return items;
}

/// The row marked "Up next": the first one that is not done and not over.
/// A 6:00 alarm is not up next at 19:00 just because nobody ticked it.
/// Returns -1 when nothing is left today.
int upNextIndex(
  List<TodayItem> items,
  DateTime now,
  bool Function(TodayItem) isDone,
) {
  final nowMin = now.hour * 60 + now.minute;
  return items.indexWhere((t) => t.minutes >= nowMin && !isDone(t));
}

enum TimeOfDayPart { morning, afternoon, evening, night }

TimeOfDayPart partOfDay(DateTime t) => switch (t.hour) {
  >= 5 && < 12 => TimeOfDayPart.morning,
  >= 12 && < 17 => TimeOfDayPart.afternoon,
  >= 17 && < 22 => TimeOfDayPart.evening,
  _ => TimeOfDayPart.night,
};
