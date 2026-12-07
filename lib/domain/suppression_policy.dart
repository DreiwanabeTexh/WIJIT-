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
  if (snapshot.isInCall == true) return SuppressionReason.call;
  if (snapshot.isDnd == true) return SuppressionReason.dnd;
  if (snapshot.isGameLikely == true) return SuppressionReason.game;
  if (snapshot.isFullscreenLandscapeVideo == true) {
    return SuppressionReason.fullscreenVideo;
  }
  if (quietApps.contains(snapshot.foregroundPackage)) {
    return SuppressionReason.quietApp;
  }
  return null;
}
