# SETUP: get your machine ready (everyone)

Do this once after cloning. Total: about 30 minutes plus downloads. When every check in "Verify" passes, go to your role file in `docs/roles/`.

## 1. Install
| Tool | Version | Needed by |
|---|---|---|
| Flutter SDK | 3.44+ (Dart 3.12+) | everyone |
| Android Studio (for the Android SDK, emulator and `adb`) | current stable | everyone (Dev 1 and Dev 2 need it most) |
| Git + GitHub access to this repo | any | everyone |
| An AI coding agent (Claude Code or Codex CLI) | any | everyone (Dev 2: see the low-AI rule in the role file) |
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

## 6. Optional: the first Patrol run
Patrol is wired in (`patrol_test/app_smoke_test.dart`) but the first emulator run has not been verified yet. Whoever gets it working first (probably Dev 1) should write the exact steps that worked at the bottom of this file.

```bash
patrol test
```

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

## Open items for the lead (Karl)
- Confirm the constitution in `.specify/memory/constitution.md` (still marked "pending lead confirmation").
- Fill in the "Assigned to" line in each role file in `docs/roles/`.
