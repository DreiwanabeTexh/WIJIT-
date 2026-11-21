# Feature Specification: Background Service (OJO keeps watch when the app is closed)

**Feature Branch**: `feat/011-background-service`

**Created**: 2026-11-21

**Status**: Implemented (see verification.md)

**Input**: Follow-up from spec 005's verification: the bubble only works while the app is open. Reminders must fire when the app has been closed, so OJO needs a background component that keeps Dart code alive and can show the bubble. Approved by the lead (2026-11-21): use a foreground service.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - OJO still appears after I close the app (Priority: P1)

The user turns on "Keep OJO running in the background", then closes the app (swipes it away). Later, when something is due, OJO's bubble still appears over whatever app they are using.

**Why this priority**: Without this, reminders only work while the app is open, which defeats the product.

**Independent Test**: Turn it on, swipe the app away, wait; a test nudge scheduled before closing appears over another app after the delay.

**Acceptance Scenarios**:
1. **Given** background mode is on and the app is swiped away, **When** a scheduled nudge time arrives, **Then** the bubble appears over the current app.
2. **Given** background mode is on, **When** the user looks at their notifications, **Then** a small notification says OJO is keeping watch (Android requires this).
3. **Given** background mode is on, **When** the app is reopened, **Then** it shows background mode as on.

### User Story 2 - Turn it off (Priority: P1)

The user can turn background mode off at any time. The notification disappears, OJO's background code stops, and nothing more is shown from the background.

**Acceptance Scenarios**:
1. **Given** background mode is on, **When** the user turns it off, **Then** the notification goes away and no bubble appears from the background afterwards.
2. **Given** it is off, **When** the app is closed, **Then** nothing keeps running.

### User Story 3 - A home for the brain (Priority: P2)

The background Dart code is a clearly marked place where OJO's logic (scheduler, state machine, suppression) will run. Today it only runs a test nudge.

**Acceptance Scenarios**:
1. **Given** background mode starts, **When** the test nudge delay is given, **Then** exactly one bubble is requested after that delay, and none is requested without it.

### Edge Cases
- Starting twice does not create two background engines or two notifications.
- Stopping when nothing runs does nothing.
- The app UI and the background service both use the bubble: only one bubble exists at a time (spec 005 rule).
- The overlay permission is missing: the background request is refused with the same clear reason, no crash.
- Android stops the service (low memory): it is restarted by the system when possible; no crash loop.
- Notifications permission denied (Android 13+): the service still runs; the notification may be hidden by the system.

## Requirements *(mandatory)*

- **FR-001**: The app MUST offer start, stop and "is it running" for background mode through the context gate contract.
- **FR-002**: While background mode is on, a foreground service MUST run and show an ongoing notification that opens the app.
- **FR-003**: While it runs, Dart code MUST be alive without the app's screen, and MUST be able to show the bubble through the same overlay engine as spec 005.
- **FR-004**: Starting an already running service MUST NOT create a second engine or notification.
- **FR-005**: Stopping MUST remove the notification, destroy the background engine and stop the service.
- **FR-006**: Only one bubble exists at a time, whether requested from the app screen or from the background.
- **FR-007**: Bubble events (tapped, retracted) MUST reach whichever Dart side is listening (screen and background).
- **FR-008**: Background mode MUST be opt-in; nothing starts it without the user (no auto-start, no boot start in this spec).
- **FR-009**: The background Dart entrypoint MUST be testable with `FakeContextGate` and no device.
- **FR-010**: No network use and no new data leaves the device.

### Key Entities
- **Background mode**: on or off, visible in the app.
- **Background engine**: the Dart runtime that lives while the service runs.
- **Keep-watch notification**: the ongoing notification required by Android.

## Success Criteria *(mandatory)*
- **SC-001**: On the phone, with the app swiped away, a test nudge arrives within 3 seconds of its scheduled time in 3 of 3 trials.
- **SC-002**: After stopping, the notification is gone and the service no longer appears in the running services list.
- **SC-003**: Starting twice leaves exactly one service instance.
- **SC-004**: The extra memory used while background mode is idle is measured and recorded (target: under about 60 MB in a release build).
- **SC-005**: The background entrypoint's logic passes automated tests in under 2 seconds with no device.

## Assumptions
- Android 14+ requires a foreground service type; "special use" fits (a reminder companion that shows an overlay), and is fine for a campus APK (not for Play Store as is).
- Notifications permission (Android 13+): verification showed the keep-watch notice is hidden without it, so it was added as a third permission in the progressive flow (spec 009 pattern: explanation, then the app's notification settings, re-check on return).
- Auto-start at boot and surviving force-stop are out of scope.
- The test nudge is a development aid (started through the debug tool); real reminders come from Dev 2's scheduler later.
- This standing engine costs memory the on-demand bubble engine did not (ADR-0001); it is opt-in and measured here.
