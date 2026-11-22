# Privacy and permissions audit (Dev 1)

Date: 2026-11-22. Subject: the signed release APK built from `main` (`app-arm64-v8a-release.apk`, 17.2 MB). The claim to prove at the defense: **WIJIT is local-only, collects nothing, and asks for only what each feature needs.**

## 1. It cannot use the internet
The release APK declares **no `INTERNET` permission**, so Android blocks all network access for the app.
```bash
%LOCALAPPDATA%\Android\Sdk\build-tools\36.1.0\aapt2.exe dump permissions build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```
Result: 0 lines with `android.permission.INTERNET`. (The debug manifest declares it only so Flutter's development tools can connect; it is not in the release build.) `pubspec.yaml` has no network, analytics, crash-reporting or advertising libraries (drift, sqlite3_flutter_libs, path_provider, path; patrol is a dev dependency).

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
| Reminders, notes, meds, events, Quiet Apps picks | yes (spec 001, being built) | local drift database, private to the app |
| **Foreground app / game / call / DND facts** | **no** | read on demand, kept in memory only, never saved, logged or sent |
| Installed-apps list | no | built on demand for the screen |
Code check: the only `SharedPreferences` in app code are the two above (`AlarmScheduling.kt`, `OjoService.kt`); there are no file writes in the native code; the facts are never logged.

## 5. Exposed components
Only the launcher `MainActivity` and the boot receiver are intentionally exported (the system must reach them); everything else (services, the alarm screen, the alarm receiver) is not exported. Android's own libraries add one more exported receiver (profile installer) that WIJIT does not use for data.

## What this audit does not cover
A network-traffic capture on a device (not needed while the permission is absent), other phone makers' system apps, and the final data layer (Dev 3), which must keep to "local only" and is checked in its own review.

Repeat this audit before the beta release and again before the defense (commands above).
