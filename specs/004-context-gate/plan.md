# Implementation Plan: Context Gate

**Branch**: `feat/004-context-gate` | **Date**: 2026-11-21 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/004-context-gate/spec.md`

## Summary

A small Dart contract (`ContextGate`, `ContextSnapshot`, `OverlayRequest`) that the rest of the app and Dev 2's pure-Dart logic depend on, a `FakeContextGate` for tests, a `MethodChannelContextGate` that talks to Kotlin over `com.wijit/context_gate`, and a thin Kotlin handler that reports facts only. Unknown facts are reported as unavailable (`null`), never as "not busy". Overlay show/hide are in the contract, but the real overlay is spec 005 (the Kotlin handler answers "not implemented" until then).

## Technical Context

**Language/Version**: Dart 3.12 / Flutter 3.44; Kotlin (Android)

**Primary Dependencies**: none new in the app. Kotlin side uses Android framework APIs only. One test-only dependency added for Kotlin unit tests: `junit:junit:4.13.2` (needed so `./gradlew test` can check the game-detection logic; CONTRIBUTING.md requires native unit tests to run there).

**Storage**: N/A (foreground-app data is in memory only, constitution IV)

**Testing**: `flutter test` (Dart contract, fake, channel client with a mocked channel); `./gradlew test` (Kotlin pure logic); manual device check via a probe screen

**Target Platform**: Android (tested on a physical Android 15 phone)

**Project Type**: mobile-app (Flutter + native bridge)

**Performance Goals**: a snapshot answers in well under 1 s on the test phone

**Constraints**: on-demand reads only (no timers or polling); works with no visible Activity; no network; no persistence of foreground-app data

**Scale/Scope**: 7 contract methods, 1 channel, about 6 Dart files and 2 Kotlin files

## Constitution Check

| Rule | Status |
|---|---|
| I. Test-first | Pass: every task names its failing test first (see tasks.md) |
| II. Pure domain core | Pass: contract, snapshot, request and fake are pure Dart (no Flutter imports) so `lib/domain/` can import them. Only `method_channel_context_gate.dart` imports `flutter/services.dart` |
| III. Thin native bridge | Pass: Kotlin reports facts only; no suppression logic; the game heuristic is a fact (`isGameLikely`) |
| IV. Local and private | Pass: no network, nothing persisted, foreground app kept in memory only |
| V. Non-intrusive overlay | Out of scope here (spec 005); contract carries corner only |
| VI. Progressive permissions | Pass: the gate never requests on its own; request methods only open settings when the app calls them |
| VII. Simplicity and reuse | Pass: Android framework APIs only; one test-only Gradle dependency, justified above |
| VIII. Course widgets | Not touched |

Post-design re-check: still passes.

## Project Structure

### Documentation (this feature)

```text
specs/004-context-gate/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/context-gate-channel.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/platform/
├── context_snapshot.dart              # pure Dart
├── overlay_request.dart               # pure Dart (+ OverlayCorner)
├── context_gate.dart                  # pure Dart abstract interface
├── fake_context_gate.dart             # pure Dart test double
└── method_channel_context_gate.dart   # imports flutter/services only here

test/platform/
├── context_snapshot_test.dart
├── overlay_request_test.dart
├── fake_context_gate_test.dart
└── method_channel_context_gate_test.dart

android/app/src/main/kotlin/com/wijit/wijit/contextgate/
├── GameDetector.kt                    # pure logic, unit tested
└── ContextGateHandler.kt              # reads Android facts, answers the channel
android/app/src/test/kotlin/com/wijit/wijit/contextgate/GameDetectorTest.kt

tool/context_gate_probe.dart           # dev-only: `flutter run -t` screen that prints snapshots
```

**Structure Decision**: follows the CONTRIBUTING.md folder map (`lib/platform/` for the Dart interface and channel client, thin Kotlin under `android/`). The probe lives in `tool/`, outside `lib/`, so it never ships.

## Complexity Tracking

No constitution violations.
