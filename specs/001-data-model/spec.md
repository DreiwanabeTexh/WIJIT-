# Feature Specification: Local Data Model, Repositories, and Screen View-Models

**Feature Branch**: `feat/001-data-model`

**Created**: 2026-11-22

**Status**: Draft (Checkpoint 1 in progress — interfaces open to adjustment with Dev 2 and Assets 1 before locking Checkpoint 2)

**Input**: User description: "Spec 001: drift data model and repositories for reminders, reminder_instances, deferred_queue, notes, timers, meds, events, quiet_apps and settings, 100% local, with in-memory fakes for tests and one fake view-model per screen. Use feature number 001 and short name data-model. Source: docs/ARCHITECTURE.md (Data model)."

## User Scenarios & Testing *(mandatory)*

The direct consumers of this feature are the rest of the app (OJO's scheduling and suppression logic, and every in-app screen) and the teammates building them (Dev 2 and Assets 1). End users benefit because every reminder, note, alarm, timer, medication, event, quiet-app preference, deferred nudge, and setting is stored locally on the device and survives app restarts.

### User Story 1 - Unblock Dev 2 and Assets 1 with in-memory fakes first (Priority: P1)

Before any persistent local storage is wired up, Dev 2 can build and test OJO's scheduler and deferred queue against repository contracts backed by in-memory fakes, and Assets 1 can build and test the Sanctuary hub plus the notes, alarm, timer, meds, and events screens against pre-seeded fake view-models. Every contract uses the exact same interface that the real storage layer and real view-models will later implement.

**Why this priority**: Dev 2 (Specs 002, 006) and Assets 1 (Specs 007, 008 screens) are blocked until these interfaces and fakes exist. Delivering fakes first allows all three streams to work in parallel without waiting on persistent storage setup.

**Independent Test**: Run automated tests on a laptop with no device that exercise every repository interface via its in-memory fake (create, read, update, delete, due/upcoming queries, queue ordering/expiry) and every screen view-model fake (initial seeded data, mutations, and change notifications).

**Acceptance Scenarios**:

1. **Given** an in-memory reminder repository, **When** reminders and scheduled occurrences are created, toggled, queried for what is due at a given time, or updated with an outcome (shown, acted, snoozed, retracted, suppressed, dismissed), **Then** all results reflect the exact given timestamp with no reliance on wall-clock time.
2. **Given** an in-memory deferred queue repository, **When** suppressed soft nudges are queued, inspected in FIFO order, resurfaced, dismissed, expired, or cleared, **Then** pending counts and queue order remain consistent and no foreground app package identifier is ever stored.
3. **Given** in-memory repositories for notes, timers, medications, events (including yearly birthdays), quiet apps, and settings, **When** records are created, updated, queried, or deleted, **Then** each repository enforces its ordering, filtering, and validation rules identically to how persistent storage will behave.
4. **Given** the six fake view-models (hub, notes, alarm, timer, meds, events), **When** Assets 1 attaches a screen or widget test to each view-model and invokes its actions, **Then** realistic initial data is available, actions update state predictably, and UI listeners are notified on every state change.
5. **Given** the data model and repository contracts, **When** OJO's domain logic imports them, **Then** no UI framework or platform dependency is pulled into the pure domain layer.

---

### User Story 2 - Persist all nine data types locally on device (Priority: P2)

All reminders, reminder instances, deferred nudges, notes, timers, medications, events (including birthdays), quiet-app entries, and app settings are stored in a local on-device database with zero network traffic, zero analytics, and zero cloud sync.

**Why this priority**: Persistent storage is required so user data survives app closure and restarts, but fakes (US1) must land first so teammates are never blocked.

**Independent Test**: Run the exact same repository contract test suite used for US1 against a real local database running in memory, confirming 100% behavioral parity across all nine tables.

**Acceptance Scenarios**:

1. **Given** a fresh local database, **When** all repository contract tests run against the persistent repository implementations, **Then** every create, read, update, delete, ordering, expiry, and due-item test passes identically to the in-memory fakes.
2. **Given** settings have never been saved before, **When** settings are read, **Then** safe defaults are returned (including an overlay retract duration within the 8 to 12 second limit).
3. **Given** an event marked as a yearly birthday on February 29, **When** upcoming events are queried in a non-leap year, **Then** the birthday still surfaces on February 28 instead of being skipped or causing an error.

---

### User Story 3 - Connect screens to real repositories with zero screen changes (Priority: P2)

Each of the six screen view-models (hub, notes, alarm, timer, meds, events) is backed by the repository interfaces instead of hard-coded fake data while preserving the exact public interface established in US1.

**Why this priority**: Keeps UI screens decoupled from persistence so Assets 1 never edits screens when switching from fake data to real storage.

**Independent Test**: Run the same view-model behavioral tests against both the fake view-models and the repository-backed view-models and verify both satisfy the identical public interface.

**Acceptance Scenarios**:

1. **Given** a screen built against any view-model contract from US1, **When** its fake view-model is swapped for the repository-backed view-model, **Then** the screen compiles and functions without changing widget code.
2. **Given** a user adds, edits, toggles, or deletes an item through any real view-model, **When** the view-model refreshes from its repository, **Then** the change is reflected and listeners are notified.

---

### User Story 4 - Share local storage safely across UI and background engines and survive restarts (Priority: P3)

Because the app screen and the background keep-watch service run in two separate runtimes within the same app process, writes made in one runtime (such as the user adding a reminder in the app, or the background scheduler queuing a suppressed nudge) are safely visible to the other runtime without corruption or locking failures, and all stored data survives a full app restart.

**Why this priority**: Essential for end-to-end reliability when background mode is on, built once persistent repositories (US2) and real view-models (US3) are ready.

**Independent Test**: Open two independent database connections to the same local file (simulating the UI and background engines), write from one and read from the other under concurrent activity, then close both, reopen a fresh connection, and verify all records remain intact.

**Acceptance Scenarios**:

1. **Given** the app screen saves a new reminder or edits Quiet Apps, **When** the background service reads from storage immediately afterward, **Then** it sees the updated records without locking errors.
2. **Given** the background service enqueues a suppressed soft nudge into the deferred queue, **When** the user opens or resumes the Sanctuary hub, **Then** the deferred nudge appears in the queue.
3. **Given** reminders, notes, timers, medications, events, quiet apps, deferred nudges, and settings have been saved, **When** the app process is closed and relaunched, **Then** all saved data is restored accurately (including running timer target end times).

---

### Edge Cases

- **Missing or deleted record ID:** Looking up a non-existent ID returns `null`; deleting or updating a missing ID completes cleanly or fails predictably without corrupting other records.
- **Duplicate Quiet App entry:** Adding the same package name twice updates the existing entry rather than duplicating it.
- **Out-of-range retract timeout:** Attempting to save an overlay retract duration outside 8–12 seconds is rejected or clamped to the allowed 8–12 second range (Constitution V).
- **Expired deferred nudges:** Querying pending deferred nudges at timestamp `now` excludes items whose `expiresAt` is at or before `now`; purging removes them cleanly.
- **Foreground-app privacy:** Foreground-app detection facts are never stored in any table; `deferred_queue` records only a coarse suppression reason category (game, fullscreen video, call, DND, quiet app).
- **Leap-day birthdays (Feb 29):** Yearly recurrence maps cleanly to Feb 28 in non-leap years.
- **Empty title or invalid duration:** Validation rejects blank required titles/names/package names and non-positive durations/intervals so invalid state never enters storage.
- **Concurrent UI + background access:** Simultaneous reads and short writes from both engines wait briefly rather than failing immediately with lock errors.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The data layer MUST define pure, platform-independent data models and repository contracts covering all nine domain entities: reminders, reminder instances, deferred queue entries, notes, timers, medications, events (including birthdays), quiet apps, and settings.
- **FR-002**: All repository interfaces and data models MUST contain zero UI framework or native platform dependencies so pure domain logic can import them directly.
- **FR-003**: Every time-dependent repository query or mutation MUST accept an explicit timestamp supplied by the caller rather than reading the system clock directly, ensuring deterministic automated tests.
- **FR-004**: In-memory fake implementations MUST exist for every repository interface and MUST match the behavior, ordering, validation, and edge-case rules of persistent storage.
- **FR-005**: One view-model contract and one pre-seeded fake view-model MUST exist for each of the six screens: hub, notes, alarm, timer, meds, and events.
- **FR-006**: Fake view-models MUST expose the exact same public interface (properties, async methods, and change notification behavior) as the later repository-backed view-models so UI screens require zero code changes when swapping.
- **FR-007**: All data MUST remain 100% local on the device with zero network calls, zero analytics, and zero cloud sync.
- **FR-008**: Foreground-app observation history MUST never be persisted; the deferred queue MUST store only a coarse suppression reason category, and quiet apps MUST store only user-configured entries.
- **FR-009**: Settings MUST enforce the non-intrusive overlay retract window of 8 to 12 seconds and provide safe defaults when no settings have been saved yet.
- **FR-010**: The persistent database implementation (US2) MUST pass the exact same automated contract test suite as the in-memory fake repositories.
- **FR-011**: The persistent database (US4) MUST safely support concurrent access from two separate runtimes within the same process (UI screen and background service) and preserve all user data across full app restarts.
- **FR-012**: Alarms MUST be representable and manageable through the reminder model (`kind = alarm`, `priority = hard`) so the scheduler has one unified source of scheduled alerts and the alarm screen needs no separate table.

### Key Entities

- **Reminder**: A recurring or one-off rule for a soft wellness nudge (water, stretch, bedtime, screen time) or hard alert (alarm, medication, event, timer, custom), including title, message, kind, priority (soft/hard), schedule definition, enabled flag, optional source link, and timestamps.
- **Reminder Instance**: A single scheduled or triggered occurrence of a reminder, tracking scheduled time, lifecycle status (pending, shown, acted, snoozed, retracted, suppressed, dismissed), optional snooze target time, acted time, and last update time.
- **Deferred Nudge**: A soft nudge suppressed while the user was busy, queued for resurfacing later, storing reminder reference, title, message, coarse suppression reason, queue status, queued time, optional expiry time, and resurfaced time.
- **Note**: A user-authored local note with title, content, pinned flag, and timestamps.
- **Timer Entry**: A countdown timer with label, total duration, remaining seconds, lifecycle status (idle, running, paused, completed), start time, and target end time (enabling restart survival).
- **Medication**: A scheduled medication record with name, dosage, optional notes, daily dose times, repeat weekdays, enabled flag, last-taken timestamp, and timestamps.
- **Schedule Event**: A user event or birthday with title, description, event date/time, birthday flag, all-day flag, yearly recurrence flag, lead-time reminder minutes, enabled flag, and timestamps.
- **Quiet App**: A user-configured app blocklist entry (package identifier, display name, added timestamp) during which OJO suppresses soft nudges.
- **App Settings**: Typed local preferences including preferred bottom corner (left/right), overlay retract duration (8–12 s), and default snooze length (schema v3 removed the unused hard-reminder DND bypass and background-mode flags; hard reminders always bypass DND per D9 and background mode state lives natively in `ContextGate`).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Dev 2 and Assets 1 can compile and run tests against all 8 repository fakes and all 6 fake view-models immediately upon Checkpoint 1 completion with zero device or database setup required.
- **SC-002**: 100% of repository interface and model files pass an automated purity check confirming zero UI framework or platform imports.
- **SC-003**: 100% of repository contract tests pass identically against both in-memory fakes (US1) and the in-memory persistent database (US2) in under 5 seconds on a laptop.
- **SC-004**: Swapping any of the 6 fake view-models for its repository-backed counterpart requires 0 edits to screen widgets consuming the view-model contract.
- **SC-005**: In automated two-connection tests simulating the UI and background engines, 100% of writes from one connection are readable from the second with zero lock errors, and 100% of records survive closing and reopening the database.
- **SC-006**: Static analysis reports 0 issues and the full automated test suite passes with 0 failures at every checkpoint.

## Assumptions

- Alarms are stored in `reminders` with `kind = alarm` and `priority = hard`, matching the 9-table draft in `docs/ARCHITECTURE.md` without introducing a 10th table. (Prone to adjustment if Dev 2 or Assets 1 prefer a separate table during contract review.)
- Repository methods are `Future`-based rather than reactive `Stream`-based so both in-memory fakes and two-engine WAL SQLite access stay simple and predictable; view-models expose `ChangeNotifier` notifications and explicit `refresh()` methods. (Prone to adjustment if Dev 2 or Assets 1 request streams.)
- `reminder_instances` operations live on `ReminderRepository` to keep Dev 2's scheduler dependencies minimal; they can be split into `ReminderInstanceRepository` if Dev 2 prefers.
- `AppSettings` reuses the existing pure-Dart `OverlayCorner` enum (`bottomLeft`, `bottomRight`) from `lib/platform/overlay_request.dart`.
- Feature-level "what is due" orchestration across notes/alarm/timer/meds/events (beyond basic repository due/upcoming queries) belongs to Spec 008 (`features-logic`), building on top of Spec 001.
- Dev 3 owns this spec, `lib/data/`, `test/data/`, and `*_view_model.dart` under `lib/ui/`. Screen widgets (`lib/ui/` non-view-model files) belong to Assets 1 and domain logic (`lib/domain/`) belongs to Dev 2.
