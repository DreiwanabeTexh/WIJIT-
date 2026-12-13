# Dev 3: next steps (after all 6 checkpoints)

Written by Dev 1 on 2026-12-07 from what is on `main` (`d19cc57`, after PR #31). **For Dev 3:** read `CONTRIBUTING.md`, then `docs/roles/dev3-data-features.md`, then this file. Work on the tasks below in order, one branch and one pull request per task.

## Where things stand (do not redo)

- All 6 Dev 3 checkpoints are done, and specs 001 and 008 (logic) are merged. `dart analyze` is clean, **326 tests** pass, and CI is green on `main`.
- Merged since then: schema v2 (indexes, `med_dose_logs`, event acknowledgement), `DataMaintenanceService`, reactive streams, `HubViewModel.startWatching()`, the timer ticker, and `AlarmRefused` handling in `AlarmFeature`, `MedFeature` and `HardAlarmCoordinator`.
- **Dev 1 owns `lib/app_data.dart`.** `openAppData()` runs in both engines (`main()` and `backgroundMain()`). It opens the shared WAL database, calls `seedDefaultsIfFirstRun`, builds `AlarmFeature`, `MedFeature` and `HardAlarmCoordinator`, then calls `reconcileAll()` and `startListening()`. Verified on a phone. **If you change any of these constructors or method names, say so in your PR so Dev 1 updates `app_data.dart`.** Do not edit that file yourself.
- Nobody else has pushed code yet: Dev 2 (brain and scheduler), Assets 1 (screens) and Assets 2 (art) are at 0 checkpoints. Your view-models are ready before the screens that will use them.

## Boundaries (unchanged)

- **You may edit:** `lib/data/`, the view-models in `lib/ui/*/…_view_model.dart`, their tests, `specs/001-*`, `specs/008-*`, `tool/data_debug.dart`, your role file and this file.
- **Do not edit:** `lib/main.dart`, `lib/app_data.dart`, `lib/background/`, `lib/overlay/`, `lib/platform/` or `android/` (Dev 1). Also not `lib/domain/` (Dev 2), screens and widgets in `lib/ui/` (Assets 1), or `assets/` (Assets 2).
- **Using Dev 1's contracts is fine:** `ContextGate`, `AlarmScheduler` and `InstalledApps`, with `FakeContextGate`, `FakeAlarmScheduler` and `FakeInstalledApps` in tests.
- **Anything that shapes OJO's behaviour is Dev 2's decision.** That covers when to nudge, what counts as too much screen time, and what is soft or hard. Store the data and offer options; don't decide the rule.

## Tasks, in order

### 1. Remove the duplicate background-mode flag (done, branch `fix/001-settings-cleanup`)

> Done: `backgroundModeEnabled` is removed from `AppSettings`, and schema v3 deletes its `background_mode_enabled` key (v1 → v3 and v2 → v3 migration tests). No view-model needed background state yet; when one does, inject `ContextGate`.

**Problem:** `AppSettings.backgroundModeEnabled` is stored in the database, but nothing reads it. The real switch lives on the native side, `ContextGate.startBackground()`, `stopBackground()` and `isBackgroundRunning()`, which survives reboots. Two copies will drift apart, and a screen built on the database copy would show the wrong state.

**Do:**
- Stop storing it, using a schema v3 migration that drops the column (or ignores it, if dropping is awkward in drift).
- If a view-model needs background state, inject a `ContextGate` and read and write through it. Use `FakeContextGate` in tests.

**Done when:**
- Migration tests cover v2 → v3.
- No stored copy remains.
- The view-model tests show that toggling calls the gate.

### 2. Settle the settings nobody reads yet (done, branch `fix/001-settings-cleanup`)

> Done: Dev 2 decided hard reminders always bypass DND (D9, `specs/002-reminder-scheduler/spec.md`), so `hardRemindersBypassDnd` was removed in the same v3 migration. `AppSettings` now has three fields, each with a consumer (table below). Carry that table into `docs/DATA_API.md` (task 3).

Each field in `AppSettings` needs a known consumer, or it should be removed.

| Field | Who reads it | Action |
|---|---|---|
| `overlayCorner` | Dev 2's brain, when it builds an `OverlayRequest` | keep |
| `retractSeconds` | Dev 2's brain, for the overlay's auto-retract (constitution: 8–12 s, already validated) | keep |
| `defaultSnoozeMinutes` | soft-nudge "In a bit" (Dev 2) | keep. Note: alarm snooze is fixed at 5 min natively. |
| `hardRemindersBypassDnd` | nobody. Alarms already bypass Do Not Disturb natively (alarm audio stream, full-screen intent). | **removed** in schema v3 (Dev 2 confirmed D9: hard reminders always bypass DND). |

**Done when:** every remaining field appears in the table in task 3 with its consumer.

### 3. Write `docs/DATA_API.md`: the guide Dev 2 and Assets 1 will start from

They haven't started, and this saves each of them days. Keep it short and accurate.

**Cover:**
- **How to get data:** in the real app, Dev 1's `openAppData()` provides it. In tests and screens, use `WijitData.inMemory()` and the fakes.
- **Each repository:** one line per method, which streams exist, and the error behaviour.
- **Each view-model's public API:** hub, notes, alarm, timer, meds, events and Quiet Apps. Give the `ChangeNotifier` usage, `startWatching()`, `errorMessage` and `clearError()`, and one small widget example per screen.
- **For Dev 2:**
  - which tables the scheduler and queue read and write (`reminders`, `reminder_instances`, `deferred_queue`)
  - the native alarm ID ranges (alarms from 100000, med doses from 200000)
  - the rule that only soft nudges go to the deferred queue
- **The settings table from task 2.**
- **Privacy:** foreground-app data is never stored, and record contents are never logged.

**Done when:** the doc exists, and every code example in it is copied from a test that passes.

### 4. Screen-time reminder data (coordinate with Dev 2)

**Problem:** the PRD lists doomscrolling and screen-time limits as a soft nudge. `ReminderKind.screenTime` exists, but no default reminder uses it.

**Do:**
- Ask Dev 2 what the number means, for example "nudge after N minutes of continuous use" or "per day". Record her answer in `docs/roles/dev2-notes.md`.
- Then add a default that is disabled until the user turns it on, and the view-model support to edit it.
- Do not write the rule that decides when it fires. That's Dev 2's.

**Done when:**
- The seeded default has tests.
- The hub view-model can toggle and edit it.
- Existing installs get it through a migration or seed step that never duplicates it.

### 5. Demo data for screens and the final defense

**Do:**
- Add `WijitData.seedDemo(DateTime now)`. Fill every table with realistic sample data: a few notes, alarms, a med with doses, a birthday next week, two deferred nudges and one Quiet App.
- Add a button for it in `tool/data_debug.dart`.
- It must never run in release, so call it only from debug tools.

**Done when:** tests cover it, and it is safe to run twice, either by clearing first or by skipping.

### 6. Ongoing duties

- **Review Assets 1 and Assets 2 pull requests**, since they use your view-models. Follow `docs/REVIEW_CHECKLIST.md`.
- **Before every PR:** run `tool\check.ps1` (Windows) or `tool/check.sh`. Merge only when CI is green.
- **After merging:** run `dart run tool/progress.dart` and commit `docs/PROGRESS.md` in a small docs PR.

## Not yours (don't start these, even if you are idle)

- Specs 002, 003 and 006 (scheduler, OJO state machine, deferred-queue logic) belong to Dev 2.
- Specs 007 and 009 screens, the quick-reminder bar and all widgets belong to Assets 1.
- Wiring screens into `main.dart`, and the release build, belong to Dev 1.

If you think one of these is stuck, tell Dev 1 instead of building it.

## Prompt to paste into your AI

```
I am Dev 3. Read CONTRIBUTING.md, docs/roles/dev3-data-features.md and docs/roles/dev3-next-steps.md.
Do the first task in dev3-next-steps.md that is not done yet. Use a new branch
(feat/dev3-<short-name>), write the failing test first, stay inside my folders, and run
tool\check.ps1 before opening the pull request. When the task's "Done when" is met, add
"(done, PR #N)" to that task's heading in dev3-next-steps.md, then stop and tell me what to review.
Ask me before anything that needs Dev 2's decision.
```
