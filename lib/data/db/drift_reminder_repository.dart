import 'package:drift/drift.dart';

import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [ReminderRepository] covering `reminders` and
/// `reminder_instances`.
class DriftReminderRepository implements ReminderRepository {
  DriftReminderRepository(this._db);

  final WijitDatabase _db;

  Reminder _mapReminder(ReminderRow row) => Reminder(
    id: row.id,
    title: row.title,
    message: row.message,
    kind: ReminderKind.values.byName(row.kind),
    priority: ReminderPriority.values.byName(row.priority),
    scheduleType: ReminderScheduleType.values.byName(row.scheduleType),
    intervalMinutes: row.intervalMinutes,
    timeOfDayMinutes: row.timeOfDayMinutes,
    repeatDays: decodeIntSet(row.repeatDays),
    scheduledAt: decodeNullableDateTime(row.scheduledAtMicros),
    enabled: row.enabled,
    sourceType: row.sourceType,
    sourceId: row.sourceId,
    createdAt: decodeDateTime(row.createdAtMicros),
    updatedAt: decodeDateTime(row.updatedAtMicros),
  );

  ReminderInstance _mapInstance(ReminderInstanceRow row) => ReminderInstance(
    id: row.id,
    reminderId: row.reminderId,
    scheduledFor: decodeDateTime(row.scheduledForMicros),
    status: ReminderInstanceStatus.values.byName(row.status),
    snoozedUntil: decodeNullableDateTime(row.snoozedUntilMicros),
    actedAt: decodeNullableDateTime(row.actedAtMicros),
    updatedAt: decodeDateTime(row.updatedAtMicros),
  );

  @override
  Future<List<Reminder>> getAll() async {
    final rows = await (_db.select(
      _db.reminders,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return List.unmodifiable(rows.map(_mapReminder));
  }

  @override
  Stream<List<Reminder>> watchAll() =>
      (_db.select(_db.reminders)..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch()
          .map((rows) => List<Reminder>.unmodifiable(rows.map(_mapReminder)));

  @override
  Future<List<Reminder>> getEnabled() async {
    final rows =
        await (_db.select(_db.reminders)
              ..where((t) => t.enabled.equals(true))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return List.unmodifiable(rows.map(_mapReminder));
  }

  @override
  Future<List<Reminder>> getByKind(ReminderKind kind) async {
    final rows =
        await (_db.select(_db.reminders)
              ..where((t) => t.kind.equals(kind.name))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return List.unmodifiable(rows.map(_mapReminder));
  }

  @override
  Future<Reminder?> getById(int id) async {
    final row = await (_db.select(
      _db.reminders,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapReminder(row);
  }

  @override
  Future<Reminder> create(ReminderDraft draft) async {
    final id = await _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            title: draft.title,
            message: Value(draft.message),
            kind: draft.kind.name,
            priority: draft.priority.name,
            scheduleType: draft.scheduleType.name,
            intervalMinutes: Value(draft.intervalMinutes),
            timeOfDayMinutes: Value(draft.timeOfDayMinutes),
            repeatDays: Value(encodeIntCollection(draft.repeatDays)),
            scheduledAtMicros: Value(encodeNullableDateTime(draft.scheduledAt)),
            enabled: Value(draft.enabled),
            sourceType: Value(draft.sourceType),
            sourceId: Value(draft.sourceId),
            createdAtMicros: encodeDateTime(draft.createdAt),
            updatedAtMicros: encodeDateTime(draft.updatedAt),
          ),
        );
    return Reminder(
      id: id,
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
  }

  @override
  Future<void> update(Reminder reminder) async {
    final updated =
        await (_db.update(
          _db.reminders,
        )..where((t) => t.id.equals(reminder.id))).write(
          RemindersCompanion(
            title: Value(reminder.title),
            message: Value(reminder.message),
            kind: Value(reminder.kind.name),
            priority: Value(reminder.priority.name),
            scheduleType: Value(reminder.scheduleType.name),
            intervalMinutes: Value(reminder.intervalMinutes),
            timeOfDayMinutes: Value(reminder.timeOfDayMinutes),
            repeatDays: Value(encodeIntCollection(reminder.repeatDays)),
            scheduledAtMicros: Value(
              encodeNullableDateTime(reminder.scheduledAt),
            ),
            enabled: Value(reminder.enabled),
            sourceType: Value(reminder.sourceType),
            sourceId: Value(reminder.sourceId),
            createdAtMicros: Value(encodeDateTime(reminder.createdAt)),
            updatedAtMicros: Value(encodeDateTime(reminder.updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('Reminder ${reminder.id} does not exist');
    }
  }

  @override
  Future<void> setEnabled(
    int id,
    bool enabled, {
    required DateTime updatedAt,
  }) async {
    final updated =
        await (_db.update(_db.reminders)..where((t) => t.id.equals(id))).write(
          RemindersCompanion(
            enabled: Value(enabled),
            updatedAtMicros: Value(encodeDateTime(updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('Reminder $id does not exist');
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.reminders)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<List<ReminderInstance>> getActedSince(DateTime since) async {
    final rows =
        await (_db.select(_db.reminderInstances)..where(
              (t) =>
                  t.status.equals(ReminderInstanceStatus.acted.name) &
                  t.actedAtMicros.isBiggerOrEqualValue(encodeDateTime(since)),
            ))
            .get();
    return List.unmodifiable(rows.map(_mapInstance));
  }

  @override
  Future<List<ReminderInstance>> getDueInstances(DateTime now) async {
    final nowMicros = encodeDateTime(now);
    final rows =
        await (_db.select(_db.reminderInstances)..where(
              (t) =>
                  (t.status.equals(ReminderInstanceStatus.pending.name) &
                      t.scheduledForMicros.isSmallerOrEqualValue(nowMicros)) |
                  (t.status.equals(ReminderInstanceStatus.snoozed.name) &
                      t.snoozedUntilMicros.isNotNull() &
                      t.snoozedUntilMicros.isSmallerOrEqualValue(nowMicros)),
            ))
            .get();
    final instances = rows.map(_mapInstance).toList()
      ..sort((a, b) {
        final cmp = a.effectiveDueAt.compareTo(b.effectiveDueAt);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    return List.unmodifiable(instances);
  }

  @override
  Future<ReminderInstance?> getLatestInstance(int reminderId) async {
    final row =
        await (_db.select(_db.reminderInstances)
              ..where((t) => t.reminderId.equals(reminderId))
              ..orderBy([
                (t) => OrderingTerm.desc(t.scheduledForMicros),
                (t) => OrderingTerm.desc(t.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _mapInstance(row);
  }

  @override
  Future<ReminderInstance> createInstance(ReminderInstanceDraft draft) async {
    final id = await _db
        .into(_db.reminderInstances)
        .insert(
          ReminderInstancesCompanion.insert(
            reminderId: draft.reminderId,
            scheduledForMicros: encodeDateTime(draft.scheduledFor),
            status: draft.status.name,
            snoozedUntilMicros: Value(
              encodeNullableDateTime(draft.snoozedUntil),
            ),
            actedAtMicros: Value(encodeNullableDateTime(draft.actedAt)),
            updatedAtMicros: encodeDateTime(draft.updatedAt),
          ),
        );
    return ReminderInstance(
      id: id,
      reminderId: draft.reminderId,
      scheduledFor: draft.scheduledFor,
      status: draft.status,
      snoozedUntil: draft.snoozedUntil,
      actedAt: draft.actedAt,
      updatedAt: draft.updatedAt,
    );
  }

  @override
  Future<void> updateInstanceStatus(
    int instanceId,
    ReminderInstanceStatus status, {
    DateTime? snoozedUntil,
    DateTime? actedAt,
    required DateTime updatedAt,
  }) async {
    if (status == ReminderInstanceStatus.snoozed && snoozedUntil == null) {
      throw ArgumentError.value(
        snoozedUntil,
        'snoozedUntil',
        'is required when status is snoozed',
      );
    }
    final updated =
        await (_db.update(
          _db.reminderInstances,
        )..where((t) => t.id.equals(instanceId))).write(
          ReminderInstancesCompanion(
            status: Value(status.name),
            snoozedUntilMicros: Value(encodeNullableDateTime(snoozedUntil)),
            actedAtMicros: Value(encodeNullableDateTime(actedAt)),
            updatedAtMicros: Value(encodeDateTime(updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('ReminderInstance $instanceId does not exist');
    }
  }

  @override
  Future<void> deleteInstancesForReminder(int reminderId) async {
    await (_db.delete(
      _db.reminderInstances,
    )..where((t) => t.reminderId.equals(reminderId))).go();
  }
}
