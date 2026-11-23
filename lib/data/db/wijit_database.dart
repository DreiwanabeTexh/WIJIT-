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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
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
