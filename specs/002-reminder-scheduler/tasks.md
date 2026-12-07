# Tasks: Reminder scheduler (soft nudges)

**Input**: `specs/002-reminder-scheduler/` (spec, plan, research, data-model, contracts)

**Tests**: mandatory (constitution I). Each implementation task follows a test task that was run and
seen failing for the right reason. One task pair per commit. All tests go in
`test/domain/reminder_scheduler_test.dart`, all code in `lib/domain/reminder_scheduler.dart`.

## Phase 1: Setup

- [ ] T001 Confirm `flutter test test/domain/` is green on `feat/002-reminder-scheduler`

## Phase 2: User Story 5 — soft only (P1)

- [ ] T002 [US5] Failing tests: hard priority, disabled, and screen-time reminders are always `NotDue` (FR-002)
- [ ] T003 [US5] Create `ScheduleDecision` (data-model.md) and `decideSchedule` in `lib/domain/reminder_scheduler.dart` to pass T002

## Phase 3: User Story 1 — interval rhythm (P1) 🎯 MVP

- [ ] T004 [US1] Failing tests: no instance → due at createdAt + interval; handled at 10:20 → not due 11:19, due 11:20; open instance (pending, shown, snoozed) → `NotDue`; retracted/suppressed/dismissed count as handled; `updatedAt` used when `actedAt` is null (FR-003, FR-004, research R2)
- [ ] T005 [US1] Implement interval due logic to pass T004

## Phase 4: User Story 2 — timed schedules (P1)

- [ ] T006 [US2] Failing tests: daily 23:00 (22:59 not due, 23:00 due today); weekly Mon/Wed 08:00 (Tue not due, Wed due); one-off due at its time, never after an instance exists (FR-005, FR-006)
- [ ] T007 [US2] Implement timed due logic to pass T006

## Phase 5: User Story 4 — missed nudges (P2)

- [ ] T008 [US4] Failing tests: bedtime due 23:00 → at 00:30 `Due`, at 01:00 `Missed`; water due 11:00 → at 12:00 `Missed`; a daily reminder offline for 3 days judges only the latest occurrence (FR-008, research R3)
- [ ] T009 [US4] Implement expiry to pass T008

## Phase 6: User Story 3 — bedtime pause (P2)

- [ ] T010 [US3] Failing tests: bedtime 23:00, water due 23:30 → not due at 23:30, due at 06:00 scheduled 06:00; due exactly 23:00 is paused, exactly 06:00 is not; bedtime 01:00 pauses 01:00–06:00 only; null bedtime → no pause; bedtime and timed custom reminders are not paused (FR-007, research R4)
- [ ] T011 [US3] Implement the pause window to pass T010

## Phase 7: Polish

- [ ] T012 Tick checkpoint 5 in `docs/roles/dev2-brain-scheduler.md` (separate commit)
- [ ] T013 Update `docs/roles/dev2-guide.md` with D20–D22 and scheduler scenarios; `dart format`; `tool\check.ps1` → `ALL CHECKS PASSED`; tick 002 in `ROADMAP.md`

## Dependencies

T002–T003 create the file; then US1, US2, US4, US3 in order (US4 and US3 build on the due times from
US1/US2). All tasks touch the same two files, so nothing runs in parallel.
