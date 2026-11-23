import '../../domain/clock.dart';
import '../../platform/alarm_event.dart';
import '../../platform/alarm_request.dart';
import '../../platform/alarm_scheduler.dart';
import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';
import 'schedule_math.dart';

/// Pure-Dart feature logic for Hard Alarms (Spec 008), with optional sync to
/// Dev 1's Spec 012 [AlarmScheduler].
class AlarmFeature {
  AlarmFeature(this._repo, this._clock, {AlarmScheduler? alarmScheduler})
    : _scheduler = alarmScheduler;

  /// Disjoint native ID range for alarms (medications start at 200000).
  static const int alarmIdBase = 100000;
  static const int alarmIdExclusiveMax = 200000;

  static int nativeAlarmIdFor(int reminderId) => alarmIdBase + reminderId;

  static int? reminderIdFromNative(int nativeId) {
    if (nativeId < alarmIdBase || nativeId >= alarmIdExclusiveMax) return null;
    return nativeId - alarmIdBase;
  }

  final ReminderRepository _repo;
  final Clock _clock;
  final AlarmScheduler? _scheduler;

  Future<List<Reminder>> listAll() async {
    final alarms = await _repo.getByKind(ReminderKind.alarm);
    final sorted = List<Reminder>.of(alarms)
      ..sort((a, b) {
        final cmp = (a.timeOfDayMinutes ?? 0).compareTo(
          b.timeOfDayMinutes ?? 0,
        );
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    return List<Reminder>.unmodifiable(sorted);
  }

  /// Next strictly future fire time for [alarm] after [after] (defaults to
  /// `clock.now()`).
  DateTime? nextOccurrence(Reminder alarm, {DateTime? after}) {
    final reference = after ?? _clock.now();
    if (alarm.scheduleType == ReminderScheduleType.oneOff) {
      final at = alarm.scheduledAt;
      if (at == null || !at.isAfter(reference)) return null;
      return at;
    }
    final minutes = alarm.timeOfDayMinutes;
    if (minutes == null) return null;
    return nextDailyOrWeeklyOccurrence(
      timeOfDayMinutes: minutes,
      repeatDays: alarm.repeatDays,
      after: reference,
    );
  }

  Future<Reminder> create({
    required String title,
    required int timeOfDayMinutes,
    Set<int> repeatDays = const {},
    String message = '',
    bool enabled = true,
  }) async {
    final created = await _repo.create(
      ReminderDraft(
        title: title,
        message: message,
        kind: ReminderKind.alarm,
        priority: ReminderPriority.hard,
        scheduleType: repeatDays.isEmpty
            ? ReminderScheduleType.dailyTime
            : ReminderScheduleType.weeklyDays,
        timeOfDayMinutes: timeOfDayMinutes,
        repeatDays: repeatDays,
        enabled: enabled,
        createdAt: _clock.now(),
      ),
    );
    await _syncNativeAlarm(created);
    return created;
  }

  Future<void> edit(Reminder alarm) async {
    await _repo.update(alarm);
    await _syncNativeAlarm(alarm);
  }

  Future<void> setEnabled(int id, bool enabled) async {
    await _repo.setEnabled(id, enabled, updatedAt: _clock.now());
    final updated = await _repo.getById(id);
    if (updated != null) {
      await _syncNativeAlarm(updated);
    }
  }

  Future<void> delete(int id) async {
    await _scheduler?.cancel(nativeAlarmIdFor(id));
    await _repo.delete(id);
  }

  /// Enabled alarms whose most recent occurrence falls within
  /// `[now - graceWindow, now]` and has not already been acted on since then.
  Future<List<Reminder>> getDue({
    Duration graceWindow = const Duration(minutes: 15),
  }) async {
    final now = _clock.now();
    final alarms = await listAll();
    final due = <Reminder>[];
    for (final alarm in alarms) {
      if (!alarm.enabled) continue;
      DateTime? recent;
      if (alarm.scheduleType == ReminderScheduleType.oneOff) {
        final at = alarm.scheduledAt;
        if (at != null && !at.isAfter(now)) recent = at;
      } else if (alarm.timeOfDayMinutes != null) {
        recent = mostRecentDailyOrWeeklyOccurrence(
          timeOfDayMinutes: alarm.timeOfDayMinutes!,
          repeatDays: alarm.repeatDays,
          atOrBefore: now,
        );
      }
      if (recent == null || now.difference(recent) > graceWindow) continue;
      final latest = await _repo.getLatestInstance(alarm.id);
      if (latest != null &&
          latest.status == ReminderInstanceStatus.acted &&
          latest.actedAt != null &&
          !latest.actedAt!.isBefore(recent)) {
        continue;
      }
      due.add(alarm);
    }
    return List<Reminder>.unmodifiable(due);
  }

  /// Re-arms the next repeating occurrence when an alarm finishes ringing.
  Future<void> handleAlarmEvent(AlarmEvent event) async {
    if (event.type != AlarmEventType.rang) return;
    final reminderId = reminderIdFromNative(event.id);
    if (reminderId == null) return;
    final alarm = await _repo.getById(reminderId);
    if (alarm == null || !alarm.enabled) return;
    await _syncNativeAlarm(alarm);
  }

  /// Re-arms every enabled alarm and cancels stale alarm-range entries
  /// (recovers after Android force-stop or timezone/clock shifts).
  Future<void> reconcileAll() async {
    final scheduler = _scheduler;
    if (scheduler == null) return;

    final alarms = await listAll();
    final enabledIds = <int>{};
    for (final alarm in alarms) {
      if (alarm.enabled) {
        enabledIds.add(nativeAlarmIdFor(alarm.id));
        await _syncNativeAlarm(alarm);
      }
    }

    final pending = await scheduler.pending();
    for (final req in pending) {
      final isAlarmRange =
          req.id >= alarmIdBase && req.id < alarmIdExclusiveMax;
      if (isAlarmRange && !enabledIds.contains(req.id)) {
        await scheduler.cancel(req.id);
      }
    }
  }

  Future<void> _syncNativeAlarm(Reminder alarm) async {
    final scheduler = _scheduler;
    if (scheduler == null) return;
    final nativeId = nativeAlarmIdFor(alarm.id);
    if (!alarm.enabled) {
      await scheduler.cancel(nativeId);
      return;
    }
    final nextAt = nextOccurrence(alarm);
    if (nextAt == null) {
      await scheduler.cancel(nativeId);
      return;
    }
    await scheduler.schedule(
      AlarmRequest(
        id: nativeId,
        at: nextAt,
        title: alarm.title,
        message: alarm.message,
        kind: AlarmKind.alarm,
      ),
    );
  }
}
