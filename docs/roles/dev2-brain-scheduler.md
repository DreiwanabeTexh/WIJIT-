# Dev 2: Brain + Scheduler (low-AI role)

**Assigned to:** ____________ 

## What this role is
Dev 2 builds OJO's decision-making in plain Dart, with no Android code: the state machine, the dialogue, the suppression rules, the deferred queue, and the scheduler that decides when a reminder is due and whether it is soft or hard. Dev 2 owns the Milestone 2 goal: **no soft nudges during a game**.

**Problem to solve:** decide when OJO speaks and when it stays quiet.

## Specs owned
**003** OJO FSM + dialogue, suppression policy, **006** deferred queue, **002** reminder scheduler, and the Patrol test for Milestone 2.

## Folders
- You own: `lib/domain/` (fsm, suppression, dialogue, queue, scheduler) and the matching `test/domain/`.
- No Flutter or platform imports in `lib/domain/`. All time comes from the injected `Clock`.
- Do not edit `android/`, `lib/platform/` (Dev 1), `lib/data/` (Dev 3), `lib/ui/` (Assets).

## Contracts
- You provide: the OJO state list and pose keys (Assets 2 and Dev 1 use them), and the FSM input/output types.
- You use: `ContextSnapshot` and `FakeContextGate` from Dev 1, and the repository interfaces from Dev 3 (needed for checkpoints 5 and 6).

## AI instructions (this role is low-AI on purpose)
The goal of this role is that Dev 2 understands and writes the logic personally.
- **Checkpoint 1: AI is allowed freely** to help learn state machines and plan the state diagram.
- **From checkpoint 2 on, the AI agent must NOT write implementation code or test code for Dev 2.** It may only: explain a concept, ask guiding questions, review code Dev 2 already wrote, point out bugs, and suggest edge cases to test. If asked to write the code, it should refuse and give a hint instead.
- Dev 2 writes the failing test first, then the minimum code, then refactors.
- After each checkpoint, Dev 2 adds a short note (5 lines) to `docs/roles/dev2-notes.md`: what was built, why, and one thing learned. Dev 2 must be able to explain every file at the defense.
- Read `AGENTS.md` and `docs/ARCHITECTURE.md` (FSM and Suppression policy sections) first.
- The app has no runtime AI or LLM. OJO's "brain" is deterministic rules.

## First step (do this before coding each spec)
Spec writing is allowed with AI (it is not code). Run these in order as you reach each checkpoint:
```
/speckit-specify Spec 003: OJO finite state machine and dialogue selection in pure Dart. States idle, peeking, awaitingResponse, acted, snoozed, retracted (8 to 12 s timeout), suppressed. All time from the injected Clock. Use feature number 003 and short name ojo-fsm. Source: docs/ARCHITECTURE.md (OJO FSM, Suppression policy).
```
```
/speckit-specify Spec 002: reminder scheduler deciding when a reminder is due and whether it is soft or hard, including whether hard reminders bypass Do Not Disturb. Use feature number 002 and short name reminder-scheduler. Depends on 001.
```
```
/speckit-specify Spec 006: deferred queue. Soft nudges suppressed during game, fullscreen video, call or DND are queued and resurface later. Use feature number 006 and short name deferred-queue. Depends on 001, 002, 004.
```
**Spec numbers must match `ROADMAP.md`.** Spec Kit auto-numbers specs, and parallel branches would all become `001`. Always tell it the number explicitly (for example "use feature number 004 and short name context-gate"; the script supports `-Number`).

## Checkpoints
- [ ] **1. State diagram.** List OJO's states, inputs and transitions (start from the draft in `docs/ARCHITECTURE.md`). Agree the pose list with Assets 2. *Done when:* the diagram is in `docs/` and Assets 2 has the pose keys.
- [ ] **2. Suppression policy, tests first.** A pure function from `ContextSnapshot` + reminder kind to allow/suppress. Soft nudges are suppressed for game, fullscreen video, call, DND or a Quiet App. Hard reminders are not suppressed by the game gate. *Done when:* a test table covers every case and passes.
- [ ] **3. OJO state machine.** Implement the FSM using `FakeClock`. *Done when:* tests cover peek, snooze, act and the 8 to 12 s retract with no real sleeping.
- [ ] **4. Dialogue selection.** Pick a short line by reminder type and state. *Done when:* tests prove a line is chosen for every reminder type.
- [ ] **5. Reminder scheduler.** Decide when a reminder is due and whether it is soft or hard (needs Dev 3's repository interface). Decide whether hard reminders bypass Do Not Disturb and record it in the spec. *Done when:* tests cover due, not due, soft and hard.
- [ ] **6. Deferred queue.** Suppressed soft nudges are queued and resurface later. *Done when:* tests show a nudge suppressed during a game appears after the game ends.
- [ ] **7. Milestone 2 exit.** A Patrol test (and a manual check) proving zero soft nudges during a game session, with the queue showing them afterwards. *Done when:* the test passes and `ROADMAP.md` Milestone 2 is ticked.

## Hand-offs
- To Assets 2 and Dev 1: the state list and pose keys (checkpoint 1).
- To Dev 1: FSM input/output types so the overlay knows what to show.
- From Dev 1: `ContextSnapshot` and `FakeContextGate`. From Dev 3: repository interfaces.
