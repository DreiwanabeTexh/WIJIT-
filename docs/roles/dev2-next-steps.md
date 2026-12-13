# Dev 2: start here (what is already built for you)

> **Checkpoint 1 is done (PR #38). For checkpoints 2–7, follow [`dev2-tasks.md`](dev2-tasks.md)**: it has the detailed tasks and a prompt for each one.

Written by Dev 1 on 2026-12-07 from what is on `main` (after PR #32: 326 tests, CI green). **For Dev 2:** read `CONTRIBUTING.md`, then `docs/roles/dev2-brain-scheduler.md`, then this file. This file does not replace the role file. It tells you what already exists so you build on it instead of rebuilding it, and which decisions are Dev 2's to make.

## Where the project stands

| Role | State |
|---|---|
| Dev 1 (native, overlay, alarms, background) | done (6/6) |
| Dev 3 (data, feature logic, view-models) | done (6/6) |
| Assets 1 and Assets 2 | in progress (nothing on GitHub yet) |
| **Dev 2 (brain)** | **0/7: this is the main missing piece.** Without it OJO never decides anything; today only a debug demo nudge exists. |

## Already built: use these, don't rebuild them

### Facts about the phone (Dev 1, `lib/platform/`, pure Dart contracts)

- **`ContextGate.snapshot()`** returns a `ContextSnapshot` with these fields:
  - `foregroundPackage`
  - `isGameLikely`
  - `isFullscreenLandscapeVideo`
  - `isInCall`
  - `isDnd`

  **Every field is nullable: `null` means "unknown", never "not busy".** What OJO does on `null` is your decision.
- **`ContextGate.showOverlay(OverlayRequest(pose, text, actionLabel, corner))`** shows OJO's bubble over any app. It retracts by itself after 8–12 s.
- **`ContextGate.overlayEvents`** is a stream of `OverlayEvent` values: shown, action tapped, retracted, and so on.
- **`FakeContextGate`** is for tests. Set the snapshot, read back the requests that were shown, and emit events.
- **Do not add native code.** If you need a new fact, ask Dev 1.

### Data (Dev 3, `lib/data/`, pure Dart models and repository interfaces, with in-memory fakes)

- **`ReminderRepository`:**
  - reminders, each with kind (`water`, `stretch`, `bedtime`, `screenTime`, `alarm`, `med`, `event`, `timer`, `custom`), priority (`soft` or `hard`) and schedule type (`interval`, `dailyTime`, `weeklyDays`, `oneOff`)
  - reminder instances, through `createInstance`, `updateInstanceStatus` and `getDueInstances`. Status values are `pending`, `shown`, `acted`, `snoozed`, `retracted` and `suppressed`.
- **`DeferredQueueRepository`:** `enqueue`, `peekNext`, `getPending`, `watchPending`, `markResurfaced`, `dismiss` and `purgeExpired`. A `DeferredNudge` stores its `SuppressionReason` and an optional `expiresAt`. **The table exists; the queue rules are yours.**
- **`QuietAppsRepository.getPackageNames()`:** the apps the user picked as "quiet".
- **`SettingsRepository`:** these settings are already stored for you to use:
  - `overlayCorner`
  - `retractSeconds` (8–12)
  - `defaultSnoozeMinutes`
- **Default soft reminders** are seeded on the first run: Water, Stretch & Screen Break, and Bedtime Wind-down.
- **For tests:** `WijitData.inMemory()` gives you every repository as a fake.

### Hard reminders are already done. Your scheduler is for soft nudges.

- Alarms and medication doses are scheduled with Android's alarm clock by Dev 3's `AlarmFeature` and `MedFeature` and Dev 1's `AlarmScheduler`.
- They ring with the app closed, over the lock screen and through Do Not Disturb, and they re-arm after a reboot.
- **So spec 002 only needs the soft nudges** (water, stretch, bedtime, screen time): when one is due, and whether to show it now or queue it.
- The role file asks you to decide whether hard reminders bypass Do Not Disturb. **They already do, natively.** Record that as decided in spec 002 instead of re-deciding it.
- Dev 3's `FeatureDueChecker` (`lib/data/features/due_items_aggregator.dart`) already lists what is due for timers and events in the app. Reuse it if it helps; don't duplicate it.

### Poses (provisional, `lib/overlay/ojo_poses.dart`)

- `idle`, `peek`, `talk`, `happy`, `sleepy`, `shh`. The art is in `assets/ojo/`.
- Checkpoint 1 is where you and Assets 2 agree the final list.
- A test keeps the list equal to the image files, so changing it means changing both.

## How your code will run (the hand-off to Dev 1)

Your brain runs in two places:
- **In the background engine** (`backgroundMain`), so OJO works with the app closed.
- **Optionally in the app.**

Dev 1 wires it in. **You don't edit `lib/background/` or `lib/main.dart`.** Give Dev 1 one pure-Dart class in `lib/domain/` that takes its dependencies in the constructor and can be driven by a clock. For example (the names are yours to choose):

```dart
class OjoBrain {
  OjoBrain({required ContextGate gate, required ReminderRepository reminders,
      required DeferredQueueRepository queue, required QuietAppsRepository quietApps,
      required SettingsRepository settings, required Clock clock});

  /// Called by Dev 1 on a timer (for example every 30-60 s). Decides what to show or queue.
  Future<void> tick();
}
```

It must be testable with `FakeContextGate`, `WijitData.inMemory()` and `FakeClock`, with no real waiting. Once this class exists, Dev 1 replaces the debug `DemoNudger` with it.

**Rules that stay fixed:**
- No Flutter or Android imports in `lib/domain/`. The contracts in `lib/platform/` and the models and interfaces in `lib/data/` are plain Dart, so importing them is fine.
- All time comes from the injected `Clock`.
- No network and no AI at runtime. OJO's brain is plain rules.

## Decisions that are Dev 2's (the AI offers options, Dev 2 chooses)

Record each choice in `docs/roles/dev2-notes.md` (create it): the idea, the options, and why.

1. **OJO's personality and tone**, with example lines for each reminder kind.
2. **What a `null` fact means.** For example, if usage access is off, `isGameLikely` is `null`. Does OJO stay quiet to be safe, or speak?
3. **When a soft reminder is "due"** for each schedule type, and what happens to missed ones while the phone was busy or off.
4. **Queue rules:**
   - how long a held nudge stays valid (`expiresAt`)
   - whether several held nudges are bunched or shown one at a time
   - how often to re-check after a game ends (Dev 1's suggestion is every 30–60 s, only while the queue is not empty)
5. **Screen-time nudge:** what the number means (minutes of continuous use, or per day). Dev 3 needs this answer to store it.
6. **Quiet Apps:** whether they suppress the same way a game does.

## Checkpoints, mapped to what exists

| # | Checkpoint (role file) | What's already there | What you build |
|---|---|---|---|
| 1 | Ideas + state diagram | draft in `docs/ARCHITECTURE.md` ("OJO FSM", "Suppression policy"), provisional poses | the decisions above, plus the diagram in `docs/` |
| 2 | Suppression policy | `ContextSnapshot`, Quiet Apps, `FakeContextGate` | a pure function from facts, reminder and quiet apps to allow or suppress (with reason), plus a full test table |
| 3 | OJO state machine | `OverlayEvent`, `FakeClock`, `retractSeconds` | the FSM, tested with no real sleeping |
| 4 | Dialogue selection | reminder kinds | a line for every kind and state |
| 5 | Reminder scheduler (spec 002) | reminders, instances, seeded defaults | soft-nudge due logic only (hard is done) |
| 6 | Deferred queue (spec 006) | `DeferredQueueRepository` | the queue rules and resurfacing |
| 7 | Milestone 2 exit | Patrol runs on the emulator (`patrol_test/`), and `FakeContextGate` | the test: no soft nudges during a game, then they show after it. Ask Dev 1 to help run it on a device. |

**Order:** 1 → 2 → 3 → 4 → 5 → 6 → 7. Checkpoints 2–4 need nothing from anyone. Use spec numbers exactly as in `ROADMAP.md` (003, 002, 006). The `/speckit-specify` prompts are in your role file.

## Workflow

- **One branch per checkpoint or spec:** `feat/003-ojo-fsm`, `feat/002-reminder-scheduler`, `feat/006-deferred-queue`. Never commit to `main`.
- **Test first.** Watch the test fail, then make it pass.
- **Before every pull request**, run `tool\check.ps1` (Windows) or `tool/check.sh`. It runs the same checks as CI.
- **Open a pull request** and wait for CI to go green. **Dev 1 reviews your PRs**, so don't merge until Dev 1 approves.
- When a checkpoint's "Done when" is met, tick it in your role file and in `ROADMAP.md`.

**How to commit, push and open pull requests:** follow [`dev2-git-guide.md`](dev2-git-guide.md) exactly.

## Prompt to paste into your AI

```
I am Dev 2. Read CONTRIBUTING.md, docs/roles/dev2-brain-scheduler.md and docs/roles/dev2-next-steps.md.
Start with the first unchecked checkpoint in my role file. Before writing code for anything that
shapes OJO's behaviour, give me 2-3 options with trade-offs and let me choose, then record my choice
in docs/roles/dev2-notes.md. Build only in lib/domain/ and test/domain/, write the failing test first,
reuse what dev2-next-steps.md says already exists, and run tool\check.ps1 before opening a pull
request. When a checkpoint is done, tick it and stop so I can review.
```
