import '../../domain/heads_up.dart';
import '../models/reminder.dart';
import '../repositories/event_repository.dart';
import '../repositories/med_repository.dart';
import '../repositories/reminder_repository.dart';
import 'schedule_math.dart';

/// The heads-ups open right now, from the stored events, birthdays, meds and
/// alarms (D48). Read fresh on every check, so an edit in the app applies at once.
class HeadsUpFeed implements HeadsUpSource {
  HeadsUpFeed({
    required this._reminders,
    required this._meds,
    required this._events,
  });

  final ReminderRepository _reminders;
  final MedRepository _meds;
  final EventRepository _events;

  @override
  Future<List<HeadsUp>> openAt(DateTime now) async {
    final all =
        [
            ...await _fromEvents(now),
            ...await _fromMeds(now),
            ...await _fromAlarms(now),
          ].where((h) => h.isOpenAt(now)).toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    return all;
  }

  Future<List<HeadsUp>> _fromEvents(DateTime now) async {
    final today = DateTime(now.year, now.month, now.day);
    final out = <HeadsUp>[];
    for (final e in await _events.getAll()) {
      if (!e.enabled) continue;
      final kind = e.isBirthday ? HeadsUpKind.birthday : HeadsUpKind.event;
      if (e.isAllDay) {
        // "Today": an occurrence on today's date, from 9:00 to 21:00.
        final occ = e.nextOccurrenceOnOrAfter(today);
        if (occ == null || !_sameDay(occ, today)) continue;
        out.add(
          HeadsUp(
            key: 'event:${e.id}:${_day(today)}',
            kind: kind,
            title: e.title,
            at: occ,
            from: today.add(const Duration(hours: allDayFromHour)),
            until: today.add(const Duration(hours: allDayUntilHour)),
            allDay: true,
          ),
        );
      } else if (e.remindBeforeMinutes > 0) {
        final occ = e.nextOccurrenceOnOrAfter(now);
        if (occ == null) continue;
        out.add(
          _timed(
            key: 'event:${e.id}',
            kind: kind,
            title: e.title,
            at: occ,
            lead: Duration(minutes: e.remindBeforeMinutes),
          ),
        );
      }
    }
    return out;
  }

  Future<List<HeadsUp>> _fromMeds(DateTime now) async => [
    for (final med in await _meds.getAll())
      if (med.enabled)
        for (final minutes in med.scheduleMinutesOfDay)
          if (nextDailyOrWeeklyOccurrence(
                timeOfDayMinutes: minutes,
                repeatDays: med.repeatDays,
                after: now,
              )
              case final at when !_takenFor(med.lastTakenAt, at))
            _timed(
              key: 'med:${med.id}:$minutes',
              kind: HeadsUpKind.med,
              title: '${med.name} ${med.dosage}'.trim(),
              at: at,
              lead: medLead,
            ),
  ];

  Future<List<HeadsUp>> _fromAlarms(DateTime now) async => [
    for (final alarm in await _reminders.getByKind(ReminderKind.alarm))
      if (alarm.enabled && alarm.priority == ReminderPriority.hard)
        if (_nextAlarm(alarm, now) case final at?)
          _timed(
            key: 'alarm:${alarm.id}',
            kind: HeadsUpKind.alarm,
            title: alarm.title,
            at: at,
            lead: alarmLead,
          ),
  ];

  /// The same next time [AlarmFeature.nextOccurrence] rings the alarm.
  DateTime? _nextAlarm(Reminder alarm, DateTime now) {
    if (alarm.scheduleType == ReminderScheduleType.oneOff) {
      final at = alarm.scheduledAt;
      return at != null && at.isAfter(now) ? at : null;
    }
    final minutes = alarm.timeOfDayMinutes;
    if (minutes == null) return null;
    return nextDailyOrWeeklyOccurrence(
      timeOfDayMinutes: minutes,
      repeatDays: alarm.repeatDays,
      after: now,
    );
  }

  HeadsUp _timed({
    required String key,
    required HeadsUpKind kind,
    required String title,
    required DateTime at,
    required Duration lead,
  }) => HeadsUp(
    key: '$key:${at.toIso8601String()}',
    kind: kind,
    title: title,
    at: at,
    from: at.subtract(lead),
    until: at,
  );

  /// Already marked taken for the dose at [at]: within 2 hours before it.
  static bool _takenFor(DateTime? takenAt, DateTime at) =>
      takenAt != null &&
      takenAt.isAfter(at.subtract(const Duration(hours: 2))) &&
      !takenAt.isAfter(at);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';
}
