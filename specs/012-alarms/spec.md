# Feature Specification: Alarms that ring with the app closed (and background mode after a reboot)

**Feature Branch**: `feat/012-alarms`

**Created**: 2026-11-22

**Status**: Implemented (see verification.md)

**Input**: Gap found after spec 011: alarms and medication reminders must fire on time when the phone is locked, idle or rebooted, not only while the app is open. Lead's decisions (2026-11-22): clock-style alarm (sound, full-screen over the lock screen) for **alarms and medication only**; no extra permission prompt; re-arm after a reboot; soft nudges stay as the OJO bubble. Also restore background mode (spec 011) after a reboot if the user had it on.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - An alarm rings on time with the phone locked (Priority: P1)

The app schedules an alarm for a time. When that time comes, even with the app closed, the screen off and the phone idle, the phone rings and vibrates, and a full-screen alarm shows the title with Stop and Snooze.

**Why this priority**: A medication alarm that does not fire defeats the SDG 3 purpose.

**Independent Test**: Schedule an alarm 1 minute ahead, close the app, lock the phone, wait; it rings within a few seconds of the time and shows over the lock screen.

**Acceptance Scenarios**:
1. **Given** an alarm is scheduled and the app is closed, **When** the time arrives, **Then** the phone rings and vibrates and the alarm screen shows the title and message.
2. **Given** the alarm is ringing, **When** the user taps Stop, **Then** the sound and vibration stop and the screen closes.
3. **Given** the alarm is ringing, **When** the user taps Snooze, **Then** it stops and rings again after the snooze time (5 minutes).
4. **Given** Do Not Disturb is on, **When** an alarm or medication fires, **Then** it still rings (alarm sound category).
5. **Given** nobody touches it, **When** 2 minutes pass, **Then** it stops by itself (no endless ringing).

### User Story 2 - Alarms survive a reboot (Priority: P1)

After the phone restarts, alarms that were scheduled for the future are scheduled again automatically. An alarm whose time passed while the phone was off and was missed by at most 30 minutes rings right away; older missed alarms are dropped.

**Independent Test**: Schedule an alarm, reboot, check it is scheduled again and rings on time.

**Acceptance Scenarios**:
1. **Given** a future alarm was scheduled, **When** the phone reboots, **Then** the alarm is scheduled again for the same time.
2. **Given** an alarm time passed within the last 30 minutes while the phone was off, **When** the phone boots, **Then** it rings now.
3. **Given** an alarm time passed more than 30 minutes ago, **When** the phone boots, **Then** it is dropped and nothing rings.

### User Story 3 - Manage alarms from the app (Priority: P1)

The app (Dart) can schedule, cancel and list alarms through a simple contract, and learns when an alarm rang, was stopped or was snoozed. The logic that decides *which* alarms exist (and repeats) is Dev 2/Dev 3's; this feature only rings them reliably.

**Acceptance Scenarios**:
1. **Given** an alarm request (id, time, title, message, kind), **When** the app schedules it, **Then** it appears in the pending list.
2. **Given** a pending alarm, **When** the app cancels it, **Then** it no longer rings and is not in the list.
3. **Given** the app is running, **When** an alarm rings, is stopped or is snoozed, **Then** the app receives an event with the alarm id.
4. **Given** scheduling the same id again, **Then** it replaces the earlier one.

### User Story 4 - Background mode comes back after a reboot (Priority: P2)

If background mode (spec 011) was ON before a reboot, it starts again after boot. If it was off, nothing starts.

**Acceptance Scenarios**:
1. **Given** background mode was on, **When** the phone reboots, **Then** the keep-watch service runs again after boot.
2. **Given** it was off or the user turned it off, **When** the phone reboots, **Then** nothing starts.

### Edge Cases
- **Do Not Disturb:** the alarm still rings (alarm category), but Android suppresses the full-screen alarm screen while DND is on; only the sound and the notification (with Stop and Snooze) show, and the 2-minute auto-stop applies.
- Time in the past when scheduling: refused with a clear reason (the app decides what to do).
- Notifications permission denied: the alarm still rings (service plays sound); the notification may be hidden by Android.
- Full-screen display not allowed on this phone: the alarm still rings and a heads-up notification with Stop/Snooze shows instead.
- Two alarms at the same time: both ring as separate alarms; the latest shown is the full screen, both stoppable from notifications.
- The app is force-stopped by the user: Android cancels alarms; they come back the next time the app opens (the app re-sends them).
- Phone time zone or clock changes: alarms are stored as absolute times (documented limit); the app re-sends them on open.

## Requirements *(mandatory)*

- **FR-001**: The system MUST schedule an alarm for an absolute time that fires exactly on time even in deep sleep, without asking the user to grant anything (it uses the exact-alarm permission that Android grants automatically at install on Android 13+).
- **FR-002**: When it fires, the system MUST play a looping alarm sound with vibration, using the alarm sound category so Do Not Disturb's alarm exception lets it through, and MUST show a full-screen alarm over the lock screen with the title, message, Stop and Snooze.
- **FR-003**: An alarm that nobody touches MUST stop by itself after 2 minutes.
- **FR-004**: Snooze MUST reschedule the same alarm 5 minutes later.
- **FR-005**: Pending alarms MUST be stored on the device so they can be rescheduled without the app running.
- **FR-006**: After a reboot the system MUST reschedule future alarms, ring alarms missed by up to 30 minutes at once, and drop older ones.
- **FR-007**: The Dart contract MUST allow schedule, cancel, list pending, and a stream of alarm events (rang, stopped, snoozed); scheduling an existing id replaces it.
- **FR-008**: Scheduling a time in the past MUST be refused with a clear error.
- **FR-009**: Only alarms and medication use this path; soft nudges keep using the OJO bubble (no sound, no full screen).
- **FR-010**: A fake scheduler MUST exist so the logic built on top (Dev 2, Dev 3) is tested without a device.
- **FR-011**: If background mode was on before a reboot, it MUST start again after boot; if off, nothing starts. Persisted only as a yes/no flag.
- **FR-012**: Nothing leaves the device; alarm data (title/message) stays in local storage only.

### Key Entities
- **Alarm request**: id, time, title, message, kind (alarm or medication).
- **Alarm event**: alarm id plus rang, stopped or snoozed.
- **Stored alarm**: the request kept on the device for rescheduling.

## Success Criteria *(mandatory)*
- **SC-001**: On the phone, a scheduled alarm rings within 5 seconds of its time with the app closed and the screen off, in 3 of 3 trials.
- **SC-002**: Stop silences it within 1 second; Snooze rings again 5 minutes later (checked with a short snooze in the debug tool).
- **SC-003**: After a reboot (emulator), a future alarm is scheduled again and rings on time; a 10-minute-old missed one rings at once; a 2-hour-old one does not.
- **SC-004**: With Do Not Disturb on, the alarm still rings.
- **SC-005**: Scheduling, cancelling and the reboot plan are covered by automated tests that need no device.

## Assumptions
- Uses Android's alarm-clock scheduling (`setAlarmClock`: exact, wakes the phone, Doze-exempt); Android shows its alarm icon in the status bar while an alarm is pending (acceptable for alarms and medication). **Correction found on a real phone:** on Android 12+ even `setAlarmClock` needs an exact-alarm permission. The app declares `USE_EXACT_ALARM` (auto-granted at install on Android 13+, no prompt) and `SCHEDULE_EXACT_ALARM` up to Android 12L. Fine for the closed campus APK; Google Play restricts `USE_EXACT_ALARM` to alarm and calendar apps.
- Repeating alarms are handled by the app: it schedules the next occurrence when it sees the "rang" event or when it opens (Dev 2/Dev 3 logic). This feature rings one-shot alarms.
- Full-screen alarms use the full-screen-intent permission; where Android withholds it, the heads-up fallback applies.
- Distribution is a closed campus APK, not the Play Store.
- Dev 1 owns this native feature; Dev 3 and Dev 2 use only the Dart contract.
