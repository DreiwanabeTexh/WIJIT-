import '../models/deferred_nudge.dart';

/// Local storage contract for `deferred_queue` (suppressed soft nudges).
/// Pure Dart (constitution II): usable directly by `lib/domain/`.
abstract class DeferredQueueRepository {
  Future<DeferredNudge> enqueue(DeferredNudgeDraft draft);

  /// Queued nudges ordered FIFO by `queuedAt` ascending then ID.
  /// When [now] is supplied, expired entries (`expiresAt <= now`) are excluded.
  Future<List<DeferredNudge>> getPending({DateTime? now});

  /// Reactive stream of queued nudges ordered FIFO by `queuedAt` ascending.
  Stream<List<DeferredNudge>> watchPending({DateTime? now});

  /// Next pending nudge ready to resurface, or `null` if none.
  Future<DeferredNudge?> peekNext({DateTime? now});

  Future<int> countPending({DateTime? now});

  Future<void> markResurfaced(int id, DateTime resurfacedAt);

  /// Marks a queued nudge as dismissed. Safe no-op if missing.
  Future<void> dismiss(int id);

  /// Dismisses all currently queued nudges.
  Future<void> clearPending();

  /// Removes queued nudges expired at or before [now]. Returns count removed.
  Future<int> purgeExpired(DateTime now);
}
