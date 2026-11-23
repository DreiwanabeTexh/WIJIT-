/// Pure-Dart daily and weekly schedule math (Spec 008, Constitution II).
/// All timestamps are passed explicitly from an injected `Clock`.
library;

/// Returns the next occurrence matching [timeOfDayMinutes] (`0..1439`) and
/// [repeatDays] (ISO weekdays `1..7`; empty means every day).
///
/// When [inclusive] is `false` (default, required by Spec 012 `AlarmScheduler`
/// which refuses `at <= now`), the returned timestamp is strictly after [after].
DateTime nextDailyOrWeeklyOccurrence({
  required int timeOfDayMinutes,
  required Set<int> repeatDays,
  required DateTime after,
  bool inclusive = false,
}) {
  if (timeOfDayMinutes < 0 || timeOfDayMinutes > 1439) {
    throw ArgumentError.value(
      timeOfDayMinutes,
      'timeOfDayMinutes',
      'must be in 0..1439',
    );
  }
  final hour = timeOfDayMinutes ~/ 60;
  final minute = timeOfDayMinutes % 60;

  for (var dayOffset = 0; dayOffset <= 7; dayOffset++) {
    final candidate = DateTime(
      after.year,
      after.month,
      after.day + dayOffset,
      hour,
      minute,
    );
    final dayMatches =
        repeatDays.isEmpty || repeatDays.contains(candidate.weekday);
    if (!dayMatches) continue;
    final timeMatches = inclusive
        ? !candidate.isBefore(after)
        : candidate.isAfter(after);
    if (timeMatches) return candidate;
  }
  throw StateError('No valid weekday in repeatDays: $repeatDays');
}

/// Returns the most recent occurrence matching [timeOfDayMinutes] and
/// [repeatDays] that is on or before [atOrBefore] (searching up to 7 days back).
DateTime? mostRecentDailyOrWeeklyOccurrence({
  required int timeOfDayMinutes,
  required Set<int> repeatDays,
  required DateTime atOrBefore,
}) {
  if (timeOfDayMinutes < 0 || timeOfDayMinutes > 1439) {
    throw ArgumentError.value(
      timeOfDayMinutes,
      'timeOfDayMinutes',
      'must be in 0..1439',
    );
  }
  final hour = timeOfDayMinutes ~/ 60;
  final minute = timeOfDayMinutes % 60;

  for (var dayOffset = 0; dayOffset <= 7; dayOffset++) {
    final candidate = DateTime(
      atOrBefore.year,
      atOrBefore.month,
      atOrBefore.day - dayOffset,
      hour,
      minute,
    );
    final dayMatches =
        repeatDays.isEmpty || repeatDays.contains(candidate.weekday);
    if (!dayMatches) continue;
    if (!candidate.isAfter(atOrBefore)) return candidate;
  }
  return null;
}
