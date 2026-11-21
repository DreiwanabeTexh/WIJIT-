# Implementation Plan: Background Service

**Branch**: `feat/011-background-service` | **Date**: 2026-11-21 | **Spec**: [spec.md](spec.md)

## Summary
A foreground `OjoService` (type `specialUse`) holds a headless `FlutterEngine` running `backgroundMain` (`lib/background/background_entrypoint.dart`). The engine gets the same `ContextGateHandler` as the UI engine, so background Dart can call `showOverlay` and receive bubble events. To make that safe with two engines, the bubble owner becomes a process-wide singleton (`OverlayController`) with a list of listeners, and a handler unregisters itself when its engine goes away (replacing spec 005's "last registered wins" shortcut). The contract gains `startBackground`, `stopBackground`, `isBackgroundRunning`.

## Technical Context
Dart 3.12 / Flutter 3.44; Kotlin. No new dependency. Tests: `flutter test` (fake, channel client, `DemoNudger`); `./gradlew test` unchanged; device checks with `adb` (`dumpsys activity services`, notifications, screenshots, recents swipe).

## Constitution Check
| Rule | Status |
|---|---|
| I Test-first | tasks name tests first |
| II Pure domain | contract additions are pure Dart; the entrypoint lives in `lib/background/` |
| III Thin native | service hosts the engine and notification only; no decisions in Kotlin |
| IV Local/private | no network; nothing stored |
| V Non-intrusive | unchanged; one bubble, 8-12 s, never focusable |
| VI Progressive permissions | opt-in switch; nothing starts by itself |
| VII Simplicity | no new dependency; reuses spec 004/005 |

## Design notes
- **Manifest**: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `POST_NOTIFICATIONS`; `<service android:name=".background.OjoService" android:exported="false" android:foregroundServiceType="specialUse">` with the special-use subtype property.
- **Debug-only nudge**: `startBackground` accepts an optional `demoNudgeInSeconds` argument on the raw channel; the app never sends it, only `tool/background_debug.dart` does. No exported component is added for testing.
- **Idempotent start**: the service keeps one engine; a second start only re-posts the notification.

## Structure
```text
lib/platform/context_gate.dart / fake / method channel   + startBackground, stopBackground, isBackgroundRunning
lib/background/background_entrypoint.dart                backgroundMain + DemoNudger
lib/main.dart                                            "Keep OJO running" switch; imports the entrypoint
tool/background_debug.dart                               start / stop / nudge in 20 s
android/.../overlay/OverlayController.kt                 singleton + listeners
android/.../contextgate/ContextGateHandler.kt            register/unregister, background methods
android/.../background/OjoService.kt                     foreground service + headless engine
android/app/src/main/AndroidManifest.xml                 permissions + service
```
