# Contract: OJO domain API (for Dev 1's `backgroundMain` and specs 002/006)

Final names, as built. All pure Dart in `lib/domain/`.

```dart
// lib/domain/suppression_policy.dart (checkpoint 2)
SuppressionReason? suppressionReason({
  required ContextSnapshot snapshot,
  required ReminderPriority priority,
  required Set<String> quietApps,
}); // null = show

// lib/domain/ojo_state_machine.dart (checkpoint 3)
class OjoNudge { reminderId, kind, title, welcomeBack }
enum OjoState { idle, peeking, awaitingResponse, acted, snoozed, retracted, suppressed }
bool tapMeansDone(ReminderKind kind); // D13: "On it!" (acted) vs "In a bit" (snooze)

class OjoStateMachine {
  OjoStateMachine({required Clock clock, required int retractSeconds,
      required int snoozeMinutes});
  OjoState get state;
  List<OjoEffect> nudgeDue(OjoNudge nudge, SuppressionReason? reason);
  List<OjoEffect> overlayShown();
  List<OjoEffect> overlayFailed();
  List<OjoEffect> overlayEvent(OverlayEvent event); // actionTapped | retracted
  List<OjoEffect> check(SuppressionReason? reason);  // reason = policy answer right now
}

// Effects (sealed class OjoEffect, each has .nudge)
ShowBubble          // build the bubble with OjoDialogue and show it
HoldNudge           // .reason (SuppressionReason?), .cause (HoldCause: busyPhone | overlayUnavailable | ojoBusy)
DropNudge           // forget it
NudgeActed          // user tapped "On it!"
NudgeSnoozed        // .until: call check() after this time
NudgeRetracted      // ignored twice, gave up

// lib/domain/ojo_dialogue.dart (checkpoint 4)
class OjoDialogue {
  OjoDialogue(Random random);
  static bool isNight(DateTime t); // 21:00 up to 06:00
  OverlayRequest bubbleFor(OjoNudge nudge, DateTime now, OverlayCorner corner);
}
```

## How the caller drives it

1. A soft nudge is due: read `gate.snapshot()` and `quietApps.getPackageNames()`, call
   `suppressionReason(...)`, then `machine.nudgeDue(nudge, reason)`.
2. Perform each effect:
   - `ShowBubble` → `gate.showOverlay(dialogue.bubbleFor(nudge, clock.now(), settings.overlayCorner))`,
     then `machine.overlayShown()`; if `showOverlay` throws, `machine.overlayFailed()` instead.
   - `HoldNudge` → store it in the deferred queue (spec 006 decides how, including the causes that have
     no `SuppressionReason`).
   - `NudgeActed` / `NudgeSnoozed` / `NudgeRetracted` → update the reminder instance status.
   - `DropNudge` → nothing.
3. Forward every `gate.overlayEvents` event to `machine.overlayEvent(event)` and perform its effects.
4. While the machine is `awaitingResponse` or `snoozed`, call `machine.check(reason)` from a timer (at
   least every 60 s, D10; sooner after a bubble for the safety timeout), with a fresh policy answer.

**Note for Dev 1:** the "OJO FSM" and "Suppression policy" draft sections in `docs/ARCHITECTURE.md` are
superseded by `docs/roles/dev2-state-diagram.md` and this contract. Dev 2 does not edit
`ARCHITECTURE.md`; please link it when convenient.
