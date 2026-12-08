# Privacy and permissions audit (Dev 1)

Date: 2026-12-09 (re-verified pre-beta; initial audit 2026-11-22). Subject: the signed release APK built from `fix/beta-audit-polish` (`app-arm64-v8a-release.apk`, build `2011` / split `versionCode` `4011`, `21.81 MB`, label `WIJIT`, signed `CN=WIJIT Beta`). The claim to prove at the defense: **WIJIT is local-only, collects nothing, and asks for only what each feature needs.**

## 1. It cannot use the internet
The release APK declares **no `INTERNET` permission**, so Android blocks all network access for the app.
```bash
%LOCALAPPDATA%\Android\Sdk\build-tools\36.1.0\aapt2.exe dump permissions build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```
Result: 0 lines with `android.permission.INTERNET` (re-verified 2026-12-09 with `build-tools\36.0.0\aapt2.exe` and `apksigner.bat verify --print-certs` → `CN=WIJIT Beta`, SHA-256 `875bdd8d...c879`). (The debug manifest declares it only so Flutter's development tools can connect; it is not in the release build.) `pubspec.yaml` has no network, analytics, crash-reporting or advertising libraries (`drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `lucide_icons_flutter`; `patrol` is a dev dependency).

## 2. Every permission and why (release APK)
| Permission | Why | When it is asked |
|---|---|---|
| `SYSTEM_ALERT_WINDOW` | show OJO over other apps | progressive flow, after an explanation |
| `PACKAGE_USAGE_STATS` | know which app is in front (game, Quiet Apps) | progressive flow, after an explanation |
| `POST_NOTIFICATIONS` | the keep-watch and alarm notifications | progressive flow, after an explanation |
| `FOREGROUND_SERVICE`, `..._SPECIAL_USE` | opt-in background mode | only when the user turns the switch on |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `VIBRATE`, `USE_FULL_SCREEN_INTENT` | ring alarms and show the full-screen alarm | alarms and medication only |
| `USE_EXACT_ALARM` (Android 13+), `SCHEDULE_EXACT_ALARM` (up to Android 12L) | alarms on time | granted automatically, no prompt |
| `RECEIVE_BOOT_COMPLETED` | re-arm alarms and restore background mode after a reboot | no prompt |
Nothing else: no contacts, location, camera, microphone, storage, SMS, phone or account access. The app list (Quiet Apps) uses the launcher-intent visibility rule, not a broad "see all apps" permission.

## 3. Backups are off (fix made by this audit)
The audit found that `allowBackup` was never set, so Android's default (on) could have copied app data, including alarm titles and medication names, to the user's Google account. The manifest now sets `allowBackup="false"`, `fullBackupContent="false"` and `dataExtractionRules` excluding every domain from cloud backup and device-to-device transfer (`android/app/src/main/res/xml/data_extraction_rules.xml`). Verified in the built APK with `aapt2 dump xmltree --file AndroidManifest.xml`.

## 4. What is stored on the device, and what is not
| Data | Stored? | Where |
|---|---|---|
| Alarms (time, title, message) | yes, until they ring | private app preferences |
| Background mode on/off | yes, one yes/no flag | private app preferences |
| Reminders, notes, meds, events, Quiet Apps picks | yes (spec 001, verified) | local WAL drift database (`wijit.sqlite`), private to the app (`allowBackup="false"`) |
| **Foreground app / game / call / DND facts** | **no** | read on demand, kept in memory only, never saved, logged or sent |
| Installed-apps list | no | built on demand for the screen |
Code check: the only `SharedPreferences` in app code are the two above (`AlarmScheduling.kt`, `OjoService.kt`); there are no file writes in the native code; the facts are never logged.

## 5. Exposed components
Only the launcher `MainActivity` and the boot receiver are intentionally exported (the system must reach them); everything else (services, the alarm screen, the alarm receiver) is not exported. Android's own libraries add one more exported receiver (profile installer) that WIJIT does not use for data.

## 6. Local data layer verification (Dev 3, 2026-11-25)
- **Schema check (`test/data/data_privacy_test.dart`):** inspects live `sqlite_master` and `PRAGMA table_info` across all 10 schema v3 tables (`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `med_dose_logs`, `events`, `quiet_apps`, `settings`; v3 also purges legacy unused settings keys `background_mode_enabled` and `hard_reminders_bypass_dnd`) to prove zero foreground-app observation columns (`foreground_package`, `is_game_likely`, `usage_stats`, `is_in_call`, `is_fullscreen`) exist anywhere in SQLite, and that `PRAGMA foreign_keys = 1`.
- **Deferred queue privacy:** `deferred_queue` stores only a coarse `SuppressionReason` enum (`game`, `fullscreenVideo`, `call`, `dnd`, `quietApp`), never the foreground package name. `quiet_apps` stores only packages explicitly picked by the user; the full launchable-app list from Spec 013 is never persisted.
- **No network/analytics in data & view-models (`test/data/data_privacy_test.dart` + `test/data/data_purity_test.dart`):** scans every Dart file in `lib/data/` and every `lib/ui/**/*_view_model.dart` for zero network/HTTP/analytics imports, and enforces pure Dart (no Flutter/`dart:ui`) across all pure-Dart contract, model, repository, fake, feature, and DB files (`local_database_opener.dart` is the sole file using `path_provider` for the app documents path).
- **No sensitive logging (`lib/app_data.dart`):** startup errors log only the Dart exception type (`APP_DATA_UNAVAILABLE <Type>`), never reminder, note, or medication contents.

## What this audit does not cover
A network-traffic capture on a device (not needed while the `INTERNET` permission is absent) and other phone makers' system apps.

Repeat this audit before the beta release and again before the defense (commands above).
