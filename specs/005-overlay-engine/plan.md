# Implementation Plan: Corner Overlay Engine

**Branch**: `feat/005-overlay-engine` | **Date**: 2026-11-21 | **Spec**: [spec.md](spec.md)

## Summary

Build the hybrid from ADR-0001: a Kotlin `OverlayController` owns a `WindowManager` window (`TYPE_APPLICATION_OVERLAY`, `FLAG_NOT_FOCUSABLE`, translucent, bottom corner) that hosts a `FlutterView` backed by a second `FlutterEngine`, created on show and destroyed on leave. The overlay's Dart entrypoint (`overlayMain`) asks native for the request over a private channel, draws a placeholder bubble (`Container -> Row -> (Text, Button)`), and reports taps back. A pure-Kotlin `OverlayLifecycle` owns the timing rules so they are unit-tested without real time. The existing `showOverlay` / `hideOverlay` methods of the spec 004 channel now do real work, and a new `overlayEvent` call (native to Dart) feeds a `Stream<OverlayEvent>` on `ContextGate`.

## Technical Context

**Language/Version**: Dart 3.12 / Flutter 3.44; Kotlin
**Primary Dependencies**: none new (Flutter embedding + Android framework only)
**Storage**: N/A
**Testing**: `flutter test` (event stream, fake, placeholder widget); `./gradlew test` (OverlayLifecycle with a fake scheduler); on-device check with screenshots and `dumpsys`
**Target Platform**: Android (physical Android 15 phone)
**Constraints**: never focusable; never longer than 12 s; engine destroyed on leave; no network

## Constitution Check

| Rule | Status |
|---|---|
| I. Test-first | Pass: tasks name the failing test first |
| II. Pure domain | Pass: `OverlayEvent` is pure Dart; the overlay entrypoint lives in `lib/overlay/`, not `lib/domain/` |
| III. Thin native | Pass: native shows/hides and reports events; it decides nothing (the retract time is a display rule, required by constitution V) |
| IV. Local/private | Pass |
| V. Non-intrusive | Pass: non-focusable, translucent, bottom corner, retract 8 to 12 s, hard cap 12 s |
| VI. Progressive permissions | Pass: no permission without it; refusal instead of asking |
| VII. Simplicity | Pass: no new dependency |
| VIII. Course widgets | Pass: placeholder bubble keeps `Container -> Row -> (Text, Button)` |

## Design notes

- **Channels**: `com.wijit/context_gate` (main engine; existing) gains native-to-Dart `overlayEvent`; `com.wijit/overlay` (overlay engine only) has `getRequest` and `action`.
- **Entrypoint**: `DartEntrypoint(bundlePath, "package:wijit/overlay/overlay_entrypoint.dart", "overlayMain")`. `lib/main.dart` imports that library once so it survives release tree-shaking.
- **Lifecycle** (`OverlayLifecycle`): `show()` attaches (replacing any current one) and schedules the retract; `hide()` cancels it; whoever fires first wins, so exactly one end-event is sent.
- **Not in this spec**: running with the app fully closed (needs a foreground service and a headless Dart host).

## Project Structure

```text
lib/platform/overlay_event.dart                      pure Dart enum
lib/platform/context_gate.dart                       + Stream<OverlayEvent> overlayEvents
lib/platform/fake_context_gate.dart                  + emitOverlayEvent
lib/platform/method_channel_context_gate.dart        + receives overlayEvent
lib/overlay/overlay_entrypoint.dart                  overlayMain + PlaceholderBubble
lib/main.dart                                        + one import (keeps entrypoint in release)
tool/overlay_debug.dart                              dev-only screen with a "show OJO" button
android/.../overlay/OverlayLifecycle.kt              pure timing rules
android/.../overlay/OverlayController.kt             window + engine
android/.../contextgate/ContextGateHandler.kt        showOverlay / hideOverlay / events
```
