import 'dart:async';

import '../models/deferred_nudge.dart';
import '../repositories/deferred_queue_repository.dart';

/// Pure-Dart in-memory fake for [DeferredQueueRepository].
class InMemoryDeferredQueueRepository implements DeferredQueueRepository {
  InMemoryDeferredQueueRepository({
    Iterable<DeferredNudge> initialItems = const [],
  }) {
    for (final item in initialItems) {
      _items[item.id] = item;
      if (item.id >= _nextId) _nextId = item.id + 1;
    }
  }

  final Map<int, DeferredNudge> _items = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  void _emitChange() {
    if (!_changes.isClosed) _changes.add(null);
  }

  List<DeferredNudge> _pendingSync({DateTime? now}) {
    final list =
        _items.values.where((item) {
          if (item.status != DeferredNudgeStatus.queued) return false;
          if (now != null && item.isExpiredAt(now)) return false;
          return true;
        }).toList()..sort((a, b) {
          final cmp = a.queuedAt.compareTo(b.queuedAt);
          return cmp != 0 ? cmp : a.id.compareTo(b.id);
        });
    return list;
  }

  @override
  Future<DeferredNudge> enqueue(DeferredNudgeDraft draft) async {
    final item = DeferredNudge(
      id: _nextId++,
      reminderId: draft.reminderId,
      instanceId: draft.instanceId,
      title: draft.title,
      message: draft.message,
      reason: draft.reason,
      status: DeferredNudgeStatus.queued,
      queuedAt: draft.queuedAt,
      expiresAt: draft.expiresAt,
    );
    _items[item.id] = item;
    _emitChange();
    return item;
  }

  @override
  Future<List<DeferredNudge>> getPending({DateTime? now}) async =>
      List.unmodifiable(_pendingSync(now: now));

  @override
  Stream<List<DeferredNudge>> watchPending({DateTime? now}) {
    late StreamController<List<DeferredNudge>> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<List<DeferredNudge>>(
      onListen: () {
        controller.add(List.unmodifiable(_pendingSync(now: now)));
        sub = _changes.stream.listen((_) {
          if (!controller.isClosed) {
            controller.add(List.unmodifiable(_pendingSync(now: now)));
          }
        });
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<DeferredNudge?> peekNext({DateTime? now}) async {
    final list = _pendingSync(now: now);
    return list.isEmpty ? null : list.first;
  }

  @override
  Future<int> countPending({DateTime? now}) async =>
      _pendingSync(now: now).length;

  @override
  Future<void> markResurfaced(int id, DateTime resurfacedAt) async {
    final existing = _items[id];
    if (existing == null) return;
    _items[id] = existing.copyWith(
      status: DeferredNudgeStatus.resurfaced,
      resurfacedAt: resurfacedAt,
    );
    _emitChange();
  }

  @override
  Future<void> dismiss(int id) async {
    final existing = _items[id];
    if (existing == null) return;
    _items[id] = existing.copyWith(status: DeferredNudgeStatus.dismissed);
    _emitChange();
  }

  @override
  Future<void> clearPending() async {
    for (final id in _items.keys.toList()) {
      final item = _items[id]!;
      if (item.status == DeferredNudgeStatus.queued) {
        _items[id] = item.copyWith(status: DeferredNudgeStatus.dismissed);
      }
    }
    _emitChange();
  }

  @override
  Future<int> purgeExpired(DateTime now) async {
    final expiredIds = _items.values
        .where(
          (item) =>
              item.status == DeferredNudgeStatus.queued &&
              item.isExpiredAt(now),
        )
        .map((item) => item.id)
        .toList();
    for (final id in expiredIds) {
      _items.remove(id);
    }
    if (expiredIds.isNotEmpty) _emitChange();
    return expiredIds.length;
  }
}
