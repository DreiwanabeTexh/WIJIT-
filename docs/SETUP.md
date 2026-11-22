# SETUP: get your machine ready (everyone)

Do this once after cloning. Total: about 30 minutes plus downloads. When every check in "Verify" passes, go to your role file in `docs/roles/`.

## 1. Install
| Tool | Version | Needed by |
|---|---|---|
| Flutter SDK | 3.44+ (Dart 3.12+) | everyone |
| Android Studio (for the Android SDK, emulator and `adb`) | current stable | everyone (Dev 1 and Dev 2 need it most) |
| Git + GitHub access to this repo | any | everyone |
| An AI coding agent (Claude Code or Codex CLI) | any | everyone |
| A real Android phone + USB cable | Android 8+ | **Dev 1 (strongly recommended)**, anyone testing the overlay |

## 2. Environment variables (Windows)
1. Set `ANDROID_HOME` to the Android SDK folder (default `%LOCALAPPDATA%\Android\Sdk`).
2. Add `%ANDROID_HOME%\platform-tools` to `PATH` so `adb` works.
3. Add `%LOCALAPPDATA%\Pub\Cache\bin` to `PATH` (for the Patrol CLI).
4. Set `PATROL_ANALYTICS_ENABLED=false`.
5. Close and reopen your terminal.
6. Install the Patrol CLI: `dart pub global activate patrol_cli`.
7. Run `flutter doctor` and fix anything marked with an X for Android.

## 3. Get the project running
```bash
git clone https://github.com/DreiwanabeTexh/WIJIT-.git
cd WIJIT-
flutter pub get
```

## 4. Verify (all must pass)
| Check | Command | Expected |
|---|---|---|
| Flutter sees Android | `flutter doctor` | no errors under Android toolchain |
| A device is connected | `adb devices` | an emulator or phone listed as `device` |
| Static analysis | `dart analyze` | no issues |
| Tests | `flutter test` | all pass |
| App launches | `flutter run` | the counter template app appears on the device |

If you only write pure Dart (Dev 2, Dev 3), `dart analyze` and `flutter test` passing is enough to start. You still need an emulator or phone later (Dev 2 for checkpoint 7, Dev 3 for checkpoint 5).

## 5. Using a real phone (Dev 1, and anyone testing the overlay)
1. On the phone: Settings → About phone → tap **Build number** 7 times to enable Developer options.
2. Developer options → turn on **USB debugging**.
3. Plug in the phone and accept the "Allow USB debugging" prompt.
4. `adb devices` should list it. Then `flutter run`.
5. For the overlay later: Settings → Apps → WIJIT → **Display over other apps** (Dev 1's permission flow will ask for this).

## 6. Patrol end-to-end tests (verified 2026-11-21 on the Pixel 8 emulator, Android 17)
Tests live in `patrol_test/`: `app_smoke_test.dart` (app launches) and `overlay_test.dart` (grants the overlay permission through the app's own flow with native automation, then checks the bubble retracts in 8 to 12 s and the app is told).

```bash
# start the emulator once (headless is fine), wait for it to boot
%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe -avd Pixel_8 -no-window -no-audio -no-snapshot
# run (PATROL_ANALYTICS_ENABLED=false, ANDROID_HOME set, patrol_cli on PATH)
patrol test --target patrol_test/overlay_test.dart --device emulator-5554
```
Notes:
- Patrol uninstalls the app after a run, so you cannot pre-grant permissions with `adb`; the overlay test grants through the UI. The settings text ("Allow display over other apps", the app name `wijit`) can differ on other Android versions or manufacturers; adjust the constants at the top of the test.
- `patrol_test/test_bundle.dart` is generated and git-ignored.
- **If Patrol hangs at startup** ("UiAutomation ... connectWithTimeout" in the log), a stale automation session is stuck: stop the run, `adb -s emulator-5554 reboot`, wait for boot, run again. Running `adb shell uiautomator dump` just before a Patrol run can trigger this.

## 7. Common problems
| Symptom | Fix |
|---|---|
| `adb: command not found` | `platform-tools` is not on `PATH`; redo step 2 and reopen the terminal |
| `flutter doctor` says Android licenses not accepted | `flutter doctor --android-licenses` |
| `patrol: command not found` | `%LOCALAPPDATA%\Pub\Cache\bin` is not on `PATH` |
| Phone not listed in `adb devices` | re-plug, enable USB debugging, accept the prompt, try another cable |
| drift generated files missing or outdated | `dart run build_runner build --delete-conflicting-outputs` |

## 8. Daily workflow
1. `git checkout main && git pull`
2. `git checkout -b feat/NNN-short-name` (use your spec's number from `ROADMAP.md`)
3. Work through your checkpoints (test first). Commit small.
4. Before opening a pull request: `dart format .`, `dart analyze`, `flutter test`.
5. Open a pull request; your review partner (see `docs/roles/README.md`) reviews it. Never commit to `main` directly.

## Run every check with one command
Before opening a pull request, run the same checks CI runs: `tool\check.ps1` (Windows) or `tool/check.sh` (macOS/Linux/Git Bash). Add `-SkipKotlin` / `--skip-kotlin` to skip the slower Kotlin tests. It ends with `ALL CHECKS PASSED` when everything is green.
