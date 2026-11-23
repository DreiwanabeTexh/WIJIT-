import 'package:drift/drift.dart';

import '../models/timer_entry.dart';
import '../repositories/timer_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [TimerRepository].
class DriftTimerRepository implements TimerRepository {
  DriftTimerRepository(this._db);

  final WijitDatabase _db;

  TimerEntry _mapRow(TimerRow row) => TimerEntry(
    id: row.id,
    label: row.label,
    durationSeconds: row.durationSeconds,
    remainingSeconds: row.remainingSeconds,
    status: TimerStatus.values.byName(row.status),
    startedAt: decodeNullableDateTime(row.startedAtMicros),
    endsAt: decodeNullableDateTime(row.endsAtMicros),
    createdAt: decodeDateTime(row.createdAtMicros),
    updatedAt: decodeDateTime(row.updatedAtMicros),
  );

  @override
  Future<List<TimerEntry>> getAll() async {
    final rows = await (_db.select(
      _db.timers,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return List.unmodifiable(rows.map(_mapRow));
  }

  @override
  Future<TimerEntry?> getById(int id) async {
    final row = await (_db.select(
      _db.timers,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<List<TimerEntry>> getDue(DateTime now) async {
    final nowMicros = encodeDateTime(now);
    final rows =
        await (_db.select(_db.timers)
              ..where(
                (t) =>
                    t.status.equals(TimerStatus.running.name) &
                    t.endsAtMicros.isNotNull() &
                    t.endsAtMicros.isSmallerOrEqualValue(nowMicros),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.endsAtMicros),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return List.unmodifiable(rows.map(_mapRow));
  }

  @override
  Future<TimerEntry> create(TimerEntryDraft draft) async {
    final id = await _db
        .into(_db.timers)
        .insert(
          TimersCompanion.insert(
            label: draft.label,
            durationSeconds: draft.durationSeconds,
            remainingSeconds: draft.remainingSeconds,
            status: draft.status.name,
            startedAtMicros: Value(encodeNullableDateTime(draft.startedAt)),
            endsAtMicros: Value(encodeNullableDateTime(draft.endsAt)),
            createdAtMicros: encodeDateTime(draft.createdAt),
            updatedAtMicros: encodeDateTime(draft.updatedAt),
          ),
        );
    return TimerEntry(
      id: id,
      label: draft.label,
      durationSeconds: draft.durationSeconds,
      remainingSeconds: draft.remainingSeconds,
      status: draft.status,
      startedAt: draft.startedAt,
      endsAt: draft.endsAt,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
  }

  @override
  Future<void> update(TimerEntry timer) async {
    final updated =
        await (_db.update(
          _db.timers,
        )..where((t) => t.id.equals(timer.id))).write(
          TimersCompanion(
            label: Value(timer.label),
            durationSeconds: Value(timer.durationSeconds),
            remainingSeconds: Value(timer.remainingSeconds),
            status: Value(timer.status.name),
            startedAtMicros: Value(encodeNullableDateTime(timer.startedAt)),
            endsAtMicros: Value(encodeNullableDateTime(timer.endsAt)),
            createdAtMicros: Value(encodeDateTime(timer.createdAt)),
            updatedAtMicros: Value(encodeDateTime(timer.updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('TimerEntry ${timer.id} does not exist');
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.timers)..where((t) => t.id.equals(id))).go();
  }
}
