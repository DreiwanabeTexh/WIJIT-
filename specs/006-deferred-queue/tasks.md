# Tasks: Deferred queue and OJO's brain

**Tests**: mandatory (constitution I). Each implementation task follows its failing test, run and seen
failing for the right reason. One pair per commit.

## Phase 1: Setup

- [x] T001 Confirm `flutter test test/domain/` is green on `feat/006-deferred-queue`

## Phase 2: Queue rules (pure), US1/US2

- [x] T002 [US1] Failing tests in `test/domain/deferred_queue_rules_test.dart`: `heldExpiry` = held + interval for water/stretch/interval custom; due + 2 h for bedtime and timed custom; null for screen time; null when already past (FR-001, D7, D23)
- [x] T003 [US1] Implement `heldExpiry` in `lib/domain/deferred_queue_rules.dart`
- [x] T004 [US2] Failing tests: `pickResurface` picks water > stretch > bedtime > custom, newest within a kind, ignores entries queued at or before `queuedAfter`, returns null for an empty list (FR-004, D12, research R1, R5)
- [x] T005 [US2] Implement `pickResurface`

## Phase 3: The brain, US3 then US1/US2

- [x] T006 [US3] Add optional `instanceId` to `OjoNudge` in `lib/domain/ojo_state_machine.dart` (covered by the existing tests staying green)
- [x] T007 [US3] Failing tests in `test/domain/ojo_brain_test.dart`: water due and phone free → one bubble shown via the gate (text from the water day lines), instance `shown`; tap → `acted`; ignore twice (with snooze) → `retracted` (FR-006)
- [x] T008 [US3] Implement `OjoBrain` (start, tick, overlay events, effects) in `lib/domain/ojo_brain.dart`
- [x] T009 [US1] Failing tests: water due during a game → no bubble, queued with reason `game` and expiry, instance `suppressed`; first free tick → no bubble; second → welcome-back bubble (`happy`), entry resurfaced; busy in between resets the count (FR-001, FR-003, D25)
- [x] T010 [US1] Implement queueing and the free streak
- [x] T011 [US2] Failing tests: water, stretch, bedtime held → only water peeks; the others stay pending and do not peek on later ticks; an expired entry never peeks (FR-004, FR-005, D11)
- [x] T012 [US2] Implement resurfacing with `pickResurface` and `purgeExpired`
- [x] T013 [US3] Failing tests: stretch due while water is up waits in line, peeks after water is handled; overlay failure → waits, shown next tick; missed reminder → `dismissed`; orphan open instance → `dismissed` (FR-002, FR-006, D16, D17, D22, D24)
- [x] T014 [US3] Implement the waiting line, missed and orphan handling

## Phase 4: Polish

- [x] T015 Tick checkpoint 6 in `docs/roles/dev2-brain-scheduler.md` (separate commit)
- [x] T016 Update `docs/roles/dev2-guide.md` (D23–D25, queue scenarios); `dart format`; `tool\check.ps1` → `ALL CHECKS PASSED`; tick 006 in `ROADMAP.md`

## Dependencies

Phase 2 before Phase 3. In Phase 3, T006–T008 first (the brain must exist), then US1, US2, US3 extras.
