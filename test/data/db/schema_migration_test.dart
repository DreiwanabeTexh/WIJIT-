import 'dart:io';

import 'package:drift/drift.dart'
    show GeneratedDatabase, MigrationStrategy, TableInfo, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/wijit_data.dart';

/// Minimal raw SQLite seed database matching WIJIT's deployed schema v1
/// (9 tables, no secondary indexes, no `med_dose_logs`, no
/// `events.acknowledged_occurrence_micros`), or schema v2 when [version] is 2
/// (adds `med_dose_logs`, the events ack column and the 4 indexes).
class _RawSeedDatabase extends GeneratedDatabase {
  _RawSeedDatabase(File file, {this.version = 1}) : super(NativeDatabase(file));

  final int version;

  @override
  int get schemaVersion => version;

  @override
  Iterable<TableInfo> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement('''
        CREATE TABLE reminders (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          message TEXT NOT NULL DEFAULT '',
          kind TEXT NOT NULL,
          priority TEXT NOT NULL,
          schedule_type TEXT NOT NULL,
          interval_minutes INTEGER NULL,
          time_of_day_minutes INTEGER NULL,
          repeat_days TEXT NOT NULL DEFAULT '',
          scheduled_at_micros INTEGER NULL,
          enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)),
          source_type TEXT NULL,
          source_id INTEGER NULL,
          created_at_micros INTEGER NOT NULL,
          updated_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE reminder_instances (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          reminder_id INTEGER NOT NULL REFERENCES reminders (id) ON DELETE CASCADE,
          scheduled_for_micros INTEGER NOT NULL,
          status TEXT NOT NULL,
          snoozed_until_micros INTEGER NULL,
          acted_at_micros INTEGER NULL,
          updated_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE deferred_queue (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          reminder_id INTEGER NOT NULL,
          instance_id INTEGER NULL,
          title TEXT NOT NULL,
          message TEXT NOT NULL DEFAULT '',
          reason TEXT NOT NULL,
          status TEXT NOT NULL,
          queued_at_micros INTEGER NOT NULL,
          expires_at_micros INTEGER NULL,
          resurfaced_at_micros INTEGER NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE notes (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL DEFAULT '',
          is_pinned INTEGER NOT NULL DEFAULT 0 CHECK (is_pinned IN (0, 1)),
          created_at_micros INTEGER NOT NULL,
          updated_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE timers (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          label TEXT NOT NULL,
          duration_seconds INTEGER NOT NULL,
          remaining_seconds INTEGER NOT NULL,
          status TEXT NOT NULL,
          started_at_micros INTEGER NULL,
          ends_at_micros INTEGER NULL,
          created_at_micros INTEGER NOT NULL,
          updated_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE meds (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          dosage TEXT NOT NULL,
          notes TEXT NOT NULL DEFAULT '',
          schedule_minutes_of_day TEXT NOT NULL,
          repeat_days TEXT NOT NULL DEFAULT '',
          enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)),
          last_taken_at_micros INTEGER NULL,
          created_at_micros INTEGER NOT NULL,
          updated_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE events (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '',
          event_date_micros INTEGER NOT NULL,
          is_birthday INTEGER NOT NULL DEFAULT 0 CHECK (is_birthday IN (0, 1)),
          is_all_day INTEGER NOT NULL DEFAULT 0 CHECK (is_all_day IN (0, 1)),
          recur_yearly INTEGER NOT NULL DEFAULT 0 CHECK (recur_yearly IN (0, 1)),
          remind_before_minutes INTEGER NOT NULL DEFAULT 60,
          enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)),
          created_at_micros INTEGER NOT NULL,
          updated_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE quiet_apps (
          package_name TEXT NOT NULL PRIMARY KEY,
          display_name TEXT NOT NULL,
          added_at_micros INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE settings (
          key TEXT NOT NULL PRIMARY KEY,
          value TEXT NOT NULL
        );
      ''');
      if (version >= 2) {
        await customStatement('''
          CREATE TABLE med_dose_logs (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            med_id INTEGER NOT NULL REFERENCES meds (id) ON DELETE CASCADE,
            dose_index INTEGER NOT NULL,
            scheduled_for_micros INTEGER NOT NULL,
            taken_at_micros INTEGER NOT NULL
          );
        ''');
        await customStatement(
          'ALTER TABLE events ADD COLUMN acknowledged_occurrence_micros '
          'INTEGER NULL',
        );
        await customStatement(
          'CREATE INDEX idx_reminders_kind_enabled ON reminders (kind, enabled)',
        );
        await customStatement(
          'CREATE INDEX idx_reminder_instances_reminder_scheduled '
          'ON reminder_instances (reminder_id, scheduled_for_micros)',
        );
        await customStatement(
          'CREATE INDEX idx_deferred_queue_status_queued '
          'ON deferred_queue (status, queued_at_micros)',
        );
        await customStatement(
          'CREATE INDEX idx_med_dose_logs_med_taken '
          'ON med_dose_logs (med_id, taken_at_micros)',
        );
      }
    },
  );
}

/// Seeds one row in every v1 table (plus v2's `med_dose_logs` and non-null
/// `events.acknowledged_occurrence_micros` when [version] >= 2), the three
/// active settings, the two dead settings that schema v3 drops, and the
/// `_defaults_seeded` marker.
Future<void> _seedRows(
  GeneratedDatabase db,
  int t0,
  int bdayMicros, {
  required int version,
}) async {
  await db.customStatement(
    "INSERT INTO reminders (id, title, message, kind, priority, schedule_type, interval_minutes, enabled, created_at_micros, updated_at_micros) "
    "VALUES (1, 'Water', 'Sip water', 'water', 'soft', 'interval', 60, 1, $t0, $t0);",
  );
  await db.customStatement(
    "INSERT INTO reminder_instances (id, reminder_id, scheduled_for_micros, status, updated_at_micros) "
    "VALUES (1, 1, $t0, 'pending', $t0);",
  );
  await db.customStatement(
    "INSERT INTO deferred_queue (id, reminder_id, title, message, reason, status, queued_at_micros) "
    "VALUES (1, 1, 'Water', 'Sip water', 'game', 'queued', $t0);",
  );
  await db.customStatement(
    "INSERT INTO notes (id, title, content, is_pinned, created_at_micros, updated_at_micros) "
    "VALUES (1, 'Exam notes', 'Chapter 4', 1, $t0, $t0);",
  );
  await db.customStatement(
    "INSERT INTO timers (id, label, duration_seconds, remaining_seconds, status, created_at_micros, updated_at_micros) "
    "VALUES (1, 'Pomodoro', 1500, 1500, 'idle', $t0, $t0);",
  );
  await db.customStatement(
    "INSERT INTO meds (id, name, dosage, notes, schedule_minutes_of_day, repeat_days, enabled, created_at_micros, updated_at_micros) "
    "VALUES (1, 'Vitamin C', '500 mg', 'With meal', '480,1200', '', 1, $t0, $t0);",
  );
  await db.customStatement(
    "INSERT INTO events (id, title, description, event_date_micros, is_birthday, is_all_day, recur_yearly, remind_before_minutes, enabled, created_at_micros, updated_at_micros) "
    "VALUES (1, 'Friend Birthday', 'Send wishes', $bdayMicros, 1, 1, 1, 60, 1, $t0, $t0);",
  );
  await db.customStatement(
    "INSERT INTO quiet_apps (package_name, display_name, added_at_micros) "
    "VALUES ('com.mobile.legends', 'Mobile Legends', $t0);",
  );
  await db.customStatement(
    "INSERT INTO settings (key, value) VALUES "
    "('_defaults_seeded', 'true'), "
    "('overlay_corner', 'bottomLeft'), "
    "('retract_seconds', '9'), "
    "('default_snooze_minutes', '15'), "
    "('background_mode_enabled', 'true'), "
    "('hard_reminders_bypass_dnd', 'true');",
  );
  if (version >= 2) {
    await db.customStatement(
      "INSERT INTO med_dose_logs (med_id, dose_index, scheduled_for_micros, taken_at_micros) "
      "VALUES (1, 0, $t0, $t0);",
    );
    await db.customStatement(
      "UPDATE events SET acknowledged_occurrence_micros = $t0 WHERE id = 1;",
    );
  }
}

/// Opens [dbFile] with the current [WijitDatabase] (triggering `onUpgrade`) and
/// asserts schema v3, intact rows, intact active settings, and that the two
/// dead settings keys are gone.
Future<void> _expectUpgradedToV3(
  File dbFile,
  Set<String> expectedIndexes,
  int t0, {
  required int fromVersion,
}) async {
  final db = WijitDatabase.forFile(dbFile);
  addTearDown(db.close);
  final data = WijitData.fromDatabase(db);

  final version = await db.customSelect('PRAGMA user_version').getSingle();
  expect(version.read<int>('user_version'), 3);

  final indexes = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index' "
        "AND name NOT LIKE 'sqlite_%'",
      )
      .get();
  expect(
    indexes.map((r) => r.read<String>('name')).toSet(),
    containsAll(expectedIndexes),
  );

  // The two unused settings are dropped; everything else in `settings` stays.
  final keys = (await db.customSelect('SELECT key FROM settings').get())
      .map((r) => r.read<String>('key'))
      .toSet();
  expect(keys, isNot(contains('background_mode_enabled')));
  expect(keys, isNot(contains('hard_reminders_bypass_dnd')));
  expect(
    keys,
    containsAll({
      '_defaults_seeded',
      'overlay_corner',
      'retract_seconds',
      'default_snooze_minutes',
    }),
  );
  final settings = await data.settings.getSettings();
  expect(settings.overlayCorner.name, 'bottomLeft');
  expect(settings.retractSeconds, 9);
  expect(settings.defaultSnoozeMinutes, 15);

  // Every other row survived intact.
  expect((await data.reminders.getAll()).map((r) => r.title), ['Water']);
  expect(await data.reminders.getLatestInstance(1), isNotNull);
  expect(
    (await data.deferredQueue.getPending(now: DateTime(2026, 11, 20, 8, 10))),
    hasLength(1),
  );
  expect((await data.notes.getAll()).map((n) => n.title), ['Exam notes']);
  expect((await data.timers.getAll()).map((t) => t.label), ['Pomodoro']);
  expect((await data.meds.getAll()).map((m) => m.name), ['Vitamin C']);
  final events = await data.events.getAll();
  expect(events.map((e) => e.title), ['Friend Birthday']);
  if (fromVersion >= 2) {
    expect(
      events.single.acknowledgedOccurrence,
      DateTime.fromMicrosecondsSinceEpoch(t0),
    );
    final existingLogs = await db
        .customSelect(
          'SELECT med_id, dose_index, scheduled_for_micros, taken_at_micros '
          'FROM med_dose_logs ORDER BY dose_index',
        )
        .get();
    expect(existingLogs, hasLength(1));
    expect(existingLogs.single.read<int>('med_id'), 1);
    expect(existingLogs.single.read<int>('dose_index'), 0);
    expect(existingLogs.single.read<int>('scheduled_for_micros'), t0);
    expect(existingLogs.single.read<int>('taken_at_micros'), t0);
  }
  expect(await data.quietApps.getPackageNames(), {'com.mobile.legends'});

  // med_dose_logs works and cascades when the migrated med is deleted.
  final postMigrationDoseIndex = fromVersion >= 2 ? 1 : 0;
  await db.customStatement(
    "INSERT INTO med_dose_logs (med_id, dose_index, scheduled_for_micros, taken_at_micros) "
    "VALUES (1, $postMigrationDoseIndex, $t0, $t0);",
  );
  await data.meds.delete(1);
  final remainingLogs = await db
      .customSelect('SELECT COUNT(*) AS c FROM med_dose_logs')
      .getSingle();
  expect(remainingLogs.read<int>('c'), 0);
}

void main() {
  const expectedIndexes = {
    'idx_reminders_kind_enabled',
    'idx_reminder_instances_reminder_scheduled',
    'idx_deferred_queue_status_queued',
    'idx_med_dose_logs_med_taken',
  };

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  test(
    'fresh v3 database creates med_dose_logs, events ack column, and all 4 indexes',
    () async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 3);

      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      final indexNames = indexes.map((r) => r.read<String>('name')).toSet();
      expect(indexNames, containsAll(expectedIndexes));

      final eventCols = await db
          .customSelect('PRAGMA table_info(events)')
          .get();
      expect(
        eventCols.map((r) => r.read<String>('name')),
        contains('acknowledged_occurrence_micros'),
      );
    },
  );

  for (final from in [1, 2]) {
    test(
      'upgrades a populated v$from SQLite file to v3: zero data loss, '
      'drops background_mode_enabled and hard_reminders_bypass_dnd',
      () async {
        final dir = await Directory.systemTemp.createTemp('wijit_v${from}_up_');
        addTearDown(() async {
          if (await dir.exists()) await dir.delete(recursive: true);
        });
        final dbFile = File('${dir.path}${Platform.pathSeparator}wijit.sqlite');

        final t0 = DateTime(2026, 11, 20, 8, 0).microsecondsSinceEpoch;
        final bdayMicros = DateTime(2004, 12, 15, 9, 0).microsecondsSinceEpoch;

        // 1. Seed a genuine vN database with rows in every table.
        final seed = _RawSeedDatabase(dbFile, version: from);
        await _seedRows(seed, t0, bdayMicros, version: from);
        await seed.close();

        // 2. Open the same file with WijitDatabase (v3) to trigger onUpgrade.
        await _expectUpgradedToV3(
          dbFile,
          expectedIndexes,
          t0,
          fromVersion: from,
        );
      },
    );
  }
}
