# Implementation Plan: Deferred queue and OJO's brain

**Branch**: `feat/006-deferred-queue` | **Date**: 2026-12-08 | **Spec**: [spec.md](spec.md)

## Summary

Two files in `lib/domain/`:

1. `deferred_queue_rules.dart`: two pure functions: `heldExpiry` (D7, D23) and `pickResurface`
   (D8, D11, D12).
2. `ojo_brain.dart`: `OjoBrain`, the only class with I/O. `tick()` reads the facts once, runs the state
   machine's check, offers the waiting line, asks the scheduler about each reminder, and resurfaces one
   held nudge after two free checks. It performs every state-machine effect against the gate and the
   repositories, and listens to `gate.overlayEvents`.

`OjoNudge` (spec 003) gains an optional `instanceId` so effects can update the right instance.

## Technical Context

**Language/Version**: Dart 3.12 (plain Dart in `lib/domain/`)
**Primary Dependencies**: none new. Reuses `ContextGate`/`FakeContextGate`, `OverlayEvent` (Dev 1);
repositories, models and `WijitData.inMemory()` (Dev 3); spec 002/003 code; `Clock`/`FakeClock`;
`dart:async` and `dart:math` (core).
**Storage**: Dev 3's `deferred_queue` and `reminder_instances`, through the repository interfaces only
**Testing**: `flutter test test/domain/` with fakes and `FakeClock`
**Constraints**: no Flutter or platform imports; no real timers in the domain (Dev 1 owns the timer)
**Scale/Scope**: 2 source files, 2 test files

## Constitution Check

| Rule | Status |
|---|---|
| I. Test-first | Pass: each task in `tasks.md` names its failing test |
| II. Pure domain core | Pass: only pure-Dart contracts and interfaces imported; Clock and Random injected |
| III. Thin native bridge | Pass: no native code; decisions in Dart |
| IV. Local and private | Pass: foreground package only compared in memory; queue rows hold the reason, not the app |
| V. Non-intrusive | Pass: one bubble at a time; zero soft bubbles while busy; one welcome-back per free period |
| VI–VIII | N/A |

## Project Structure

```text
lib/domain/deferred_queue_rules.dart   test/domain/deferred_queue_rules_test.dart
lib/domain/ojo_brain.dart              test/domain/ojo_brain_test.dart
```

## Complexity Tracking

None.
