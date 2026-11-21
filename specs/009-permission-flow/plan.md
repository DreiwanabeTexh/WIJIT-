# Implementation Plan: Progressive Permission Flow

**Branch**: `feat/009-permission-flow` | **Date**: 2026-11-21 | **Spec**: [spec.md](spec.md)

## Summary
A `PermissionViewModel` (ChangeNotifier, MVVM) built on `ContextGate` holds the two permission states plus the "explaining" and "waiting for settings" steps. It never requests on its own. Minimal screens (`PermissionsSection`, `PermissionExplanationPage`) render it, and a minimal app shell (`MyApp -> MaterialApp -> MyHomePage -> Scaffold`) hosts them plus a "Show OJO" test button. `lib/main.dart` wires the real `MethodChannelContextGate`. No new dependency.

## Technical Context
Dart 3.12 / Flutter 3.44. Testing: `flutter test` with `FakeContextGate` (view-model and widgets); device check with `adb` screenshots and `appops`.

## Constitution Check
| Rule | Status |
|---|---|
| I Test-first | tasks name the failing test first |
| II Pure domain | view-model lives in `lib/ui/`, uses only the pure `ContextGate` interface; nothing added to `lib/domain/` |
| III Thin native | no native changes |
| IV Local/private | pass |
| VI Progressive permissions | this spec implements it |
| VII Simplicity | no new dependency; reuses spec 004/005 |
| VIII Course widgets | shell keeps `MyApp -> MaterialApp -> MyHomePage -> Scaffold`; the bubble placeholder keeps its hierarchy |

## Structure
```text
lib/ui/onboarding/permission_view_model.dart
lib/ui/onboarding/permission_screens.dart      PermissionsSection + PermissionExplanationPage
lib/main.dart                                  MyApp(gate) -> MaterialApp -> MyHomePage -> Scaffold
test/ui/onboarding/permission_view_model_test.dart
test/ui/onboarding/permission_screens_test.dart
test/widget_test.dart                          replaces the counter template test
```
