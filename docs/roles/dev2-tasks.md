# Dev 2: your tasks, checkpoints 2 to 7 (with prompts for your AI)

Written by Dev 1 on 2026-12-08, after checkpoint 1 was merged (PR #38). **For Dev 2's AI agent:** read `AGENTS.md`, `docs/roles/dev2-brain-scheduler.md`, `docs/roles/dev2-next-steps.md`, `docs/roles/dev2-notes.md` and `docs/roles/dev2-state-diagram.md` first. This file turns the remaining checkpoints into concrete tasks. It does not replace those files.

**Order:** checkpoints **2, 3 and 4 don't depend on each other**, so they can be done in any order. If you're already on 4, finish it, then do 2 and 3. Checkpoint 5 needs 2. Checkpoint 6 needs 2 to 5, and 7 comes last. Finish and merge one checkpoint before starting the next, so each pull request stays small.

**How to use it:** for each checkpoint, open a new branch, paste that checkpoint's prompt into your AI, answer its questions, review what it builds, then open a pull request (see [`dev2-git-guide.md`](dev2-git-guide.md)). Dev 1 reviews and merges.

## What's new on `main` since checkpoint 1 (built for you by Dev 1)

| New | Where | What it gives you |
|---|---|---|
| **"Screen on since"** (your D6) | `ContextSnapshot.screenOnSince` in `lib/platform/context_snapshot.dart` | When the current unbroken phone use began: the last unlock since the screen was last off. `null` = unknown (screen off, no usage access, Android older than 9, or more than 24 h ago). Minutes of use = `clock.now().difference(screenOnSince)`. |
| **The user's settings, read-only** | `lib/platform/nudge_settings.dart` | `NudgeSettingsSource.read()` returns a `NudgeSettings`. In tests, use `FixedNudgeSettings(...)`. Details below. |
| **The app's screens** (Figma design) | `lib/ui/` (PR #35) | The hub already shows the deferred queue, so you don't build screens. `docs/UI_REPLICATION.md` lists the settings the screens save for you. |
| **Final OJO art** | `assets/ojo/` (PR #37) | The pose keys are unchanged: `idle, peek, talk, happy, sleepy, shh`. |

`NudgeSettings` gives you the following. All of it is pure Dart, so you can import it from `lib/domain/`.

- **`suppressesGames`, `suppressesVideo`, `suppressesCalls`, `suppressesDnd`.** The user's "Suppress when" switches, with the Gaming Gate master switch already applied: gate off means every one is `false`.
- **`quietAppsActive`.** `false` when the Gaming Gate is off.
- **`tone`.** One of `NudgeTone.cheerful`, `chill` or `minimal`, chosen in Settings → OJO & peek.
- **`activeHoursFor(reminderId)`.** Returns an `ActiveHours` with `contains(DateTime)`, or `null` (no limit). Windows past midnight work.
- **`poseFor(reminderId)`.** The pose the user picked for that reminder (`idle`, `peek`, `happy` or `sleepy`), or `null`.

**From Dev 1's review of PR #38** (please settle these in the checkpoint named):
1. A nudge that comes due while OJO is already busy (`peeking`, `awaitingResponse` or `snoozed`) is not in the diagram yet. → checkpoint 3.
2. Read the user's settings above. Don't hard-code the "Suppress when" switches, tone or active hours. → checkpoints 2, 4 and 5.
3. The bedtime pill in the app says **"5 more min"**, but D13 snoozes for `defaultSnoozeMinutes`. Make them match. → checkpoint 4.
4. The end of the night window (D15). → checkpoint 4.

## Fixed rules (every checkpoint)

- Code goes only in `lib/domain/`, and tests only in `test/domain/`. **No Flutter or Android imports** in `lib/domain/`. Importing the pure-Dart files in `lib/platform/` and `lib/data/models/` is fine.
- All time comes from the injected `Clock`. Tests use `FakeClock` (`lib/domain/clock.dart`) and never really wait.
- Randomness (line rotation, D2) is injected as `Random` with a seed, so tests are predictable.
- **TDD:** write the test, run it, watch it fail for the right reason, then write the code.
- Run `tool\check.ps1` before every pull request. One pull request per checkpoint.
- Behaviour choices are yours. The AI offers 2–3 options, you choose, and the choice goes in `dev2-notes.md` as **D17, D18, …**.
- Need a new fact about the phone? **Ask Dev 1.** Never add native code.

---

## Checkpoint 2: Suppression policy

**Branch:** `feat/003-suppression-policy` · **Files:** `lib/domain/suppression_policy.dart` and `test/domain/suppression_policy_test.dart`

**Goal:** a pure function that answers "may this nudge show right now, or must OJO stay quiet, and why?"

**Already decided:** D3 (what `null` means), D4 (Quiet Apps act like a game), D9 (hard reminders always show).

**Inputs:** `ContextSnapshot`, the reminder's `ReminderPriority`, the set of quiet package names (`QuietAppsRepository.getPackageNames()`, passed in as a `Set<String>`), and `NudgeSettings`.

**Output:** allow, or suppress with a reason. Reuse `SuppressionReason` from `lib/data/models/deferred_nudge.dart` (`game, fullscreenVideo, call, dnd, quietApp`) so the queue can store it directly.

**Rules:**
- Hard → always allow.
- Soft → suppress when a fact says "busy" **and** the user's matching switch is on:
  - `isInCall` uses `suppressesCalls`
  - `isDnd` uses `suppressesDnd`
  - `isGameLikely` uses `suppressesGames`
  - `isFullscreenLandscapeVideo` uses `suppressesVideo`
  - `foregroundPackage` in the quiet set uses `quietAppsActive`
- Unknown facts (D3):
  - game or video `null` → treat as not busy
  - call or DND `null` → busy, but only if that switch is on
  - package `null` → no Quiet Apps match

**Decide first (new D):** when several reasons apply at once (on a call while in a game), which reason is reported? A sensible order is call → dnd → game → quietApp → video.

**Tests (a table, one row per case):**
- hard reminder in a game, on a call and in DND (allowed each time)
- each busy fact alone
- each unknown fact
- each switch turned off
- Gaming Gate off
- a Quiet App match, and a non-match
- several reasons at once

**Done when:** the table passes and covers every rule above.

**Prompt to paste:**
```
I am Dev 2, checkpoint 2 (suppression policy). Read AGENTS.md, docs/roles/dev2-tasks.md
(checkpoint 2), docs/roles/dev2-notes.md (D3, D4, D9) and docs/roles/dev2-state-diagram.md.
Branch feat/003-suppression-policy. Build a pure Dart function in lib/domain/suppression_policy.dart
that takes ContextSnapshot, ReminderPriority, a Set<String> of quiet package names and NudgeSettings
(lib/platform/nudge_settings.dart) and returns allow or suppress with a SuppressionReason
(lib/data/models/deferred_nudge.dart). First ask me which reason wins when several apply (offer 2-3
orders) and record my choice in docs/roles/dev2-notes.md as the next D number. Then write the full
test table in test/domain/suppression_policy_test.dart, run it and show me it fails, then implement
until it passes. No Flutter imports in lib/domain/. Run tool\check.ps1, tick checkpoint 2 in
docs/roles/dev2-brain-scheduler.md, and stop so I can review before opening the pull request.
```

---

## Checkpoint 3: OJO state machine

**Branch:** `feat/003-ojo-fsm` · **Files:** `lib/domain/ojo_fsm.dart` and `test/domain/ojo_fsm_test.dart`

**Goal:** the diagram in `dev2-state-diagram.md` as code: states `idle, suppressed, peeking, awaitingResponse, acted, snoozed, retracted`.

**Suggested shape:** a pure "reducer". Given the current state and an input, it returns the new state plus a list of **effects** for the caller to carry out:
- show the bubble (pose, text, pill)
- queue the nudge
- set a retry time
- mark the instance acted

Pure reducers are easy to test without any fakes, and Dev 1 wires the effects to the real gate later.

**Inputs:**
- a due nudge
- the policy result (from checkpoint 2)
- `showOverlay` succeeded or failed (D16)
- the `OverlayEvent.actionTapped` and `OverlayEvent.retracted` events
- a clock tick

**Already decided:**
- D13: the pill depends on the kind; a tap means acted or snoozed.
- D14: one retry after the first ignore, then retracted.
- D16: if `showOverlay` fails, queue it.
- Snooze length: `SettingsRepository` `defaultSnoozeMinutes`.

**Decide first (new D):** a nudge comes due while OJO is not `idle`. Options:
- queue it like a busy one
- drop it
- replace the current one

**Tests (with `FakeClock`, no real waiting):**
- due + allowed → peeking → awaitingResponse
- tap on a "done" pill → acted → idle
- tap on "In a bit" → snoozed → peeks again after the snooze time
- first retract → snoozed (retry) → second retract → retracted → idle
- `showOverlay` fails → suppressed (queued)
- snooze time passes while busy → suppressed
- a second nudge arriving mid-bubble (your new D)
- the 8–12 s retract, simulated by sending `retracted` with `FakeContextGate.emitOverlayEvent` (the real timer is native)

**Done when:** every arrow in the diagram has a test, and all of them pass.

**Prompt to paste:**
```
I am Dev 2, checkpoint 3 (OJO state machine). Read AGENTS.md, docs/roles/dev2-tasks.md (checkpoint 3),
docs/roles/dev2-state-diagram.md and docs/roles/dev2-notes.md (D13, D14, D16). Branch feat/003-ojo-fsm.
Implement the diagram as a pure reducer in lib/domain/ojo_fsm.dart: (state, input) -> (new state,
list of effects such as showBubble, enqueue, setRetryAt, markActed). First ask me what happens when a
nudge comes due while OJO is not idle (offer 2-3 options) and record it as the next D number in
dev2-notes.md, and add that arrow to dev2-state-diagram.md. Write one test per arrow in
test/domain/ojo_fsm_test.dart using FakeClock (no real waiting), watch them fail, then implement.
No Flutter imports. Run tool\check.ps1, tick checkpoint 3, and stop for my review.
```

---

## Checkpoint 4: Dialogue and pose selection

**Branch:** `feat/003-dialogue` · **Files:** `lib/domain/dialogue.dart` and `test/domain/dialogue_test.dart`

**Goal:** for a nudge, pick **the line, the pose and the pill label** that go into `OverlayRequest`.

**Already decided:**
- D1: cheerful buddy.
- D2: 2–3 lines per kind, never the same line twice in a row, seeded `Random`.
- D5 and D15: from 21:00, calmer lines and the `sleepy` pose.
- D13: the pill per kind.
- The pose table in `dev2-state-diagram.md`.

**Decide first (new Ds):**
1. **Tone vs personality.** The app lets the user pick Cheerful, Chill or Minimal (`NudgeSettings.tone`). Is D1's cheerful buddy the default, with each tone having its own pool? The screens already show sample lines per tone in `lib/ui/app/reminder_types.dart` (`lines:`). You may reuse that text, copied into `lib/domain/`, because `lib/domain/` can't import `lib/ui/`.
2. **The user's pose pick vs your pose table.** `NudgeSettings.poseFor(id)` is the pose the user chose for that reminder. Does the user's pick win over yours? Does night (`sleepy`) win over the user's pick?
3. **The bedtime pill.** The app says "5 more min". Either the bedtime snooze is 5 minutes, or the pill becomes "In a bit".
4. **The night window's end time.** For example 06:00 (D15 left it open).

**Keep pill labels the same as the app's:** water "Done", stretch "On it", screen time "In a bit", bedtime "5 more min" (or your choice in 3). Lines should be short enough for the bubble: about 40 characters, at most 2 lines.

**Tests:**
- every kind × every tone returns a non-empty line
- no repeat twice in a row (fixed seed)
- night lines and the `sleepy` pose at 21:00 and later, but not at 20:59
- the user's pose pick is used (per your decision)
- the pill matches D13 for each kind
- a custom soft reminder gets the "done" pill
- the welcome-back line after the queue uses `happy`

**Done when:** a line, pose and pill are chosen for every kind, tone and time of day.

**Prompt to paste:**
```
I am Dev 2, checkpoint 4 (dialogue and pose selection). Read AGENTS.md, docs/roles/dev2-tasks.md
(checkpoint 4), docs/roles/dev2-notes.md (D1, D2, D5, D13, D15) and the pose table in
docs/roles/dev2-state-diagram.md. Branch feat/003-dialogue. Before coding, ask me the four questions
in checkpoint 4 one at a time with 2-3 options each, and record my answers in dev2-notes.md. Then
build lib/domain/dialogue.dart: given the reminder kind, reminder id, NudgeSettings, the Clock and an
injected Random, return the line, the pose key and the pill label. Write the tests from checkpoint 4
first in test/domain/dialogue_test.dart, watch them fail, then implement. No Flutter imports.
Run tool\check.ps1, tick checkpoint 4, and stop for my review.
```

---

## Checkpoint 5: Soft reminder scheduler (spec 002)

**Branch:** `feat/002-reminder-scheduler` · **Files:** `specs/002-reminder-scheduler/`, `lib/domain/scheduler.dart` and `test/domain/scheduler_test.dart`

**Goal:** decide **when a soft reminder is due**. Hard reminders are already done natively (D9). Record that in the spec; don't rebuild it.

**What exists:**
- `ReminderRepository`: reminders, plus instances via `createInstance`, `updateInstanceStatus` and `getDueInstances`.
- Schedule types: `interval`, `dailyTime`, `weeklyDays` and `oneOff`.
- The date helpers in `lib/data/features/schedule_math.dart` (`nextDailyOrWeeklyOccurrence`, `mostRecentDailyOrWeeklyOccurrence`).
- The seeded defaults: Water, Stretch & Screen Break, and Bedtime Wind-down.

**Rules to cover:**
- **Interval** (water, stretch): due every `intervalMinutes`, **only inside the user's active hours** (`NudgeSettings.activeHoursFor(id)`; `null` means all day).
- **Screen time (D6):** due when `clock.now().difference(snapshot.screenOnSince!)` ≥ the reminder's minutes. `null` → not due. After it fires, it shouldn't fire again in the same unbroken session.
- **Daily or weekly time** (bedtime): due at `timeOfDayMinutes` on its days.
- Disabled reminders are never due.

**Decide first (new Ds):**
- **Missed while the phone was off or OJO was busy:** fire once when possible, or skip to the next slot. Never fire a burst.
- **When the interval clock restarts:** after the last time it was due, or after the user acted.

**Tests:**
- each schedule type due and not due
- outside active hours
- a window past midnight
- screen time below and above the threshold, plus `null`
- no repeat within one screen session
- disabled
- a missed slot

**Done when:** spec 002 is written, and the tests cover due, not due, soft and hard.

**Prompt to paste:**
```
I am Dev 2, checkpoint 5 (spec 002, soft reminder scheduler). Read AGENTS.md,
docs/roles/dev2-tasks.md (checkpoint 5), docs/roles/dev2-next-steps.md (what already exists) and
docs/roles/dev2-notes.md (D6, D9). First run:
/speckit-specify Spec 002: soft reminder scheduler deciding when a soft nudge (water, stretch,
bedtime, screen time, soft custom) is due, using active hours from NudgeSettings and screenOnSince
for screen time; hard reminders are already scheduled natively and bypass DND (D9). Use feature
number 002 and short name reminder-scheduler. Depends on 001.
Then plan and tasks. Ask me the two "decide first" questions with options and record them in
dev2-notes.md. Branch feat/002-reminder-scheduler. Build lib/domain/scheduler.dart using
ReminderRepository and the schedule_math helpers, tests first in test/domain/scheduler_test.dart
with FakeClock and WijitData.inMemory(). No Flutter imports. Run tool\check.ps1, tick checkpoint 5
and stop for my review.
```

---

## Checkpoint 6: Deferred queue (spec 006)

**Branch:** `feat/006-deferred-queue` · **Files:** `specs/006-deferred-queue/`, `lib/domain/deferred_queue.dart` and `test/domain/deferred_queue_test.dart`

**Goal:** suppressed soft nudges wait in the queue and come back once the phone is free.

**Already decided:**
- D7: expiry per kind. Water and stretch expire at their next due time, bedtime about 2 h after it was due, and screen time is never queued.
- D8, D11, D12: one winner peeks (water > stretch > bedtime, newest within a kind). The rest stay listed in the hub until they expire, and a passed-over nudge never peeks later.
- D10: re-check every 60 s, only while the queue is not empty, plus once when the app opens.
- D16: a failed `showOverlay` is queued.

**What exists:** `DeferredQueueRepository` with `enqueue(DeferredNudgeDraft)`, `peekNext`, `getPending`, `markResurfaced`, `dismiss` and `purgeExpired`. A `DeferredNudgeDraft` carries `reason` and `expiresAt`. The hub's queue screen already lists the pending ones.

**Tests:**
- suppressed during a game → queued with the right expiry
- screen time is not queued
- game ends (the next snapshot is free) → exactly one winner peeks, using the happy welcome-back line
- the winner order
- the others stay listed but never peek on later checks
- expired ones are purged
- no checking at all while the queue is empty

**Done when:** a nudge suppressed during a game shows after the game ends, and the tests prove it.

**Prompt to paste:**
```
I am Dev 2, checkpoint 6 (spec 006, deferred queue). Read AGENTS.md, docs/roles/dev2-tasks.md
(checkpoint 6) and docs/roles/dev2-notes.md (D7, D8, D10, D11, D12, D16). First run:
/speckit-specify Spec 006: deferred queue. Soft nudges suppressed during game, fullscreen video,
call, DND or a Quiet App are queued with a per-kind expiry and resurface one at a time (the winner)
when the phone is free, re-checked every 60 s only while the queue is not empty. Use feature number
006 and short name deferred-queue. Depends on 001, 002, 004.
Then plan and tasks. Branch feat/006-deferred-queue. Build lib/domain/deferred_queue.dart on
DeferredQueueRepository, tests first in test/domain/deferred_queue_test.dart with FakeClock,
FakeContextGate and WijitData.inMemory(). Make sure a passed-over nudge never peeks later (D11).
No Flutter imports. Run tool\check.ps1, tick checkpoint 6 and stop for my review.
```

---

## The hand-off: one class for Dev 1 to wire in (end of checkpoint 6)

Put the pieces together in one class. Dev 1 runs it in the background engine (replacing the debug `DemoNudger`) and in the app. **You don't edit `lib/background/` or `lib/main.dart`.**

```dart
class OjoBrain {
  OjoBrain({
    required ContextGate gate,              // snapshot(), showOverlay(), overlayEvents
    required ReminderRepository reminders,
    required DeferredQueueRepository queue,
    required QuietAppsRepository quietApps,
    required SettingsRepository settings,   // corner, retractSeconds, defaultSnoozeMinutes
    required NudgeSettingsSource userSettings,
    required Clock clock,
    Random? random,
  });

  /// Dev 1 calls this on a timer. It checks what is due, runs the policy, and shows or queues.
  Future<void> tick();

  /// Start listening to gate.overlayEvents (tap / retract). Dev 1 calls this once.
  void start();
  void dispose();
}
```

Test it end to end with `FakeContextGate`, `WijitData.inMemory()`, `FixedNudgeSettings` and `FakeClock`: a due water nudge shows, and a nudge due during a game is queued and then shows after the game.

## Checkpoint 7: Milestone 2 exit

**Goal:** prove it on a real phone and in an automated test. `OjoBrain` is wired in (PR #43). It runs in the background service and checks every 30 s, **only while "Keep OJO running" is on** (Settings → Permissions). The Patrol test must turn that switch on first. To make a nudge due without waiting an hour, move the emulator's clock: `adb shell settings put global auto_time 0`, then `adb shell cmd alarm set-time <epoch ms>`. Set `auto_time` back to 1 afterwards. Dev 1 used this to see the water bubble appear on its own.
- **A Patrol test** (`patrol_test/`): a game is in front → no soft nudge appears; the game ends → the held nudge appears. Dev 1 helps run it on the emulator or the test phone.
- **A manual check:** play a real game for a few minutes with a water nudge due, then leave the game.
- Then tick Milestone 2 in `ROADMAP.md`.

**Prompt to paste:**
```
I am Dev 2, checkpoint 7 (Milestone 2 exit). Read AGENTS.md and docs/roles/dev2-tasks.md
(checkpoint 7). OjoBrain is wired in by Dev 1 and runs only while "Keep OJO running" is on. Write a Patrol test in patrol_test/ that proves zero
soft nudges while a game is in front and that the held nudge shows after the game ends, using the
existing patrol setup. Write a short manual test checklist in specs/006-deferred-queue/verification.md.
Do not edit lib/background/ or lib/main.dart. Stop and tell me what Dev 1 needs to run it on a device.
```
