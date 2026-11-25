import '../../domain/clock.dart';
import '../../platform/alarm_event.dart';
import '../../platform/alarm_request.dart';
import '../../platform/alarm_scheduler.dart';
import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';
import 'alarm_sync_issue.dart';
import 'schedule_math.dart';

/// Pure-Dart feature logic for Hard Alarms (Spec 008), with optional sync to
/// Dev 1's Spec 012 [AlarmScheduler].
class AlarmFeature {
  AlarmFeature(
    this._repo,
    this._clock, {
    AlarmScheduler? alarmScheduler,
    void Function(AlarmSyncIssue issue)? onSyncIssue,
    Duration snoozeDuration = const Duration(minutes: 5),
  }) : _scheduler = alarmScheduler,
       _syncIssueCallback = onSyncIssue,
       _alarmSnoozeDuration = snoozeDuration;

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
  final void Function(AlarmSyncIssue issue)? _syncIssueCallback;
  final Duration _alarmSnoozeDuration;
  AlarmSyncIssue? _lastSyncIssue;

  /// The most recent non-fatal native scheduling refusal, cleared on the next
  /// successful sync or via [clearLastSyncIssue].
  AlarmSyncIssue? get lastSyncIssue => _lastSyncIssue;

  void clearLastSyncIssue() {
    _lastSyncIssue = null;
  }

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
    _lastSyncIssue = null;
    await _scheduler?.cancel(nativeAlarmIdFor(id));
    await _repo.delete(id);
  }

  DateTime? _mostRecentOccurrence(Reminder alarm, DateTime now) {
    if (alarm.scheduleType == ReminderScheduleType.oneOff) {
      final at = alarm.scheduledAt;
      if (at != null && !at.isAfter(now)) return at;
      return null;
    }
    final minutes = alarm.timeOfDayMinutes;
    if (minutes == null) return null;
    return mostRecentDailyOrWeeklyOccurrence(
      timeOfDayMinutes: minutes,
      repeatDays: alarm.repeatDays,
      atOrBefore: now,
    );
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
      final recent = _mostRecentOccurrence(alarm, now);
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

  /// Handles native alarm lifecycle callbacks (`rang`, `stopped`, `snoozed`):
  /// - `rang`: re-arms repeating alarms; auto-disables fired one-off alarms.
  /// - `stopped`: records an `acted` instance and disables fired one-off alarms.
  /// - `snoozed`: records a `snoozed` instance matching the native snooze window.
  Future<void> handleAlarmEvent(AlarmEvent event) async {
    final reminderId = reminderIdFromNative(event.id);
    if (reminderId == null) return;
    final alarm = await _repo.getById(reminderId);
    if (alarm == null) return;
    final now = _clock.now();

    switch (event.type) {
      case AlarmEventType.rang:
        if (!alarm.enabled) return;
        if (alarm.scheduleType == ReminderScheduleType.oneOff &&
            nextOccurrence(alarm, after: now) == null) {
          await _repo.setEnabled(alarm.id, false, updatedAt: now);
          await _scheduler?.cancel(nativeAlarmIdFor(alarm.id));
          return;
        }
        await _syncNativeAlarm(alarm);
      case AlarmEventType.stopped:
        final scheduledFor = _mostRecentOccurrence(alarm, now) ?? now;
        await _repo.createInstance(
          ReminderInstanceDraft(
            reminderId: alarm.id,
            scheduledFor: scheduledFor,
            status: ReminderInstanceStatus.acted,
            actedAt: now,
            updatedAt: now,
          ),
        );
        if (alarm.enabled &&
            alarm.scheduleType == ReminderScheduleType.oneOff &&
            nextOccurrence(alarm, after: now) == null) {
          await _repo.setEnabled(alarm.id, false, updatedAt: now);
        }
      case AlarmEventType.snoozed:
        final scheduledFor = _mostRecentOccurrence(alarm, now) ?? now;
        await _repo.createInstance(
          ReminderInstanceDraft(
            reminderId: alarm.id,
            scheduledFor: scheduledFor,
            status: ReminderInstanceStatus.snoozed,
            snoozedUntil: now.add(_alarmSnoozeDuration),
            updatedAt: now,
          ),
        );
    }
  }

  /// Re-arms every enabled alarm and cancels stale alarm-range entries
  /// (recovers after Android force-stop or timezone/clock shifts).
  ///
  /// Non-fatal [AlarmRefused] errors are collected and returned without halting
  /// the remaining alarms.
  Future<List<AlarmSyncIssue>> reconcileAll() async {
    final scheduler = _scheduler;
    if (scheduler == null) return const [];

    _lastSyncIssue = null;
    final issues = <AlarmSyncIssue>[];
    final alarms = await listAll();
    final enabledIds = <int>{};
    for (final alarm in alarms) {
      if (alarm.enabled) {
        enabledIds.add(nativeAlarmIdFor(alarm.id));
        final issue = await _syncNativeAlarm(
          alarm,
          clearPreviousOnSuccess: false,
        );
        if (issue != null) issues.add(issue);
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
    return List<AlarmSyncIssue>.unmodifiable(issues);
  }

  Future<AlarmSyncIssue?> _syncNativeAlarm(
    Reminder alarm, {
    bool clearPreviousOnSuccess = true,
  }) async {
    final scheduler = _scheduler;
    if (scheduler == null) return null;
    final nativeId = nativeAlarmIdFor(alarm.id);
    if (!alarm.enabled) {
      await scheduler.cancel(nativeId);
      if (clearPreviousOnSuccess) _lastSyncIssue = null;
      return null;
    }
    final nextAt = nextOccurrence(alarm);
    if (nextAt == null) {
      await scheduler.cancel(nativeId);
      if (clearPreviousOnSuccess) _lastSyncIssue = null;
      return null;
    }
    try {
      await scheduler.schedule(
        AlarmRequest(
          id: nativeId,
          at: nextAt,
          title: alarm.title,
          message: alarm.message,
          kind: AlarmKind.alarm,
        ),
      );
      if (clearPreviousOnSuccess) _lastSyncIssue = null;
      return null;
    } on AlarmRefused catch (e) {
      final issue = AlarmSyncIssue(
        nativeAlarmId: nativeId,
        reason: e.reason,
        itemId: alarm.id,
      );
      _lastSyncIssue = issue;
      _syncIssueCallback?.call(issue);
      return issue;
    }
  }
}
