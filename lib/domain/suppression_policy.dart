import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';
import '../platform/context_snapshot.dart';
import '../platform/nudge_settings.dart';

/// Decides whether a nudge may be shown right now (spec 003, checkpoint 2).
///
/// Returns `null` to show it, or the reason to hold it in the deferred queue.
/// A reason only counts when the user's switch for it is on ([settings]);
/// the Gaming Gate master switch off means nothing is held (task A).
SuppressionReason? suppressionReason({
  required ContextSnapshot snapshot,
  required ReminderPriority priority,
  required Set<String> quietApps,
  NudgeSettings settings = const NudgeSettings.defaults(),
}) {
  // Hard reminders (alarm, med, event, timer) are never held (D9).
  if (priority == ReminderPriority.hard) return null;
  // Checked in a fixed order, so the most serious reason is the one stored (FR-005).
  // Unknown (null) facts, decision D3: an unknown call or DND counts as busy,
  // an unknown game or video does not (usage access is often off).
  final s = settings;
  if (s.suppressesCalls && snapshot.isInCall != false) {
    return SuppressionReason.call;
  }
  if (s.suppressesDnd && snapshot.isDnd != false) return SuppressionReason.dnd;
  if (s.suppressesGames && snapshot.isGameLikely == true) {
    return SuppressionReason.game;
  }
  if (s.suppressesVideo && snapshot.isFullscreenLandscapeVideo == true) {
    return SuppressionReason.fullscreenVideo;
  }
  if (s.quietAppsActive && quietApps.contains(snapshot.foregroundPackage)) {
    return SuppressionReason.quietApp;
  }
  return null;
}
