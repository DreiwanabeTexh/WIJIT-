# Contract: Repositories & Screen View-Models (Spec 001)

**Status: Provisional draft (Checkpoint 1, 2026-11-22) — open to input from Dev 2 and Assets 1 before freezing for Checkpoint 2.**
After freeze, changes must be noted here with a heads-up to Dev 2, Assets 1, and Assets 2.

---

## Pure-Dart Repository Interfaces (`lib/data/repositories/`)

All repository interfaces, models, and in-memory fakes are **pure Dart** (zero `package:flutter` or `dart:ui` imports), so `lib/domain/` can import them directly. Barrel export: `package:wijit/data/data.dart`.

### `ReminderRepository` (`lib/data/repositories/reminder_repository.dart`)
- `Future<List<Reminder>> getAll()`
- `Future<List<Reminder>> getEnabled()`
- `Future<List<Reminder>> getByKind(ReminderKind kind)`
- `Future<Reminder?> getById(int id)`
- `Future<Reminder> create(ReminderDraft draft)`
- `Future<void> update(Reminder reminder)`
- `Future<void> setEnabled(int id, bool enabled, {required DateTime updatedAt})`
- `Future<void> delete(int id)` *(cascades its instances)*
- `Future<List<ReminderInstance>> getDueInstances(DateTime now)`
- `Future<ReminderInstance?> getLatestInstance(int reminderId)`
- `Future<ReminderInstance> createInstance(ReminderInstanceDraft draft)`
- `Future<void> updateInstanceStatus(int instanceId, ReminderInstanceStatus status, {DateTime? snoozedUntil, DateTime? actedAt, required DateTime updatedAt})`
- `Future<void> deleteInstancesForReminder(int reminderId)`

Fake: `InMemoryReminderRepository` (`lib/data/fakes/in_memory_reminder_repository.dart`).

### `DeferredQueueRepository` (`lib/data/repositories/deferred_queue_repository.dart`)
- `Future<DeferredNudge> enqueue(DeferredNudgeDraft draft)`
- `Future<List<DeferredNudge>> getPending({DateTime? now})`
- `Future<DeferredNudge?> peekNext({DateTime? now})`
- `Future<int> countPending({DateTime? now})`
- `Future<void> markResurfaced(int id, DateTime resurfacedAt)`
- `Future<void> dismiss(int id)`
- `Future<void> clearPending()`
- `Future<int> purgeExpired(DateTime now)`

Fake: `InMemoryDeferredQueueRepository` (`lib/data/fakes/in_memory_deferred_queue_repository.dart`).

### `QuietAppsRepository` (`lib/data/repositories/quiet_apps_repository.dart`)
- `Future<List<QuietApp>> getAll()`
- `Future<Set<String>> getPackageNames()`
- `Future<bool> isQuietApp(String packageName)`
- `Future<void> add(QuietApp app)` *(upserts by `packageName`)*
- `Future<void> remove(String packageName)`

Fake: `InMemoryQuietAppsRepository` (`lib/data/fakes/in_memory_quiet_apps_repository.dart`).

### `SettingsRepository` (`lib/data/repositories/settings_repository.dart`)
- `Future<AppSettings> getSettings()`
- `Future<void> saveSettings(AppSettings settings)`

Fake: `InMemorySettingsRepository` (`lib/data/fakes/in_memory_settings_repository.dart`).

### `NoteRepository` (`lib/data/repositories/note_repository.dart`)
- `Future<List<Note>> getAll()`
- `Future<Note?> getById(int id)`
- `Future<Note> create(NoteDraft draft)`
- `Future<void> update(Note note)`
- `Future<void> delete(int id)`

Fake: `InMemoryNoteRepository` (`lib/data/fakes/in_memory_note_repository.dart`).

### `TimerRepository` (`lib/data/repositories/timer_repository.dart`)
- `Future<List<TimerEntry>> getAll()`
- `Future<TimerEntry?> getById(int id)`
- `Future<List<TimerEntry>> getDue(DateTime now)`
- `Future<TimerEntry> create(TimerEntryDraft draft)`
- `Future<void> update(TimerEntry timer)`
- `Future<void> delete(int id)`

Fake: `InMemoryTimerRepository` (`lib/data/fakes/in_memory_timer_repository.dart`).

### `MedRepository` (`lib/data/repositories/med_repository.dart`)
- `Future<List<Medication>> getAll()`
- `Future<List<Medication>> getEnabled()`
- `Future<Medication?> getById(int id)`
- `Future<Medication> create(MedicationDraft draft)`
- `Future<void> update(Medication medication)`
- `Future<void> setEnabled(int id, bool enabled, {required DateTime updatedAt})`
- `Future<void> markTaken(int id, DateTime takenAt)`
- `Future<void> delete(int id)`

Fake: `InMemoryMedRepository` (`lib/data/fakes/in_memory_med_repository.dart`).

### `EventRepository` (`lib/data/repositories/event_repository.dart`)
- `Future<List<ScheduleEvent>> getAll()`
- `Future<ScheduleEvent?> getById(int id)`
- `Future<List<ScheduleEvent>> getUpcoming(DateTime from, DateTime to)`
- `Future<List<ScheduleEvent>> getDue(DateTime now)`
- `Future<ScheduleEvent> create(ScheduleEventDraft draft)`
- `Future<void> update(ScheduleEvent event)`
- `Future<void> delete(int id)`

Fake: `InMemoryEventRepository` (`lib/data/fakes/in_memory_event_repository.dart`).

---

## Screen View-Model Contracts (`lib/ui/*/*_view_model.dart`)

Every screen widget built by Assets 1 accepts the abstract `ChangeNotifier` interface (e.g. `HubViewModel`), never the fake class directly. Every `Fake*ViewModel` ships with realistic seeded sample data by default and accepts optional `initial*` / `clock` overrides for widget tests.

| Screen | File | Abstract Contract | Checkpoint 1 Fake | Checkpoint 3 Real | Key State & Actions |
|---|---|---|---|---|---|
| Hub + Quick-reminder bar | `lib/ui/hub/hub_view_model.dart` | `HubViewModel` | `FakeHubViewModel` | `RepositoryHubViewModel` | `quickReminders`, `deferredQueue`, `deferredCount`, `quietApps`, `settings`, `isLoading`, `errorMessage`; `refresh()`, `toggleQuickReminder()`, `updateQuickReminderInterval()`, `updateQuickReminderDailyTime()`, `dismissDeferred()`, `clearDeferredQueue()`, `addQuietApp()`, `removeQuietApp()`, `updateSettings()` |
| Notes | `lib/ui/notes/notes_view_model.dart` | `NotesViewModel` | `FakeNotesViewModel` | `RepositoryNotesViewModel` | `notes`, `isLoading`, `errorMessage`; `refresh()`, `addNote()`, `editNote()`, `togglePin()`, `deleteNote()` |
| Alarm | `lib/ui/alarm/alarm_view_model.dart` | `AlarmViewModel` | `FakeAlarmViewModel` | `RepositoryAlarmViewModel` | `alarms`, `isLoading`, `errorMessage`; `refresh()`, `addAlarm()`, `editAlarm()`, `toggleAlarm()`, `deleteAlarm()` |
| Timer | `lib/ui/timer/timer_view_model.dart` | `TimerViewModel` | `FakeTimerViewModel` | `RepositoryTimerViewModel` | `timers`, `isLoading`, `errorMessage`; `refresh()`, `addTimer()`, `startTimer()`, `pauseTimer()`, `resetTimer()`, `deleteTimer()` |
| Meds | `lib/ui/meds/meds_view_model.dart` | `MedsViewModel` | `FakeMedsViewModel` | `RepositoryMedsViewModel` | `medications`, `enabledMedications`, `isLoading`, `errorMessage`; `refresh()`, `addMedication()`, `editMedication()`, `toggleMedication()`, `markTaken()`, `deleteMedication()` |
| Events | `lib/ui/events/events_view_model.dart` | `EventsViewModel` | `FakeEventsViewModel` | `RepositoryEventsViewModel` | `events`, `birthdays`, `birthdaysOnly`, `visibleEvents`, `isLoading`, `errorMessage`; `refresh()`, `setBirthdaysOnly()`, `addEvent()`, `editEvent()`, `deleteEvent()` |
| Quiet Apps (Spec 013) | `lib/ui/quiet_apps/quiet_apps_view_model.dart` | `QuietAppsViewModel` | `FakeQuietAppsViewModel` | `RepositoryQuietAppsViewModel` | `allApps`, `filteredApps`, `searchQuery`, `selectedCount`, `likelyGameCount`, `isLoading`, `errorMessage`; `refresh()`, `setSearchQuery()`, `toggleApp()`, `addAllLikelyGames()`, `clearAllQuietApps()` |
