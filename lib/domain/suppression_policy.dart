import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';
import '../platform/context_snapshot.dart';

/// Decides whether a nudge may be shown right now (spec 003, checkpoint 2).
///
/// Returns `null` to show it, or the reason to hold it in the deferred queue.
SuppressionReason? suppressionReason({
  required ContextSnapshot snapshot,
  required ReminderPriority priority,
  required Set<String> quietApps,
}) {
  // Hard reminders (alarm, med, event, timer) are never held (D9).
  if (priority == ReminderPriority.hard) return null;
  // Checked in a fixed order, so the most serious reason is the one stored (FR-005).
  // Unknown (null) facts, decision D3: an unknown call or DND counts as busy,
  // an unknown game or video does not (usage access is often off).
  if (snapshot.isInCall != false) return SuppressionReason.call;
  if (snapshot.isDnd != false) return SuppressionReason.dnd;
  if (snapshot.isGameLikely == true) return SuppressionReason.game;
  if (snapshot.isFullscreenLandscapeVideo == true) {
    return SuppressionReason.fullscreenVideo;
  }
  if (quietApps.contains(snapshot.foregroundPackage)) {
    return SuppressionReason.quietApp;
  }
  return null;
}
