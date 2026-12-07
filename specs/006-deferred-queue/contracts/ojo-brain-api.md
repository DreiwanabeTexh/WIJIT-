# Contract: OjoBrain (for Dev 1's `backgroundMain`)

```dart
// lib/domain/ojo_brain.dart
class OjoBrain {
  OjoBrain({
    required ContextGate gate,
    required ReminderRepository reminders,
    required DeferredQueueRepository queue,
    required QuietAppsRepository quietApps,
    required SettingsRepository settings,
    required Clock clock,
    Random? random, // seed it in tests
  });

  /// Reads settings and starts listening to gate.overlayEvents. Call once.
  Future<void> start();

  /// Call on a timer, every 30-60 s, while background mode is on.
  Future<void> tick();

  /// Stops listening to overlay events.
  Future<void> dispose();
}
```

**Wiring (Dev 1):** in `backgroundMain`, after `openAppData()`, build the brain with the data's
repositories, `SystemClock()` and the method-channel gate, `await brain.start()`, then call
`brain.tick()` from a periodic `Timer` (suggested 30 s, so the welcome-back nudge, which needs two free
checks, arrives within about a minute). This replaces `DemoNudger`.

```dart
// lib/domain/deferred_queue_rules.dart
DateTime? heldExpiry({required Reminder reminder, required DateTime scheduledFor,
    required DateTime heldAt}); // null = do not queue (already stale, or screen time)
DeferredNudge? pickResurface(List<DeferredNudge> pending,
    Map<int, ReminderKind> kindOf, {DateTime? queuedAfter});
```
