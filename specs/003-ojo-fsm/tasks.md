# Tasks: OJO state machine, suppression policy and dialogue

**Input**: Design documents from `specs/003-ojo-fsm/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ojo-domain-api.md

**Tests**: mandatory (constitution I). Every implementation task is preceded by the test task that
must be written, run, and seen **failing for the right reason** first. One task per commit.

**Format**: `[ID] [P?] [Story] Description`. [P] = can run in parallel (different files, no
dependency on an unfinished task).

## Phase 1: Setup

- [ ] T001 Confirm the baseline: `flutter test test/domain/` and `dart analyze lib/domain` pass on `feat/003-ojo-fsm` before any change (no files changed)

## Phase 2: Foundational

None: `Clock`/`FakeClock` (`lib/domain/clock.dart`), `ContextSnapshot`, `OverlayEvent`, `OverlayRequest`
and Dev 3's enums already exist.

---

## Phase 3: User Story 1 — OJO stays quiet while I am busy (P1) · checkpoint 2 🎯 MVP

**Goal**: one pure function deciding show vs hold-with-reason (FR-001..005).
**Independent test**: `flutter test test/domain/suppression_policy_test.dart`.

- [ ] T002 [US1] Write the failing table test in `test/domain/suppression_policy_test.dart`: each busy fact alone (game, fullscreen video, call, DND) holds a soft nudge with the matching `SuppressionReason`; all facts `false` shows (US1 scenarios 1, 2, 4)
- [ ] T003 [US1] Implement `suppressionReason({snapshot, priority, quietApps})` in `lib/domain/suppression_policy.dart` to pass T002
- [ ] T004 [US1] Add failing cases to `test/domain/suppression_policy_test.dart`: foreground app in Quiet Apps holds with `quietApp`; not in list or empty list shows (US1 scenario 3, D4)
- [ ] T005 [US1] Extend `lib/domain/suppression_policy.dart` to pass T004
- [ ] T006 [US1] Add failing cases to `test/domain/suppression_policy_test.dart` for unknown facts (D3): null game/video shows, null call/DND holds with `call`/`dnd`, null foreground package never matches Quiet Apps, `ContextSnapshot.unavailable()` holds with `call` (US1 scenarios 5–7)
- [ ] T007 [US1] Extend `lib/domain/suppression_policy.dart` to pass T006
- [ ] T008 [US1] Add failing cases to `test/domain/suppression_policy_test.dart`: hard priority always shows even with every fact busy (FR-004, D9); several busy facts give the reason in the order call, DND, game, fullscreen video, quiet app (FR-005)
- [ ] T009 [US1] Extend `lib/domain/suppression_policy.dart` to pass T008
- [ ] T010 [US1] Tick checkpoint 2 in `docs/roles/dev2-brain-scheduler.md` (separate `docs(003): tick …` commit)

**Checkpoint**: US1 complete; checkpoint 2 "Done when" met.

---

## Phase 4: User Story 2 — OJO peeks and reacts (P1) · checkpoint 3

**Goal**: the state machine of `data-model.md` (OjoState, inputs → transitions, effects), with no
I/O and no real waiting (FR-006..013, FR-019).
**Independent test**: `flutter test test/domain/ojo_state_machine_test.dart` with `FakeClock`.

- [ ] T011 [US2] Write failing tests in `test/domain/ojo_state_machine_test.dart`: starts `idle`; `nudgeDue` with reason null → `peeking` + `ShowBubble`; `overlayShown` → `awaitingResponse` (US2 scenario 1)
- [ ] T012 [US2] Create `OjoState`, `OjoNudge` (data-model.md OjoNudge.reminderId, .kind, .title, .welcomeBack), the effect types and `OjoStateMachine` in `lib/domain/ojo_state_machine.dart` to pass T011
- [ ] T013 [US2] Add failing tests: `nudgeDue` with a reason → `HoldNudge(reason, busyPhone)` and back to `idle`; screen time → `DropNudge` instead (US2 scenario 2, D7, FR-013)
- [ ] T014 [US2] Extend `lib/domain/ojo_state_machine.dart` to pass T013
- [ ] T015 [US2] Add failing tests: tap on water/stretch/custom → `NudgeActed` → `idle`; tap on bedtime/screen time → `snoozed` + `NudgeSnoozed(until = now + snoozeMinutes)` (US2 scenarios 3–4, D13)
- [ ] T016 [US2] Extend `lib/domain/ojo_state_machine.dart` to pass T015
- [ ] T017 [US2] Add failing tests: first `retracted` → `snoozed`; after the snooze, `check(null)` re-peeks; second `retracted` → `NudgeRetracted` → `idle`; a tap-snoozed nudge ignored on its re-peek still gets its one retry; `check` before `snoozeUntil` does nothing (US2 scenarios 5–7, D14)
- [ ] T018 [US2] Extend `lib/domain/ojo_state_machine.dart` to pass T017
- [ ] T019 [US2] Add failing tests: `check(reason)` after the snooze with a reason → `HoldNudge` → `idle`; `overlayFailed` → `HoldNudge(cause: overlayUnavailable)` → `idle` (US2 scenarios 7–8, D16)
- [ ] T020 [US2] Extend `lib/domain/ojo_state_machine.dart` to pass T019
- [ ] T021 [US2] Add failing tests: no event by `retractSeconds + 5 s` → `check` treats it as retracted, using `FakeClock.advance` only (FR-011, SC-003); late or duplicate events when not awaiting are ignored
- [ ] T022 [US2] Extend `lib/domain/ojo_state_machine.dart` to pass T021
- [ ] T023 [US2] Add failing tests for D17: while peeking/awaiting/snoozed, a due nudge of the same kind → `DropNudge`, a different kind → `HoldNudge(cause: ojoBusy)`; two different custom reminders count as different (research R5); the current nudge is unaffected (FR-019)
- [ ] T024 [US2] Extend `lib/domain/ojo_state_machine.dart` to pass T023
- [ ] T025 [US2] Tick checkpoint 3 in `docs/roles/dev2-brain-scheduler.md` (separate commit)

**Checkpoint**: US2 complete; checkpoint 3 "Done when" met (peek, snooze, act, 8–12 s retract, no sleeping).

---

## Phase 5: User Story 3 — cheerful buddy, softer at night (P2) · checkpoint 4

**Goal**: `OjoDialogue.bubbleFor` (FR-014..018), lines written with Dev 2.
**Independent test**: `flutter test test/domain/ojo_dialogue_test.dart` with `Random(seed)`.

- [ ] T026 [US3] With Dev 2, write the line pools (2–3 day lines per soft kind, calm night lines, welcome-back lines) and record the choice in `docs/roles/dev2-notes.md`
- [ ] T027 [US3] Write failing tests in `test/domain/ojo_dialogue_test.dart`: every soft kind returns a non-empty line from its pool by day and at night; custom returns its title (US3 scenarios 1, 7)
- [ ] T028 [US3] Implement `OjoDialogue` with the pools in `lib/domain/ojo_dialogue.dart` to pass T027
- [ ] T029 [US3] Add failing tests: same seed → same lines; never the same line twice in a row for one kind (US3 scenarios 2–3, FR-015)
- [ ] T030 [US3] Extend `lib/domain/ojo_dialogue.dart` to pass T029
- [ ] T031 [US3] Add failing tests: pose `peek` by day, `sleepy` for bedtime and from 21:00 until before 06:00 (20:59 day, 21:00 night, 05:59 night, 06:00 day), `happy` for welcome back; every pose used is in `ojoPoses`; button label "done" vs "In a bit" per kind; corner passed through (US3 scenarios 4–6, D5, D13, D15, D18)
- [ ] T032 [US3] Extend `lib/domain/ojo_dialogue.dart` to pass T031
- [ ] T033 [US3] Tick checkpoint 4 in `docs/roles/dev2-brain-scheduler.md` (separate commit)

---

## Phase 6: Polish

- [ ] T034 Update `specs/003-ojo-fsm/contracts/ojo-domain-api.md` with the final names; mark the ARCHITECTURE draft as superseded in a note for Dev 1 (Dev 2 does not edit `docs/ARCHITECTURE.md`)
- [ ] T035 `dart format lib/domain test/domain`; run `tool\check.ps1` until `ALL CHECKS PASSED`; tick 003 in `ROADMAP.md`

## Dependencies

- US1 (T002–T010) needs nothing. US2 (T011–T025) does not need US1 or US3: it takes the policy answer
  as an argument and emits `ShowBubble(nudge)`. US3 (T026–T033) needs nothing in code, but T026 needs
  Dev 2.
- Order chosen to match the checkpoints: US1 → US2 → US3 → Polish.

## Parallel opportunities

- US1, US2 and US3 touch different files and could be built in parallel, but they are done in
  checkpoint order so Dev 2 can review each one.
- T026 (writing lines with Dev 2) can happen any time before T027.

## Implementation strategy

MVP = US1 (the suppression policy): it alone proves "no soft nudge during a game" at the rule level.
Then US2, then US3. Stop after each checkpoint for Dev 2's review.
