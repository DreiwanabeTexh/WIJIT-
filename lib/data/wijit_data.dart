import 'db/drift_deferred_queue_repository.dart';
import 'db/drift_event_repository.dart';
import 'db/drift_med_repository.dart';
import 'db/drift_note_repository.dart';
import 'db/drift_quiet_apps_repository.dart';
import 'db/drift_reminder_repository.dart';
import 'db/drift_settings_repository.dart';
import 'db/drift_timer_repository.dart';
import 'db/wijit_database.dart';
import 'fakes/in_memory_deferred_queue_repository.dart';
import 'fakes/in_memory_event_repository.dart';
import 'fakes/in_memory_med_repository.dart';
import 'fakes/in_memory_note_repository.dart';
import 'fakes/in_memory_quiet_apps_repository.dart';
import 'fakes/in_memory_reminder_repository.dart';
import 'fakes/in_memory_settings_repository.dart';
import 'fakes/in_memory_timer_repository.dart';
import 'models/app_settings.dart';
import 'models/reminder.dart';
import 'repositories/deferred_queue_repository.dart';
import 'repositories/event_repository.dart';
import 'repositories/med_repository.dart';
import 'repositories/note_repository.dart';
import 'repositories/quiet_apps_repository.dart';
import 'repositories/reminder_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/timer_repository.dart';

/// Unified composition root exposing all 8 local repositories for both the main
/// UI engine and the headless `backgroundMain` engine (Spec 001).
class WijitData {
  WijitData._({
    required this.database,
    required this.reminders,
    required this.deferredQueue,
    required this.quietApps,
    required this.settings,
    required this.notes,
    required this.timers,
    required this.meds,
    required this.events,
  });

  /// Wraps a real Drift [WijitDatabase] (in-memory for tests or file-backed WAL
  /// SQLite in production).
  factory WijitData.fromDatabase(WijitDatabase db) => WijitData._(
    database: db,
    reminders: DriftReminderRepository(db),
    deferredQueue: DriftDeferredQueueRepository(db),
    quietApps: DriftQuietAppsRepository(db),
    settings: DriftSettingsRepository(db),
    notes: DriftNoteRepository(db),
    timers: DriftTimerRepository(db),
    meds: DriftMedRepository(db),
    events: DriftEventRepository(db),
  );

  /// Pure in-memory fakes container for fast unit/widget tests without SQLite.
  factory WijitData.inMemory() => WijitData._(
    database: null,
    reminders: InMemoryReminderRepository(),
    deferredQueue: InMemoryDeferredQueueRepository(),
    quietApps: InMemoryQuietAppsRepository(),
    settings: InMemorySettingsRepository(),
    notes: InMemoryNoteRepository(),
    timers: InMemoryTimerRepository(),
    meds: InMemoryMedRepository(),
    events: InMemoryEventRepository(),
  );

  static const _defaultsSeededKey = '_defaults_seeded';

  final WijitDatabase? database;
  final ReminderRepository reminders;
  final DeferredQueueRepository deferredQueue;
  final QuietAppsRepository quietApps;
  final SettingsRepository settings;
  final NoteRepository notes;
  final TimerRepository timers;
  final MedRepository meds;
  final EventRepository events;

  bool _inMemorySeeded = false;
  bool _closed = false;

  /// Seeds default wellness reminders (Water, Stretch/Screen, Bedtime) once on
  /// first launch. Safe to call from both engines; idempotent even if the user
  /// later deletes all reminders.
  Future<void> seedDefaultsIfFirstRun(DateTime now) async {
    final db = database;
    if (db != null) {
      await db.transaction(() async {
        final marker = await (db.select(
          db.settings,
        )..where((t) => t.key.equals(_defaultsSeededKey))).getSingleOrNull();
        if (marker != null) return;

        await _insertDefaultReminders(now);
        await db
            .into(db.settings)
            .insertOnConflictUpdate(
              SettingsCompanion.insert(key: _defaultsSeededKey, value: 'true'),
            );
      });
      return;
    }

    if (_inMemorySeeded) return;
    await _insertDefaultReminders(now);
    _inMemorySeeded = true;
  }

  Future<void> _insertDefaultReminders(DateTime now) async {
    final defaults = [
      ReminderDraft(
        title: 'Water',
        message: 'Had some water lately?',
        kind: ReminderKind.water,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.interval,
        intervalMinutes: 60,
        createdAt: now,
      ),
      ReminderDraft(
        title: 'Stretch & Screen Break',
        message: 'Quick stretch and look away from the screen.',
        kind: ReminderKind.stretch,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.interval,
        intervalMinutes: 45,
        createdAt: now,
      ),
      ReminderDraft(
        title: 'Bedtime Wind-down',
        message: 'Time to wrap up and get some rest.',
        kind: ReminderKind.bedtime,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.dailyTime,
        timeOfDayMinutes: 23 * 60,
        createdAt: now,
      ),
    ];
    for (final draft in defaults) {
      await reminders.create(draft);
    }
  }

  /// Wipes every local table/repository (useful for campus beta resets).
  Future<void> clearAllLocalData() async {
    final db = database;
    if (db != null) {
      await db.transaction(() async {
        await db.delete(db.reminderInstances).go();
        await db.delete(db.reminders).go();
        await db.delete(db.deferredQueue).go();
        await db.delete(db.notes).go();
        await db.delete(db.timers).go();
        await db.delete(db.medDoseLogs).go();
        await db.delete(db.meds).go();
        await db.delete(db.events).go();
        await db.delete(db.quietApps).go();
        await db.delete(db.settings).go();
      });
      return;
    }

    for (final r in await reminders.getAll()) {
      await reminders.delete(r.id);
    }
    await deferredQueue.clearPending();
    for (final n in await notes.getAll()) {
      await notes.delete(n.id);
    }
    for (final t in await timers.getAll()) {
      await timers.delete(t.id);
    }
    for (final m in await meds.getAll()) {
      await meds.delete(m.id);
    }
    for (final e in await events.getAll()) {
      await events.delete(e.id);
    }
    for (final q in await quietApps.getAll()) {
      await quietApps.remove(q.packageName);
    }
    await settings.saveSettings(const AppSettings.defaults());
    _inMemorySeeded = false;
  }

  /// Wipes every local record and re-seeds the default wellness reminders and
  /// default [AppSettings] cleanly (for campus beta resets or clean slates).
  Future<void> resetToDefaults(DateTime now) async {
    await clearAllLocalData();
    await seedDefaultsIfFirstRun(now);
  }

  /// Closes the underlying SQLite connection safely (idempotent).
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await database?.close();
  }
}
