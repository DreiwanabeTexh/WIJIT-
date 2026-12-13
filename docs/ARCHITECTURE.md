# ARCHITECTURE

Status as of 2026-11-22: the native side, the overlay, the background service, the alarms and the permission flow are **built and verified** (specs 004, 005, 009, 011, 012, 013). The decision logic (spec 003/002/006, Dev 2), the data layer (spec 001/008, Dev 3) and the real screens (spec 007, Assets 1) are still being built; those sections below are drafts.

## Layers
```
┌──────────────────────────── Flutter / Dart (the main part) ──────────────────────────┐
│ ui/        screens, widgets, view-models (MVVM)                          [Assets 1/3] │
│ domain/    PURE DART: OJO FSM, scheduler, suppression policy, dialogue   [Dev 2]      │
│ data/      drift DB + repositories (local only)                          [Dev 3]      │
│ platform/  pure-Dart contracts + fakes + MethodChannel clients           [Dev 1]      │
│              ContextGate · AlarmScheduler · InstalledApps                             │
│ overlay/, background/   entrypoints run by the two extra Flutter engines  [Dev 1]     │
└───────────────┬───────────────────────┬────────────────────────┬─────────────────────┘
                │ com.wijit/context_gate │ com.wijit/alarms        │ com.wijit/apps
┌───────────────▼───────────────────────▼────────────────────────▼─────────────────────┐
│ Kotlin: reports facts and rings/shows things; NO decisions         [Dev 1]            │
│  contextgate/  facts: foreground app, game, call, DND, fullscreen video, permissions  │
│  overlay/      window + short-lived Flutter engine, retract timing (8-12 s)           │
│  background/   opt-in foreground service hosting a headless Flutter engine            │
│  alarms/       exact alarms, ring service, lock-screen alarm, boot re-arm             │
│  apps/         launchable-apps list for the Quiet Apps screen                         │
└───────────────────────────────────────────────────────────────────────────────────────┘
```
**Principle:** native reports *facts* and performs *actions*, Dart makes *decisions*. All logic stays testable on the plain Dart VM with fakes (`FakeContextGate`, `FakeAlarmScheduler`, `FakeInstalledApps`, `FakeClock`).

## Three Flutter engines (how the app works with the screen closed)
| Engine | Created | Runs | Why |
|---|---|---|---|
| **App engine** | when the app screen opens | `main()` (UI) | the screens |
| **Overlay engine** | only when a bubble shows, destroyed when it leaves (ADR-0001) | `overlayMain` | draws OJO's bubble in Flutter widgets over other apps; costs about +38 MB while showing |
| **Background engine** | only while the user turns background mode on (spec 011) | `backgroundMain` | keeps Dart code (scheduler, state machine) alive with the app closed; this is where Dev 2's brain runs |

One bubble owner (`OverlayController`) is shared by all engines, so only one bubble exists at a time. Each engine registers its own copy of the channel handlers.

## Contracts (all pure Dart, in `lib/platform/`)
| Contract | Methods | Spec |
|---|---|---|
| `ContextGate` | `snapshot()`, permission checks and requests (overlay, usage access, notifications), `showOverlay`/`hideOverlay`, `overlayEvents`, `startBackground`/`stopBackground`/`isBackgroundRunning` | 004, 005, 009, 011 |
| `AlarmScheduler` | `schedule`, `cancel`, `pending`, `events` (rang, stopped, snoozed); one-shot alarms that ring with the app closed | 012 |
| `InstalledApps` | `launchableApps()` for the Quiet Apps screen | 013 |
`ContextSnapshot{ foregroundPackage, isGameLikely, isFullscreenLandscapeVideo, isInCall, isDnd }`: **every fact is nullable; null means "could not be determined", never "not busy"**. Details: `specs/004-context-gate/contracts/`, `specs/012-alarms/contracts-alarms-channel.md`.

## Alarms (spec 012)
`AlarmManager.setAlarmClock` (exact, wakes the phone, Doze-exempt; needs `USE_EXACT_ALARM`, granted automatically on Android 13+) -> `AlarmReceiver` -> `AlarmRingService` (foreground; looping alarm-category sound so Do Not Disturb lets it through; vibration; full-screen alarm over the lock screen with Stop and Snooze; auto-stop after 2 min). Pending alarms are stored on the device and re-armed after a reboot by `BootReceiver`, which also restarts background mode if the user had it on.

## OJO FSM (draft; spec 003, Dev 2)
States: `idle → peeking(request) → awaitingResponse → {acted | snoozed | retracted(timeout 8–12 s)} → idle`; `suppressed` is entered when `SuppressionPolicy` says busy and the nudge goes to the queue.
- Inputs: due reminder, ContextSnapshot, user tap, timer tick, overlay events.
- All time comes from an injected `Clock`, so tests never sleep.

## Suppression policy (draft; Dev 2)
A `soft` nudge is suppressed if any of: `isGameLikely`, `isFullscreenLandscapeVideo`, `isInCall`, `isDnd`, or the foreground package is in the user's Quiet Apps. `hard` reminders (alarms, meds, events) are **not** suppressed by the game gate. Whether they bypass DND is a spec-002 decision (alarms already ring through DND at the sound level). What a `null` fact means is Dev 2's decision to record. Suppressed nudges go to the deferred queue and resurface later (design note in `docs/roles/dev2-brain-scheduler.md`).

## Data model (draft; spec 001, Dev 3)
`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`. drift (SQLite), 100% local; the app screen and the background engine both open it, so sharing it safely is part of spec 001. Both engines start it the same way through `openAppData()` (`lib/app_data.dart`): open the WAL database, seed defaults on first run, re-arm stored alarms and medication doses. If storage fails it returns null and logs, so the overlay and permission screens still work. Verified on a phone (`specs/001-data-model/verification.md`).

## Privacy (evidence in `docs/PRIVACY_AUDIT.md`)
No internet permission in the release APK, no network or analytics libraries, backups off, foreground-app data only in memory. Permissions are requested progressively after a plain explanation.

## UI hierarchy (course requirement)
See CONTRIBUTING.md "Required UI structure".

## Overlay mechanism
Decided: hybrid, a native overlay window hosting a short-lived second FlutterEngine. See `docs/adr/0001-overlay-mechanism.md`.

## Checks that run automatically
Every pull request runs `dart analyze`, `flutter test` and the Kotlin unit tests (`.github/workflows/ci.yml`). Device checks are recorded in each spec's `verification.md`.
