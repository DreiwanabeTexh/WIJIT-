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

/// OJO's brain for one nudge at a time. Every input returns the effects to perform.
class OjoStateMachine {
  OjoStateMachine({
    required Clock clock,
    required int retractSeconds,
    required int snoozeMinutes,
  });

  OjoState _state = OjoState.idle;
  OjoState get state => _state;

  List<OjoEffect> nudgeDue(OjoNudge nudge, Object? reason) {
    _state = OjoState.peeking;
    return [ShowBubble(nudge)];
  }

  List<OjoEffect> overlayShown() {
    _state = OjoState.awaitingResponse;
    return const [];
  }
}
