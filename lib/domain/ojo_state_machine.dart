import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';
import 'clock.dart';

/// OJO's states (spec 003, `docs/roles/dev2-state-diagram.md`).
enum OjoState {
  idle,
  peeking,
  awaitingResponse,
  acted,
  snoozed,
  retracted,
  suppressed,
}

/// A soft nudge OJO is asked to deliver.
class OjoNudge {
  const OjoNudge({
    required this.reminderId,
    required this.kind,
    required this.title,
    this.welcomeBack = false,
  });

  final int reminderId;
  final ReminderKind kind;

  /// Used as the line for custom reminders.
  final String title;

  /// True when the nudge comes back from the deferred queue (D8).
  final bool welcomeBack;
}

/// Something the caller must do. The machine itself does no I/O.
sealed class OjoEffect {
  const OjoEffect(this.nudge);
  final OjoNudge nudge;
}

/// Build the bubble for [nudge] with the dialogue and show it.
class ShowBubble extends OjoEffect {
  const ShowBubble(super.nudge);
}

/// Why OJO held a nudge.
enum HoldCause {
  /// The phone was busy; [HoldNudge.reason] says how.
  busyPhone,

  /// The bubble could not be shown (D16).
  overlayUnavailable,

  /// OJO was already handling another nudge (D17).
  ojoBusy,
}

/// Put [nudge] in the deferred queue (spec 006 stores it).
class HoldNudge extends OjoEffect {
  const HoldNudge(super.nudge, {required this.reason, required this.cause});

  /// The phone fact that made it busy; null when OJO held it for its own [cause].
  final SuppressionReason? reason;
  final HoldCause cause;
}

/// Forget [nudge]: a fresh one comes at its next due time.
class DropNudge extends OjoEffect {
  const DropNudge(super.nudge);
}

/// OJO's brain for one nudge at a time. Every input returns the effects to perform.
class OjoStateMachine {
  OjoStateMachine({
    required Clock clock,
    required int retractSeconds,
    required int snoozeMinutes,
  });

  OjoState _state = OjoState.idle;
  OjoState get state => _state;

  /// A soft nudge is due. [reason] is the suppression policy's answer (null = show).
  List<OjoEffect> nudgeDue(OjoNudge nudge, SuppressionReason? reason) {
    if (reason != null) return [_hold(nudge, reason, HoldCause.busyPhone)];
    _state = OjoState.peeking;
    return [ShowBubble(nudge)];
  }

  List<OjoEffect> overlayShown() {
    _state = OjoState.awaitingResponse;
    return const [];
  }

  /// Passes through `suppressed` back to `idle`. Screen time is never queued (D7).
  OjoEffect _hold(OjoNudge nudge, SuppressionReason? reason, HoldCause cause) {
    _state = OjoState.idle;
    if (nudge.kind == ReminderKind.screenTime) return DropNudge(nudge);
    return HoldNudge(nudge, reason: reason, cause: cause);
  }
}
