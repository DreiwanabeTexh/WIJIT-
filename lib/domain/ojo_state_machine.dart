import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';
import '../platform/overlay_event.dart';
import 'clock.dart';
import 'ojo_chat.dart';

/// D13: you can drink water or stretch right away, so their button means done;
/// bedtime and screen time get "In a bit" (snooze). Used by the machine and the dialogue.
bool tapMeansDone(ReminderKind kind) =>
    kind != ReminderKind.bedtime && kind != ReminderKind.screenTime;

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
    this.message = '',
    this.welcomeBack = false,
    this.instanceId,
    this.chat,
  });

  /// The user's "What OJO says" line (`Reminder.message`), mixed into the
  /// line pool (D32). Empty when there is none.
  final String message;

  final int reminderId;

  /// The stored reminder instance this nudge belongs to (spec 006), if any.
  final int? instanceId;
  final ReminderKind kind;

  /// The line for custom reminders when [message] is empty.
  final String title;

  /// True when the nudge comes back from the deferred queue (D8).
  final bool welcomeBack;

  /// Set when this is a chat, not a reminder (spec 014): it is never stored,
  /// held, snoozed or retried (AC1).
  final OjoChat? chat;
}

/// Something the caller must do. The machine itself does no I/O.
sealed class OjoEffect {
  const OjoEffect(this.nudge);
  final OjoNudge nudge;
}

/// Build the bubble for [nudge] with the dialogue and show it.
class ShowBubble extends OjoEffect {
  const ShowBubble(super.nudge, {this.retry = false});

  /// True for the one peek after an ignored bubble (D14): the dialogue then
  /// picks a "no rush" line (D34).
  final bool retry;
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

/// The user tapped a "done" button (water, stretch, custom).
class NudgeActed extends OjoEffect {
  const NudgeActed(super.nudge);
}

/// OJO will peek again at [until] (a tap on "In a bit", or the first ignore).
class NudgeSnoozed extends OjoEffect {
  const NudgeSnoozed(super.nudge, {required this.until});
  final DateTime until;
}

/// Ignored twice: OJO gives up until the next due time (D14).
class NudgeRetracted extends OjoEffect {
  const NudgeRetracted(super.nudge);
}

/// OJO's brain for one nudge at a time. Every input returns the effects to perform.
class OjoStateMachine {
  OjoStateMachine({
    required this.clock,
    required int retractSeconds,
    required int snoozeMinutes,
  }) : _snooze = Duration(minutes: snoozeMinutes),
       _safetyTimeout = Duration(seconds: retractSeconds + 5);

  /// All time comes from here (constitution II).
  final Clock clock;
  final Duration _snooze;

  /// FR-011: if the overlay never reports back, treat the bubble as ignored after this.
  final Duration _safetyTimeout;
  DateTime? _bubbleDeadline;

  OjoState _state = OjoState.idle;
  OjoState get state => _state;

  /// The nudge OJO is handling (peeking, awaiting a response, or snoozed).
  OjoNudge? _current;
  OjoNudge? get current => _current;
  DateTime? _snoozeUntil;

  /// D14: each nudge gets one retry after being ignored.
  bool _ignoredOnce = false;

  /// The next peek follows an ignored bubble, not an "In a bit" tap (D34).
  bool _retryNext = false;

  /// The snoozed nudge set aside while a heads-up cuts in (D48).
  ({OjoNudge nudge, DateTime until, bool ignoredOnce, bool retryNext})? _aside;

  /// A soft nudge is due. [reason] is the suppression policy's answer (null = show).
  List<OjoEffect> nudgeDue(OjoNudge nudge, SuppressionReason? reason) {
    final current = _current;
    if (current != null) {
      // D17: OJO is busy with another nudge. Same type: drop; different type: hold.
      if (_sameType(nudge, current)) return [DropNudge(nudge)];
      return [_queueOrDrop(nudge, reason, HoldCause.ojoBusy)];
    }
    if (reason != null) return [_hold(nudge, reason, HoldCause.busyPhone)];
    _current = nudge;
    _ignoredOnce = false;
    _retryNext = false;
    _state = OjoState.peeking;
    return [ShowBubble(nudge)];
  }

  /// D48: a heads-up ([nudge] is a chat) may cut in while OJO only waits on a
  /// snooze, with nothing on screen. The snoozed nudge is set aside and comes
  /// back, snoozed as before, when the heads-up ends. Anything else: no effect.
  List<OjoEffect> cutIn(OjoNudge nudge) {
    if (_state != OjoState.snoozed || nudge.chat == null || _aside != null) {
      return const [];
    }
    _aside = (
      nudge: _current!,
      until: _snoozeUntil!,
      ignoredOnce: _ignoredOnce,
      retryNext: _retryNext,
    );
    _current = nudge;
    _state = OjoState.peeking;
    return [ShowBubble(nudge)];
  }

  /// After a chat: back to the nudge set aside (D48), or idle.
  void _endChat() {
    final aside = _aside;
    _aside = null;
    if (aside == null) {
      _current = null;
      _state = OjoState.idle;
      return;
    }
    _current = aside.nudge;
    _snoozeUntil = aside.until;
    _ignoredOnce = aside.ignoredOnce;
    _retryNext = aside.retryNext;
    _state = OjoState.snoozed;
  }

  /// The overlay put the bubble on screen.
  List<OjoEffect> overlayShown() {
    if (_state != OjoState.peeking) return const [];
    _state = OjoState.awaitingResponse;
    _bubbleDeadline = clock.now().add(_safetyTimeout);
    return const [];
  }

  /// The overlay could not show the bubble (for example, no permission): hold it (D16).
  List<OjoEffect> overlayFailed() {
    if (_state != OjoState.peeking) return const [];
    final nudge = _current!;
    _current = null;
    if (nudge.chat != null && _aside != null) {
      _endChat(); // a heads-up that could not show: nothing to hold
      return [DropNudge(nudge)];
    }
    return [_hold(nudge, null, HoldCause.overlayUnavailable)];
  }

  /// The bubble's single event: the user tapped its button, or it left by itself.
  /// Events that arrive when no bubble is up (late or duplicate) are ignored.
  List<OjoEffect> overlayEvent(OverlayEvent event) {
    if (_state != OjoState.awaitingResponse) return const [];
    final nudge = _current!;
    if (nudge.chat != null) {
      // AC1: a chat has no retry and no snooze; tapped or not, it is over.
      _endChat();
      return [
        event == OverlayEvent.retracted
            ? NudgeRetracted(nudge)
            : NudgeActed(nudge),
      ];
    }
    if (event == OverlayEvent.retracted) {
      if (!_ignoredOnce) {
        _ignoredOnce = true;
        _retryNext = true;
        return [_snoozeCurrent()];
      }
      _current = null;
      _state = OjoState.idle; // passes through `retracted`
      return [NudgeRetracted(nudge)];
    }
    if (tapMeansDone(nudge.kind)) {
      _current = null;
      _state = OjoState.idle; // passes through `acted`
      return [NudgeActed(nudge)];
    }
    _retryNext = false;
    return [_snoozeCurrent()];
  }

  /// Called by the caller's timer (D10) with the policy's answer right now.
  /// Acts on a snooze that has run out, or a bubble the overlay never reported on.
  List<OjoEffect> check(SuppressionReason? reason) {
    final now = clock.now();
    if (_state == OjoState.awaitingResponse &&
        !now.isBefore(_bubbleDeadline!)) {
      return overlayEvent(OverlayEvent.retracted);
    }
    if (_state != OjoState.snoozed || now.isBefore(_snoozeUntil!)) {
      return const [];
    }
    if (reason != null) {
      // D30: screen time is never queued; it waits, snoozed, for a free check.
      if (_current!.kind == ReminderKind.screenTime) return const [];
      final nudge = _current!;
      _current = null;
      return [_hold(nudge, reason, HoldCause.busyPhone)];
    }
    _state = OjoState.peeking;
    return [ShowBubble(_current!, retry: _retryNext)];
  }

  /// The phone was locked (or its screen-on time changed): a snoozed screen-time
  /// nudge belongs to a session that is over, so OJO forgets it (task B, D30).
  List<OjoEffect> endScreenSession() {
    final nudge = _current;
    if (_state != OjoState.snoozed || nudge?.kind != ReminderKind.screenTime) {
      return const [];
    }
    _current = null;
    _state = OjoState.idle;
    return [DropNudge(nudge!)];
  }

  /// Two custom reminders are only the same type if they are the same reminder (R5).
  static bool _sameType(OjoNudge a, OjoNudge b) =>
      a.kind == b.kind &&
      (a.kind != ReminderKind.custom || a.reminderId == b.reminderId);

  OjoEffect _snoozeCurrent() {
    _snoozeUntil = clock.now().add(_snooze);
    _state = OjoState.snoozed;
    return NudgeSnoozed(_current!, until: _snoozeUntil!);
  }

  /// Holds the nudge OJO was handling: passes through `suppressed` back to `idle`.
  OjoEffect _hold(OjoNudge nudge, SuppressionReason? reason, HoldCause cause) {
    _state = OjoState.idle;
    return _queueOrDrop(nudge, reason, cause);
  }

  /// Screen time only matters while you are on the phone, so it is never
  /// queued (D7); a chat is never held either (spec 014 AC1).
  static OjoEffect _queueOrDrop(
    OjoNudge nudge,
    SuppressionReason? reason,
    HoldCause cause,
  ) => nudge.kind == ReminderKind.screenTime || nudge.chat != null
      ? DropNudge(nudge)
      : HoldNudge(nudge, reason: reason, cause: cause);
}
