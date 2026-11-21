# ARCHITECTURE

## Layers
```
┌─────────────────────────── Flutter / Dart (~90%) ───────────────────────────┐
│ ui/        screens, widgets, view-models (MVVM)                              │
│ domain/    PURE DART: OJO FSM, scheduler, suppression policy, dialogue       │
│ data/      drift DB + repositories                                           │
│ platform/  ContextGate (abstract) ──► MethodChannelContextGate               │
└───────────────────────────────┬──────────────────────────────────────────────┘
                                │ MethodChannel "com.wijit/context_gate"
┌───────────────────────────────▼──────────────────────────────────────────────┐
│ Kotlin (~10%): reports facts only; overlay window flags                      │
└──────────────────────────────────────────────────────────────────────────────┘
```
**Principle:** native reports *facts*, Dart makes *decisions*. That keeps all logic testable on the JVM-free Dart VM.

## ContextGate contract (draft; finalise in spec 004)
Dart interface `ContextGate`:
| Method | Returns | Notes |
|---|---|---|
| `snapshot()` | `ContextSnapshot{ foregroundPackage, isGameLikely, isFullscreenLandscapeVideo, isInCall, isDnd }` | polled on a timer or on trigger, not continuously, to save battery |
| `hasOverlayPermission()` / `hasUsageAccess()` | `bool` | |
| `requestOverlayPermission()` / `requestUsageAccess()` | opens settings | progressive, after explanation screen |
| `showOverlay(OverlayRequest)` / `hideOverlay()` | | request = pose, text, action label, corner |

Tests use a `FakeContextGate` with scripted snapshots.

## OJO FSM (draft; finalise in spec 003)
States: `idle → peeking(request) → awaitingResponse → {acted | snoozed | retracted(timeout 8–12 s)} → idle`; `suppressed` is entered when `SuppressionPolicy` says busy and the nudge goes to the queue.
- Inputs: due reminder, ContextSnapshot, user tap, timer tick.
- All time comes from an injected `Clock`, so tests never sleep.

## Suppression policy
`soft` nudge is suppressed if any of: `isGameLikely`, `isFullscreenLandscapeVideo`, `isInCall`, `isDnd`, or foreground package ∈ user's Quiet Apps. `hard` reminders (alarms, meds, events) are **not** suppressed by the game gate. Whether they bypass DND is a spec-002 decision.

## Data model (draft; spec 001)
`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`. drift with in-memory DB for tests.

## UI hierarchy (course requirement)
See AGENTS.md "Required UI structure".

## Overlay mechanism
Decided: hybrid, a native overlay window hosting a short-lived second FlutterEngine. See `docs/adr/0001-overlay-mechanism.md`.
