# Implementation Plan: Alarms + background mode after reboot

**Branch**: `feat/012-alarms` | **Spec**: [spec.md](spec.md)

## Summary
A pure-Dart `AlarmScheduler` contract (schedule, cancel, pending, events) with a fake and a MethodChannel client on `com.wijit/alarms`. Native Kotlin: `AlarmStore` (JSON in SharedPreferences, pure plan-after-boot logic unit tested), scheduling with `AlarmManager.setAlarmClock` (exact, Doze-exempt, no permission), `AlarmReceiver` -> `AlarmRingService` (foreground, looping ALARM-usage sound + vibration, full-screen notification to `AlarmActivity` with Stop/Snooze, 2-minute auto stop), `BootReceiver` (re-arm alarms, restart background mode if its flag was on). The handler is registered on both engines (screen and background service).

## Technical context
Dart 3.12 / Flutter 3.44; Kotlin. No new dependency. Tests: `flutter test` (contract, fake, client), `./gradlew test` (store and boot plan), device checks with adb on the phone and the emulator (reboot).

## Constitution check
I test-first (tasks name tests). II contract is pure Dart. III Kotlin rings and reports; Dart decides what exists. IV local only. V soft nudges unchanged (bubble); alarms are explicitly the hard path. VI no extra permission prompt; full-screen/notification degrade gracefully. VII no dependency.

## Files
```text
lib/platform/alarm_request.dart, alarm_event.dart, alarm_scheduler.dart (pure Dart)
lib/platform/fake_alarm_scheduler.dart (pure Dart)
lib/platform/method_channel_alarm_scheduler.dart
android/.../alarms/AlarmStore.kt (+ test), AlarmScheduling.kt, AlarmReceiver.kt, AlarmRingService.kt,
                   AlarmActivity.kt, BootReceiver.kt, AlarmChannelHandler.kt
android/.../background/OjoService.kt   (persist the on/off flag; register the alarm handler)
android/.../MainActivity.kt            (register the alarm handler)
AndroidManifest.xml                    (receivers, service, activity, permissions)
tool/alarm_debug.dart                  dev-only: schedule in N seconds, cancel, list
```
