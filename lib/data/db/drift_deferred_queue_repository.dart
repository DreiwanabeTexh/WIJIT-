import 'package:drift/drift.dart';

import '../models/deferred_nudge.dart';
import '../repositories/deferred_queue_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [DeferredQueueRepository].
class DriftDeferredQueueRepository implements DeferredQueueRepository {
  DriftDeferredQueueRepository(this._db);

  final WijitDatabase _db;

  DeferredNudge _mapRow(DeferredQueueRow row) => DeferredNudge(
    id: row.id,
    reminderId: row.reminderId,
    instanceId: row.instanceId,
    title: row.title,
    message: row.message,
    reason: SuppressionReason.values.byName(row.reason),
    status: DeferredNudgeStatus.values.byName(row.status),
    queuedAt: decodeDateTime(row.queuedAtMicros),
    expiresAt: decodeNullableDateTime(row.expiresAtMicros),
    resurfacedAt: decodeNullableDateTime(row.resurfacedAtMicros),
  );

  SimpleSelectStatement<$DeferredQueueTable, DeferredQueueRow> _pendingQuery({
    DateTime? now,
  }) {
    final query = _db.select(_db.deferredQueue)
      ..where((t) {
        final isQueued = t.status.equals(DeferredNudgeStatus.queued.name);
        if (now == null) return isQueued;
        final nowMicros = encodeDateTime(now);
        return isQueued &
            (t.expiresAtMicros.isNull() |
                t.expiresAtMicros.isBiggerThanValue(nowMicros));
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.queuedAtMicros),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query;
  }

  @override
  Future<DeferredNudge> enqueue(DeferredNudgeDraft draft) async {
    final id = await _db
        .into(_db.deferredQueue)
        .insert(
          DeferredQueueCompanion.insert(
            reminderId: draft.reminderId,
            instanceId: Value(draft.instanceId),
            title: draft.title,
            message: Value(draft.message),
            reason: draft.reason.name,
            status: DeferredNudgeStatus.queued.name,
            queuedAtMicros: encodeDateTime(draft.queuedAt),
            expiresAtMicros: Value(encodeNullableDateTime(draft.expiresAt)),
          ),
        );
    return DeferredNudge(
      id: id,
      reminderId: draft.reminderId,
      instanceId: draft.instanceId,
      title: draft.title,
      message: draft.message,
      reason: draft.reason,
      status: DeferredNudgeStatus.queued,
      queuedAt: draft.queuedAt,
      expiresAt: draft.expiresAt,
    );
  }

  @override
  Future<List<DeferredNudge>> getPending({DateTime? now}) async {
    final rows = await _pendingQuery(now: now).get();
    return List.unmodifiable(rows.map(_mapRow));
  }

  @override
  Stream<List<DeferredNudge>> watchPending({DateTime? now}) => _pendingQuery(
    now: now,
  ).watch().map((rows) => List<DeferredNudge>.unmodifiable(rows.map(_mapRow)));

  @override
  Future<DeferredNudge?> peekNext({DateTime? now}) async {
    final row = await (_pendingQuery(now: now)..limit(1)).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<int> countPending({DateTime? now}) async {
    final rows = await _pendingQuery(now: now).get();
    return rows.length;
  }

  @override
  Future<void> markResurfaced(int id, DateTime resurfacedAt) async {
    await (_db.update(_db.deferredQueue)..where((t) => t.id.equals(id))).write(
      DeferredQueueCompanion(
        status: Value(DeferredNudgeStatus.resurfaced.name),
        resurfacedAtMicros: Value(encodeDateTime(resurfacedAt)),
      ),
    );
  }

  @override
  Future<void> dismiss(int id) async {
    await (_db.update(_db.deferredQueue)..where((t) => t.id.equals(id))).write(
      DeferredQueueCompanion(status: Value(DeferredNudgeStatus.dismissed.name)),
    );
  }

  @override
  Future<void> clearPending() async {
    await (_db.update(
      _db.deferredQueue,
    )..where((t) => t.status.equals(DeferredNudgeStatus.queued.name))).write(
      DeferredQueueCompanion(status: Value(DeferredNudgeStatus.dismissed.name)),
    );
  }

  @override
  Future<int> purgeExpired(DateTime now) async {
    final nowMicros = encodeDateTime(now);
    return (_db.delete(_db.deferredQueue)..where(
          (t) =>
              t.status.equals(DeferredNudgeStatus.queued.name) &
              t.expiresAtMicros.isNotNull() &
              t.expiresAtMicros.isSmallerOrEqualValue(nowMicros),
        ))
        .go();
  }
}
