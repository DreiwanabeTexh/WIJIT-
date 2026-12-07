# Contract: OJO domain API (for Dev 1's `backgroundMain` and specs 002/006)

All pure Dart in `lib/domain/`. Names may still change during implementation; the final names are
written back here.

```dart
// Checkpoint 2
SuppressionReason? suppressionReason({
  required ContextSnapshot snapshot,
  required ReminderPriority priority,
  required Set<String> quietApps,
}); // null = show

// Checkpoint 3
class OjoStateMachine {
  OjoStateMachine({required Clock clock, required int retractSeconds,
      required int snoozeMinutes});
  OjoState get state;
  List<OjoEffect> nudgeDue(OjoNudge nudge, SuppressionReason? reason);
  List<OjoEffect> overlayShown();
  List<OjoEffect> overlayFailed();
  List<OjoEffect> overlayEvent(OverlayEvent event); // actionTapped | retracted
  List<OjoEffect> check(SuppressionReason? reason); // reason = policy answer right now
}

// Checkpoint 4
class OjoDialogue {
  OjoDialogue(Random random);
  OverlayRequest bubbleFor(OjoNudge nudge, DateTime now, OverlayCorner corner);
}
```

**How the caller drives it:** on a due nudge, read `gate.snapshot()` and Quiet Apps, call
`suppressionReason`, then `nudgeDue`. Perform each effect: `ShowBubble(nudge)` → `dialogue.bubbleFor(nudge, clock.now(), corner)` → `gate.showOverlay`, then
`overlayShown()` (or `overlayFailed()` if it throws); forward `gate.overlayEvents` to
`overlayEvent`; call `check` from a timer (D10: 60 s while something is snoozed or queued).
