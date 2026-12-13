# Dev 2: Ideator + Brain + Scheduler

**Assigned to:** Dev 2

> **Start with [`dev2-next-steps.md`](dev2-next-steps.md):** what is already built for you (facts, data, hard alarms), the decisions that are yours, and the prompt for your AI. **How to commit and push:** [`dev2-git-guide.md`](dev2-git-guide.md).

## What this role is
Dev 2 is the team's **ideator** and builds OJO's brain. The role mixes Dev 2's own ideas with AI help: Dev 2 decides how OJO should think, feel and behave (personality, dialogue tone, when and why OJO speaks, what counts as a soft nudge or a hard reminder), then turns those ideas into logic, using AI as much as is useful to brainstorm, draft and build.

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

## AI instructions (AI is fully allowed; the ideas and decisions are Dev 2's)
There is no limit on AI use in this role. The split is: **Dev 2 owns the ideas and decisions; the AI helps explore options and build.**
- The AI may brainstorm, propose alternatives, draft specs, write tests and code, and review. When a choice shapes OJO's behaviour (a rule, a dialogue style, an edge case), the AI should present options and let Dev 2 choose, then record the choice.
- Test first as for every role: the failing test, then the minimum code, then refactor.
- Keep a short **decision log** in `docs/roles/dev2-notes.md`: after each checkpoint, a few lines on the idea or decision, the options considered, and why this one. Dev 2 reviews everything the AI wrote and must be able to explain every file at the final defense.
- Read `CONTRIBUTING.md` and `docs/ARCHITECTURE.md` (FSM and Suppression policy sections) first.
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
- [x] **1. Ideas + state diagram.** Start with an idea pass: OJO's personality, the tone of its lines, the kinds of reminders and what makes each soft or hard. Then list OJO's states, inputs and transitions (start from the draft in `docs/ARCHITECTURE.md`). Agree the pose list with Assets 2. *Done when:* the diagram is in `docs/` and Assets 2 has the pose keys.
- [x] **2. Suppression policy, tests first.** A pure function from `ContextSnapshot` + reminder kind to allow/suppress. Soft nudges are suppressed for game, fullscreen video, call, DND or a Quiet App. Hard reminders are not suppressed by the game gate. *Done when:* a test table covers every case and passes.
- [x] **3. OJO state machine.** Implement the FSM using `FakeClock`. *Done when:* tests cover peek, snooze, act and the 8 to 12 s retract with no real sleeping.
- [x] **4. Dialogue selection.** Pick a short line by reminder type and state. *Done when:* tests prove a line is chosen for every reminder type.
- [x] **5. Reminder scheduler.** Decide when a reminder is due and whether it is soft or hard (needs Dev 3's repository interface). Decide whether hard reminders bypass Do Not Disturb and record it in the spec. *Done when:* tests cover due, not due, soft and hard.
- [x] **6. Deferred queue.** Suppressed soft nudges are queued and resurface later. *Done when:* tests show a nudge suppressed during a game appears after the game ends.
- [x] **7. Milestone 2 exit.** A Patrol test (and a manual check) proving zero soft nudges during a game session, with the queue showing them afterwards. *Done when:* the test passes and `ROADMAP.md` Milestone 2 is ticked.

## Hand-offs
- To Assets 2 and Dev 1: the state list and pose keys (checkpoint 1).
- To Dev 1: FSM input/output types so the overlay knows what to show.
- From Dev 1: `ContextSnapshot` and `FakeContextGate`. From Dev 3: repository interfaces.

## Design note from Dev 1: showing queued nudges after a game ends (a suggestion, you decide)
The context gate reads the phone's state only when asked (no background polling, by design, to save battery). So "show the held nudges once the game ends" needs a trigger, and that trigger is plain Dart in the background engine (`backgroundMain`, spec 011); no new native code is needed.

Suggested approach: while the deferred queue is **non-empty**, a Dart timer asks `gate.snapshot()` every 30 to 60 seconds and runs your suppression policy; when the policy says the phone is free, show the next held nudge (one at a time; the next one after the bubble's `retracted` or `actionTapped` event). When the queue is empty, no timer runs, so there is no battery cost for the normal case. Also check once when the app opens. Things to decide and record in your notes: the check interval, whether to bunch several held nudges into one, how long a held nudge stays worth showing (the queue has `purgeExpired`), and what a `null` (unavailable) fact means for the policy. If you also need "the user left the game" faster than a minute, say so and we can discuss a cheaper native signal.

Quiet Apps: the list of installed apps comes from `InstalledApps.launchableApps()` (`lib/platform/installed_apps.dart`, spec 013, with `FakeInstalledApps`); the user's picks are stored by Dev 3 (`quiet_apps`) and the screen is Assets 1's. Your policy only needs the picked package names plus `ContextSnapshot.foregroundPackage`.
