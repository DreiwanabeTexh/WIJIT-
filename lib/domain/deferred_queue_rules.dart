import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';

/// The queue rules (spec 006). Pure functions; the brain applies them.

/// When a nudge held at [heldAt] stops being worth showing (D7, D23).
///
/// Returns null when it should not be queued at all: screen time only matters
/// while you are on the phone, and a nudge that is already stale is dropped.
DateTime? heldExpiry({
  required Reminder reminder,
  required DateTime scheduledFor,
  required DateTime heldAt,
}) {
  if (reminder.kind == ReminderKind.screenTime) return null;
  final expiry = reminder.scheduleType == ReminderScheduleType.interval
      // A fresh one is due one interval after this was held (D20), and replaces it.
      ? heldAt.add(Duration(minutes: reminder.intervalMinutes!))
      : scheduledFor.add(const Duration(hours: 2));
  return expiry.isAfter(heldAt) ? expiry : null;
}

/// D12: water first, then stretch, then bedtime; soft custom reminders last.
const _rank = {
  ReminderKind.water: 0,
  ReminderKind.stretch: 1,
  ReminderKind.bedtime: 2,
};

/// The one held nudge to show when the phone is free again (D8), or null.
///
/// Only entries queued after [queuedAfter] (the last welcome-back) count: the
/// ones passed over then stay listed in the hub until they expire (D11).
DeferredNudge? pickResurface(
  List<DeferredNudge> pending,
  Map<int, ReminderKind> kindOf, {
  DateTime? queuedAfter,
}) {
  int rank(DeferredNudge n) => _rank[kindOf[n.reminderId]] ?? 3;
  DeferredNudge? best;
  for (final n in pending) {
    if (queuedAfter != null && !n.queuedAt.isAfter(queuedAfter)) continue;
    final better =
        best == null ||
        rank(n) < rank(best) ||
        (rank(n) == rank(best) && n.queuedAt.isAfter(best.queuedAt));
    if (better) best = n;
  }
  return best;
}
