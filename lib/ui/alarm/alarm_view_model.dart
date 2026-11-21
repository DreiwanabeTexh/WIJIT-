import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_reminder_repository.dart';
import '../../data/models/reminder.dart';
import '../../domain/clock.dart';

/// Screen contract for Alarms (Spec 008). Alarms are stored as hard reminders
/// (`ReminderKind.alarm`, `ReminderPriority.hard`).
abstract class AlarmViewModel extends ChangeNotifier {
  List<Reminder> get alarms;
  bool get isLoading;
  String? get errorMessage;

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
}

/// Checkpoint 1 fake implementation for Assets 1's Alarm screen.
class FakeAlarmViewModel extends AlarmViewModel {
  FakeAlarmViewModel({
    Clock? clock,
    bool seeded = true,
    List<Reminder>? initialAlarms,
  }) : _clock = clock ?? const SystemClock() {
    final now = _clock.now();
    final seed = initialAlarms ?? (seeded ? _defaultAlarms(now) : const []);
    _repo = InMemoryReminderRepository(initialReminders: seed);
    _alarms = List<Reminder>.unmodifiable(_sort(seed));
  }

  final Clock _clock;
  late final InMemoryReminderRepository _repo;
  List<Reminder> _alarms = const [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<Reminder> get alarms => _alarms;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  Future<void> _sync() async {
    final items = await _repo.getByKind(ReminderKind.alarm);
    _alarms = List<Reminder>.unmodifiable(_sort(items));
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
          createdAt: _clock.now(),
        ),
      );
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
    await _repo.update(alarm);
    await _sync();
    notifyListeners();
  }

  @override
  Future<void> toggleAlarm(int alarmId, bool enabled) async {
    _errorMessage = null;
    await _repo.setEnabled(alarmId, enabled, updatedAt: _clock.now());
    await _sync();
    notifyListeners();
  }

  @override
  Future<void> deleteAlarm(int alarmId) async {
    _errorMessage = null;
    await _repo.delete(alarmId);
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
