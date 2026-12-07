# Implementation Plan: OJO state machine, suppression policy and dialogue

**Branch**: `feat/003-ojo-fsm` | **Date**: 2026-12-07 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/003-ojo-fsm/spec.md`

## Summary

Three small pure-Dart pieces in `lib/domain/`, built in this order, one checkpoint each:

1. **Suppression policy** (checkpoint 2): one function. It takes the phone facts, the reminder's
   priority and the Quiet Apps names, and returns `null` (show) or the `SuppressionReason` to hold it.
2. **OJO state machine** (checkpoint 3): a class that holds OJO's state for the nudge it is handling.
   Each input (nudge due, overlay shown or failed, tap, retract, clock check) returns a list of
   *effects* (show this bubble, hold this nudge, drop it, mark it acted, …). It does no I/O itself,
   so it is tested with `FakeClock` only. Whoever runs it (the `OjoBrain` from spec 002/006, wired in by
   Dev 1) performs the effects with `ContextGate` and the repositories.
3. **Dialogue** (checkpoint 4): picks the line, pose and button label from per-kind pools, using an
   injected seedable `Random` and the night window (21:00–06:00).

## Technical Context

**Language/Version**: Dart 3.12 / Flutter 3.44 (only plain Dart is used in `lib/domain/`)

**Primary Dependencies**: none new. `dart:math` `Random` (core library) for the seedable pick.
Reused: `ContextSnapshot`, `OverlayRequest`, `OverlayCorner`, `OverlayEvent`, `FakeContextGate`
(Dev 1, `lib/platform/`); `ReminderKind`, `ReminderPriority`, `SuppressionReason` (Dev 3,
`lib/data/models/`); `Clock`, `FakeClock` (`lib/domain/clock.dart`). All are pure Dart.

**Storage**: N/A (the state machine reports what to hold; spec 006 stores it)

**Testing**: `flutter test test/domain/` (plain Dart tests, no widgets, no device)

**Target Platform**: Android app; this code runs on the plain Dart VM in tests

**Project Type**: mobile-app; this feature is a pure library inside it

**Performance Goals**: the whole spec-003 suite runs in under 5 s (SC-002)

**Constraints**: no Flutter or platform imports in `lib/domain/`; time only from `Clock`; no real
waiting in tests; no network; no randomness that is not injected

**Scale/Scope**: about 4 source files and 4 test files

## Constitution Check

| Rule | Status |
|---|---|
| I. Test-first | Pass: every task in `tasks.md` names its failing test, written and seen failing first |
| II. Pure domain core | Pass: only pure-Dart imports (`lib/platform/` contracts and `lib/data/models/` are plain Dart); `Clock` and `Random` injected |
| III. Thin native bridge | Pass: no native code; all decisions are in Dart |
| IV. Local and private | Pass: foreground package is compared in memory and never stored by this spec |
| V. Non-intrusive by construction | Pass: one bubble at a time (FR-007); a safety timeout guarantees every bubble ends (FR-011); soft nudges held when busy |
| VI. Progressive permissions | N/A: no permission is requested |
| VII. Simplicity and reuse | Pass: no new dependency; existing enums and contracts reused |
| VIII. Course requirements | N/A: no UI |

Re-checked after the design below: still all pass.

## Project Structure

### Documentation (this feature)

```text
specs/003-ojo-fsm/
├── spec.md
├── plan.md              # this file
├── research.md          # design choices and why
├── data-model.md        # states, inputs, effects, line pools
├── quickstart.md        # how to run and check it
├── contracts/
│   └── ojo-domain-api.md  # what Dev 1 calls from backgroundMain
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks
```

### Source Code (repository root)

```text
lib/domain/
├── clock.dart                 # exists
├── suppression_policy.dart    # checkpoint 2
├── ojo_state_machine.dart     # checkpoint 3 (states, inputs, effects)
└── ojo_dialogue.dart          # checkpoint 4 (line pools, night window, pose, button)

test/domain/
├── clock_test.dart            # exists
├── suppression_policy_test.dart
├── ojo_state_machine_test.dart
└── ojo_dialogue_test.dart
```

**Structure Decision**: one file per checkpoint in `lib/domain/`, each mirrored by one test file,
so each checkpoint can be reviewed and explained on its own.

## Complexity Tracking

None: no constitution rule is broken.
