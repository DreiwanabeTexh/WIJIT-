# HANDOFF: taking over from Dev 1 (2026-12-08)

For **Dev 3**, who takes over Dev 1's work (native bridge, overlay, background service, integration,
reviews, release). Read this first, then `CONTRIBUTING.md`, `docs/roles/dev1-native-overlay.md` and
`docs/RELEASE.md`. Where the team stands is always in `ROADMAP.md` and `docs/PROGRESS.md`
(regenerate with `dart run tool/progress.dart`).

## 1. Where the app stands

**Milestones 0–3 are done.** The app is feature-complete for the beta:

- **OJO peeks in on his own** from the corner over other apps, with Dev 2's brain (`lib/domain/`)
  deciding when, what he says and which pose. It runs in the background service while
  **"Keep OJO running"** is on (offered on the last onboarding step, on by default once peeking is
  allowed; also in Settings → Permissions).
- **He stays quiet while you're busy:** game, fullscreen landscape video, a call (phone or VoIP) and
  DND. Held nudges wait in the Queue, and one comes back about a minute after you're free, with a
  "welcome back" line (D8, D25).
- **Everything respects the user's settings:** Gaming Gate and its switches, tone (cheerful, chill,
  minimal), active hours, pose, and the user's own "What OJO says" line (D32).
- **Screen-time nudge** after N minutes of unbroken use (from the native "screen on since" fact).
- Notes, timers, alarms, meds and events; alarms ring with the app closed and come back after a reboot.
- **Privacy:** no INTERNET permission, no analytics, data stays on the phone (`docs/PRIVACY_AUDIT.md`).

**Verified on a real phone (TECNO CL8, Android 16) on 2026-12-08:** game, video, call and DND
suppression; welcome back after each; tapping the bubble; the screen-time nudge and its snooze;
onboarding's "Keep OJO running" switch. Details: `specs/006-deferred-queue/verification.md`.

All 30 role checkpoints except Assets 2's last two are done (28/30).

## 2. What is left

| Item | Owner | Notes |
|---|---|---|
| Beta release APK | Dev 3 (was Dev 1) | `docs/RELEASE.md`. Needs the signing key (section 4). |
| Beta feedback form + distribution plan | Assets 2 | Checkpoint 5. Measures pop-up timing, interaction rate, non-intrusiveness. |
| Run the campus beta, collect feedback | lead + all | |
| Fixes from the beta | all | Dev 2 tunes OJO's numbers and lines in `lib/domain/` (intervals, retract time, snooze, welcome-back wait, line pools). |
| Demo script + slides | Assets 2 | Checkpoint 6. Class schemas, SDG 3, privacy. |
| Freeze + final APK | Dev 3 (was Dev 1) | Milestone 5. |

Nothing else is assigned. Dev 2 has finished all tasks (checkpoints 1–7 and tasks A–D).

## 3. Daily commands

| Task | Command |
|---|---|
| Analyze + all tests | `dart analyze` · `flutter test` (about 600 tests, ~20 s) |
| Kotlin tests | `cd android; ./gradlew testDebugUnitTest` |
| All at once | `tool\check.ps1` (it hung once on Dev 1's PC; if so, run the three steps above separately) |
| Patrol (emulator) | `patrol test --target patrol_test/<file>.dart --device emulator-5554`, then while it starts: `adb shell appops set com.wijit.wijit SYSTEM_ALERT_WINDOW allow` (Patrol reinstalls the app, which clears it) |
| Progress page | `dart run tool/progress.dart` |

**Reviewing a teammate's PR:** check it out (`gh pr checkout <n>`), run the commands above, review
against `docs/REVIEW_CHECKLIST.md`, comment or merge (squash), then tell them. CI runs analyze,
Flutter tests and Kotlin tests on every PR (~6 min). Never commit to `main` directly.

**Formatter gotcha:** run `dart format <your files>` and `dart fix` only on files you changed. Run
repo-wide they reformat other people's files, and `dart fix` adds `test_api` to `pubspec.yaml`.

## 4. Release builds

- The signing key is **not in the repo** and must never be committed or pasted in chat. Get the
  keystore file and its `android/key.properties` from the lead by a private channel. Without them the
  build is signed with the debug key, which cannot update a phone that has the release build.
- Build: `flutter build apk --release --build-number <N>`. **N must be higher than the last one
  installed** (the test phone has 2009), or Android refuses the install
  (`INSTALL_FAILED_VERSION_DOWNGRADE`).
- For testers: `flutter build apk --release --split-per-abi` and hand out the arm64 file
  (`docs/RELEASE.md`).

## 5. Things that will surprise you

- **TECNO, Infinix, Xiaomi, Oppo, Vivo block apps from starting after a reboot** (vendor
  "Auto-start"). Android sends `BOOT_COMPLETED`, but the phone never starts WIJIT. Fix in #52: opening
  WIJIT once restarts background mode if the user had it on, and Settings shows a tip. On stock Android
  (emulator) the boot restart works by itself.
- **The background brain only runs while "Keep OJO running" is on.** If OJO never peeks, check that
  first (`adb shell dumpsys activity services com.wijit.wijit` should list `OjoService`).
- **Testing with the clock:** to make a nudge due without waiting, move the phone clock forward:
  `adb shell settings put global auto_time 0`, then `adb shell cmd alarm set-time <epoch ms>`.
  **Always** set `auto_time` back to `1` afterwards. Two catches:
  - Screen time can't be tested this way: Android shifts its usage-event times with the clock, so the
    session start moves too. Wait in real time (the shortest preset is 30 min; custom goes down to 10).
  - Moving the clock **backwards** can make a held nudge look older than the last welcome back, so it
    is passed over until the brain restarts. A real clock never goes back.
- **Logs to watch** (`adb logcat | grep BG_`): `BG_BRAIN_STARTED` (brain is running),
  `BG_OVERLAY_EVENT retracted` / `actionTapped` (a bubble showed and left / was tapped).
- **The overlay is invisible to `uiautomator`.** To tap the bubble from a script, screenshot and tap by
  coordinates (the purple pill is `#655497`).
- Moving the emulator clock works for everything except screen time; an emulator has no games, so the
  Patrol tests use `patrol_test/support/pretend_game_gate.dart`.

## 6. Rules that still apply

From `CONTRIBUTING.md` and the constitution: no network, analytics or runtime AI; never store or send
foreground-app data; permissions only after an explanation screen; the overlay never takes focus and
leaves within 12 s; no Flutter imports in `lib/domain/`; the native side reports facts only; keep the
graded widget hierarchies (`MyApp → MaterialApp → MyHomePage → Scaffold`, the speech bubble
`Container → Row → (Text, Button)`, the quick-reminder bar). Roles by number only, never real names.

## 7. Where things are

| What | Where |
|---|---|
| Native bridge (facts) | `android/.../contextgate/`, Dart side `lib/platform/` |
| Overlay window + bubble | `android/.../overlay/OverlayController.kt`, `lib/overlay/overlay_entrypoint.dart` |
| Background service + brain runner | `android/.../background/OjoService.kt`, `lib/background/` |
| OJO's brain (Dev 2) | `lib/domain/`, decisions D1–D32 in `docs/roles/dev2-notes.md` |
| Data (yours) | `lib/data/` |
| Screens | `lib/ui/` (design notes: `docs/UI_REPLICATION.md`) |
| Specs and verification | `specs/NNN-*/` (`verification.md` files record device checks) |
