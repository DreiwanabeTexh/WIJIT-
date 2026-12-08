import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'tables.dart';

part 'wijit_database.g.dart';

/// Local-only SQLite database for WIJIT (Spec 001).
///
/// Designed for safe same-process sharing between the main UI FlutterEngine and
/// the headless `backgroundMain` FlutterEngine (Spec 011):
/// - `PRAGMA journal_mode = WAL` (file-backed) for concurrent reads + writes
/// - `PRAGMA busy_timeout = 5000` so short concurrent transactions wait cleanly
/// - `PRAGMA foreign_keys = ON` so `reminder_instances` cascade on delete
@DriftDatabase(
  tables: [
    Reminders,
    ReminderInstances,
    DeferredQueue,
    Notes,
    Timers,
    Meds,
    MedDoseLogs,
    Events,
    QuietApps,
    Settings,
  ],
)
class WijitDatabase extends _$WijitDatabase {
  WijitDatabase(super.e, {this.enableWal = false});

  /// In-memory SQLite database for fast automated tests.
  factory WijitDatabase.inMemory() {
    return WijitDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db.execute('PRAGMA busy_timeout = 5000;');
          db.execute('PRAGMA foreign_keys = ON;');
        },
      ),
      enableWal: false,
    );
  }

  /// File-backed WAL SQLite database shared safely across both FlutterEngines.
  factory WijitDatabase.forFile(File file) {
    return WijitDatabase(
      NativeDatabase(
        file,
        setup: (db) {
          db.execute('PRAGMA busy_timeout = 5000;');
          db.execute('PRAGMA foreign_keys = ON;');
          db.execute('PRAGMA journal_mode = WAL;');
        },
      ),
      enableWal: true,
    );
  }

  final bool enableWal;

  @override
  int get schemaVersion => 3;

  Future<void> _createV2Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reminders_kind_enabled '
      'ON reminders (kind, enabled)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reminder_instances_reminder_scheduled '
      'ON reminder_instances (reminder_id, scheduled_for_micros)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_deferred_queue_status_queued '
      'ON deferred_queue (status, queued_at_micros)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_med_dose_logs_med_taken '
      'ON med_dose_logs (med_id, taken_at_micros)',
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createV2Indexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(medDoseLogs);
        await m.addColumn(events, events.acknowledgedOccurrenceMicros);
        await _createV2Indexes();
      }
      if (from < 3) {
        // v3: background mode lives natively (ContextGate) and hard reminders
        // always bypass DND (D9), so these two stored settings are dead.
        await customStatement(
          "DELETE FROM settings WHERE key IN "
          "('background_mode_enabled', 'hard_reminders_bypass_dnd')",
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA busy_timeout = 5000');
      await customStatement('PRAGMA foreign_keys = ON');
      if (enableWal) {
        await customStatement('PRAGMA journal_mode = WAL');
      }
    },
  );
}
