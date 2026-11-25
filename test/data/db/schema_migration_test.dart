import 'dart:io';

import 'package:drift/drift.dart'
    show GeneratedDatabase, MigrationStrategy, TableInfo, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/wijit_data.dart';

/// Minimal raw v1 SQLite seed database matching WIJIT's deployed schema v1
/// (9 tables, no secondary indexes, no `med_dose_logs`, no
/// `events.acknowledged_occurrence_micros`).
class _RawV1SeedDatabase extends GeneratedDatabase {
  _RawV1SeedDatabase(File file) : super(NativeDatabase(file));

  @override
  int get schemaVersion => 1;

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
    },
  );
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
    'fresh v2 database creates med_dose_logs, events ack column, and all 4 indexes',
    () async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 2);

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

  test('upgrades a populated v1 SQLite database file to v2 with zero data loss', () async {
    final dir = await Directory.systemTemp.createTemp('wijit_v1_upgrade_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final dbFile = File('${dir.path}${Platform.pathSeparator}wijit.sqlite');

    final t0 = DateTime(2026, 11, 20, 8, 0).microsecondsSinceEpoch;
    final bdayMicros = DateTime(2004, 12, 15, 9, 0).microsecondsSinceEpoch;

    // 1. Seed a genuine v1 database with rows in all 9 tables.
    final v1 = _RawV1SeedDatabase(dbFile);
    await v1.customStatement(
      "INSERT INTO reminders (id, title, message, kind, priority, schedule_type, interval_minutes, enabled, created_at_micros, updated_at_micros) "
      "VALUES (1, 'Water', 'Sip water', 'water', 'soft', 'interval', 60, 1, $t0, $t0);",
    );
    await v1.customStatement(
      "INSERT INTO reminder_instances (id, reminder_id, scheduled_for_micros, status, updated_at_micros) "
      "VALUES (1, 1, $t0, 'pending', $t0);",
    );
    await v1.customStatement(
      "INSERT INTO deferred_queue (id, reminder_id, title, message, reason, status, queued_at_micros) "
      "VALUES (1, 1, 'Water', 'Sip water', 'game', 'queued', $t0);",
    );
    await v1.customStatement(
      "INSERT INTO notes (id, title, content, is_pinned, created_at_micros, updated_at_micros) "
      "VALUES (1, 'Exam notes', 'Chapter 4', 1, $t0, $t0);",
    );
    await v1.customStatement(
      "INSERT INTO timers (id, label, duration_seconds, remaining_seconds, status, created_at_micros, updated_at_micros) "
      "VALUES (1, 'Pomodoro', 1500, 1500, 'idle', $t0, $t0);",
    );
    await v1.customStatement(
      "INSERT INTO meds (id, name, dosage, notes, schedule_minutes_of_day, repeat_days, enabled, created_at_micros, updated_at_micros) "
      "VALUES (1, 'Vitamin C', '500 mg', 'With meal', '480,1200', '', 1, $t0, $t0);",
    );
    await v1.customStatement(
      "INSERT INTO events (id, title, description, event_date_micros, is_birthday, is_all_day, recur_yearly, remind_before_minutes, enabled, created_at_micros, updated_at_micros) "
      "VALUES (1, 'Friend Birthday', 'Send wishes', $bdayMicros, 1, 1, 1, 60, 1, $t0, $t0);",
    );
    await v1.customStatement(
      "INSERT INTO quiet_apps (package_name, display_name, added_at_micros) "
      "VALUES ('com.mobile.legends', 'Mobile Legends', $t0);",
    );
    await v1.customStatement(
      "INSERT INTO settings (key, value) VALUES ('_defaults_seeded', 'true');",
    );
    await v1.close();

    // 2. Open the exact same file with WijitDatabase (v2) to trigger onUpgrade.
    final v2 = WijitDatabase.forFile(dbFile);
    addTearDown(v2.close);
    final data = WijitData.fromDatabase(v2);

    // Verify schema version bumped and all 4 indexes exist.
    final version = await v2.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);

    final indexes = await v2
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      indexes.map((r) => r.read<String>('name')).toSet(),
      containsAll(expectedIndexes),
    );

    // Verify every single v1 row survived intact through repositories.
    expect((await data.reminders.getAll()).map((r) => r.title), ['Water']);
    expect(await data.reminders.getLatestInstance(1), isNotNull);
    expect(
      (await data.deferredQueue.getPending(now: DateTime(2026, 11, 20, 8, 10))),
      hasLength(1),
    );
    expect((await data.notes.getAll()).map((n) => n.title), ['Exam notes']);
    expect((await data.timers.getAll()).map((t) => t.label), ['Pomodoro']);
    expect((await data.meds.getAll()).map((m) => m.name), ['Vitamin C']);
    expect((await data.events.getAll()).map((e) => e.title), [
      'Friend Birthday',
    ]);
    expect(await data.quietApps.getPackageNames(), {'com.mobile.legends'});

    // Verify med_dose_logs works and cascades when the migrated med is deleted.
    await v2.customStatement(
      "INSERT INTO med_dose_logs (med_id, dose_index, scheduled_for_micros, taken_at_micros) "
      "VALUES (1, 0, $t0, $t0);",
    );
    await data.meds.delete(1);
    final remainingLogs = await v2
        .customSelect('SELECT COUNT(*) AS c FROM med_dose_logs')
        .getSingle();
    expect(remainingLogs.read<int>('c'), 0);
  });
}
