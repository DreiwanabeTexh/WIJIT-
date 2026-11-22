# Implementation Plan: Installed apps list

**Branch**: `feat/013-installed-apps` | **Spec**: [spec.md](spec.md)

## Summary
A small pure-Dart contract `InstalledApps` (`launchableApps()` -> `List<InstalledApp>`) with a fake and a MethodChannel client on `com.wijit/apps`. Kotlin: `InstalledAppList` (pure: dedupe, sort, drop WIJIT, name fallback, game mark via the existing `GameDetector`) and `InstalledAppsHandler` (queries launcher activities through `PackageManager`, off the main thread). Reuses the launcher-intent `<queries>` entry from spec 004, so no new permission. Kept separate from `ContextGate` so Dev 2's and Dev 3's fakes of the gate are unaffected.

## Constitution check
I test-first; II contract is pure Dart; III Kotlin only reports facts (the list), the user's picks and the rule live in Dart; IV nothing stored or sent; VII no dependency, no new permission.

## Files
```text
lib/platform/installed_app.dart, installed_apps.dart (pure), fake_installed_apps.dart (pure)
lib/platform/method_channel_installed_apps.dart
android/.../apps/InstalledAppList.kt (+ test), InstalledAppsHandler.kt
android/.../MainActivity.kt           (register)
tool/apps_debug.dart                  dev-only: counts and spot checks, no app names printed
```
