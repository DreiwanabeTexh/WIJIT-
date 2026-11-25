import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_reminder_repository.dart';
import '../../data/features/alarm_feature.dart';
import '../../data/models/reminder.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../domain/clock.dart';
import '../../platform/alarm_scheduler.dart';

/// Screen contract for Alarms (Spec 008). Alarms are stored as hard reminders
/// (`ReminderKind.alarm`, `ReminderPriority.hard`).
abstract class AlarmViewModel extends ChangeNotifier {
  List<Reminder> get alarms;
  bool get isLoading;
  String? get errorMessage;
  String? get syncWarning;

  Future<void> refresh();
  Future<Reminder> addAlarm({
    required String title,
    required int timeOfDayMinutes,
    Set<int> repeatDays = const {},
    String message = '',
  });
  Future<void> editAlarm(Reminder alarm);
  Future<void> toggleAlarm(int alarmId, bool enabled);
  Future<void> deleteAlarm(int alarmId);
  void clearError();
  void clearSyncWarning();
}

/// Real repository-backed [AlarmViewModel] (Checkpoints 3 & 4).
///
/// When [alarmScheduler] (Spec 012) is provided, every create, edit, toggle,
/// and delete automatically keeps native exact alarms in sync.
class RepositoryAlarmViewModel extends AlarmViewModel {
  RepositoryAlarmViewModel(
    ReminderRepository repo, {
    Clock? clock,
    AlarmScheduler? alarmScheduler,
    List<Reminder> initialAlarms = const [],
  }) : _feature = AlarmFeature(
         repo,
         clock ?? const SystemClock(),
         alarmScheduler: alarmScheduler,
       ),
       _alarms = List<Reminder>.unmodifiable(_sort(initialAlarms));

  final AlarmFeature _feature;
  List<Reminder> _alarms;
  bool _isLoading = false;
  String? _errorMessage;
  String? _syncWarning;

  @override
  List<Reminder> get alarms => _alarms;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  String? get syncWarning => _syncWarning;

  Future<void> _sync() async {
    _alarms = await _feature.listAll();
  }

  void _captureSyncWarning() {
    _syncWarning = _feature.lastSyncIssue?.userMessage;
  }

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void clearSyncWarning() {
    _feature.clearLastSyncIssue();
    if (_syncWarning == null) return;
    _syncWarning = null;
    notifyListeners();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _sync();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  Future<Reminder> addAlarm({
    required String title,
    required int timeOfDayMinutes,
    Set<int> repeatDays = const {},
    String message = '',
  }) async {
    _errorMessage = null;
    try {
      final created = await _feature.create(
        title: title,
        timeOfDayMinutes: timeOfDayMinutes,
        repeatDays: repeatDays,
        message: message,
      );
      _captureSyncWarning();
      await _sync();
      notifyListeners();
      return created;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid alarm';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> editAlarm(Reminder alarm) async {
    _errorMessage = null;
    await _feature.edit(alarm);
    _captureSyncWarning();
    await _sync();
    notifyListeners();
  }

  @override
  Future<void> toggleAlarm(int alarmId, bool enabled) async {
    _errorMessage = null;
    await _feature.setEnabled(alarmId, enabled);
    _captureSyncWarning();
    await _sync();
    notifyListeners();
  }

  @override
  Future<void> deleteAlarm(int alarmId) async {
    _errorMessage = null;
    await _feature.delete(alarmId);
    _captureSyncWarning();
    await _sync();
    notifyListeners();
  }

  static List<Reminder> _sort(Iterable<Reminder> items) {
    final list = items.where((r) => r.kind == ReminderKind.alarm).toList()
      ..sort((a, b) {
        final aMin = a.timeOfDayMinutes ?? 0;
        final bMin = b.timeOfDayMinutes ?? 0;
        final cmp = aMin.compareTo(bMin);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    return list;
  }
}

/// Checkpoint 1 fake implementation for Assets 1's Alarm screen.
class FakeAlarmViewModel extends RepositoryAlarmViewModel {
  factory FakeAlarmViewModel({
    Clock? clock,
    bool seeded = true,
    List<Reminder>? initialAlarms,
  }) {
    final activeClock = clock ?? const SystemClock();
    final seed =
        initialAlarms ??
        (seeded ? _defaultAlarms(activeClock.now()) : const []);
    return FakeAlarmViewModel._(
      InMemoryReminderRepository(initialReminders: seed),
      clock: activeClock,
      initialAlarms: seed,
    );
  }

  FakeAlarmViewModel._(super.repo, {super.clock, super.initialAlarms});

  static List<Reminder> _defaultAlarms(DateTime now) => [
    Reminder(
      id: 101,
      title: 'Morning classes',
      message: 'Time to get up!',
      kind: ReminderKind.alarm,
      priority: ReminderPriority.hard,
      scheduleType: ReminderScheduleType.weeklyDays,
      timeOfDayMinutes: 6 * 60 + 30,
      repeatDays: const {1, 2, 3, 4, 5},
      createdAt: now,
      updatedAt: now,
    ),
    Reminder(
      id: 102,
      title: 'Weekend wake-up',
      kind: ReminderKind.alarm,
      priority: ReminderPriority.hard,
      scheduleType: ReminderScheduleType.weeklyDays,
      timeOfDayMinutes: 8 * 60,
      repeatDays: const {6, 7},
      enabled: false,
      createdAt: now,
      updatedAt: now,
    ),
  ];
}
