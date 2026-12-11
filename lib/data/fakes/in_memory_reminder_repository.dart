import 'dart:async';

import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';

/// Pure-Dart in-memory fake for [ReminderRepository].
class InMemoryReminderRepository implements ReminderRepository {
  InMemoryReminderRepository({
    Iterable<Reminder> initialReminders = const [],
    Iterable<ReminderInstance> initialInstances = const [],
  }) {
    for (final r in initialReminders) {
      _reminders[r.id] = r;
      if (r.id >= _nextReminderId) _nextReminderId = r.id + 1;
    }
    for (final inst in initialInstances) {
      _instances[inst.id] = inst;
      if (inst.id >= _nextInstanceId) _nextInstanceId = inst.id + 1;
    }
  }

  final Map<int, Reminder> _reminders = {};
  final Map<int, ReminderInstance> _instances = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextReminderId = 1;
  int _nextInstanceId = 1;

  List<Reminder> _allSorted() {
    final list = _reminders.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return List<Reminder>.unmodifiable(list);
  }

  void _emitChange() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Future<List<Reminder>> getAll() async => _allSorted();

  @override
  Stream<List<Reminder>> watchAll() {
    late StreamController<List<Reminder>> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<List<Reminder>>(
      onListen: () {
        controller.add(_allSorted());
        sub = _changes.stream.listen((_) {
          if (!controller.isClosed) controller.add(_allSorted());
        });
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<List<Reminder>> getEnabled() async {
    final list = _reminders.values.where((r) => r.enabled).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(list);
  }

  @override
  Future<List<Reminder>> getByKind(ReminderKind kind) async {
    final list = _reminders.values.where((r) => r.kind == kind).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(list);
  }

  @override
  Future<Reminder?> getById(int id) async => _reminders[id];

  @override
  Future<Reminder> create(ReminderDraft draft) async {
    final reminder = Reminder(
      id: _nextReminderId++,
      title: draft.title,
      message: draft.message,
      kind: draft.kind,
      priority: draft.priority,
      scheduleType: draft.scheduleType,
      intervalMinutes: draft.intervalMinutes,
      timeOfDayMinutes: draft.timeOfDayMinutes,
      repeatDays: draft.repeatDays,
      scheduledAt: draft.scheduledAt,
      enabled: draft.enabled,
      sourceType: draft.sourceType,
      sourceId: draft.sourceId,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
    _reminders[reminder.id] = reminder;
    _emitChange();
    return reminder;
  }

  @override
  Future<void> update(Reminder reminder) async {
    if (!_reminders.containsKey(reminder.id)) {
      throw StateError('Reminder ${reminder.id} does not exist');
    }
    _reminders[reminder.id] = reminder;
    _emitChange();
  }

  @override
  Future<void> setEnabled(
    int id,
    bool enabled, {
    required DateTime updatedAt,
  }) async {
    final existing = _reminders[id];
    if (existing == null) {
      throw StateError('Reminder $id does not exist');
    }
    _reminders[id] = existing.copyWith(enabled: enabled, updatedAt: updatedAt);
    _emitChange();
  }

  @override
  Future<void> delete(int id) async {
    _reminders.remove(id);
    _instances.removeWhere((_, inst) => inst.reminderId == id);
    _emitChange();
  }

  @override
  Future<List<ReminderInstance>> getActedSince(DateTime since) async =>
      List.unmodifiable(
        _instances.values.where(
          (i) =>
              i.status == ReminderInstanceStatus.acted &&
              i.actedAt != null &&
              !i.actedAt!.isBefore(since),
        ),
      );

  @override
  Future<List<ReminderInstance>> getDueInstances(DateTime now) async {
    final due =
        _instances.values.where((inst) {
          if (inst.status == ReminderInstanceStatus.pending) {
            return !inst.scheduledFor.isAfter(now);
          }
          if (inst.status == ReminderInstanceStatus.snoozed &&
              inst.snoozedUntil != null) {
            return !inst.snoozedUntil!.isAfter(now);
          }
          return false;
        }).toList()..sort((a, b) {
          final cmp = a.effectiveDueAt.compareTo(b.effectiveDueAt);
          return cmp != 0 ? cmp : a.id.compareTo(b.id);
        });
    return List.unmodifiable(due);
  }

  @override
  Future<ReminderInstance?> getLatestInstance(int reminderId) async {
    final matching = _instances.values
        .where((inst) => inst.reminderId == reminderId)
        .toList();
    if (matching.isEmpty) return null;
    matching.sort((a, b) {
      final cmp = b.scheduledFor.compareTo(a.scheduledFor);
      return cmp != 0 ? cmp : b.id.compareTo(a.id);
    });
    return matching.first;
  }

  @override
  Future<ReminderInstance> createInstance(ReminderInstanceDraft draft) async {
    final instance = ReminderInstance(
      id: _nextInstanceId++,
      reminderId: draft.reminderId,
      scheduledFor: draft.scheduledFor,
      status: draft.status,
      snoozedUntil: draft.snoozedUntil,
      actedAt: draft.actedAt,
      updatedAt: draft.updatedAt,
    );
    _instances[instance.id] = instance;
    return instance;
  }

  @override
  Future<void> updateInstanceStatus(
    int instanceId,
    ReminderInstanceStatus status, {
    DateTime? snoozedUntil,
    DateTime? actedAt,
    required DateTime updatedAt,
  }) async {
    final existing = _instances[instanceId];
    if (existing == null) {
      throw StateError('ReminderInstance $instanceId does not exist');
    }
    _instances[instanceId] = existing.copyWith(
      status: status,
      snoozedUntil: snoozedUntil,
      actedAt: actedAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<void> deleteInstancesForReminder(int reminderId) async {
    _instances.removeWhere((_, inst) => inst.reminderId == reminderId);
  }
}
