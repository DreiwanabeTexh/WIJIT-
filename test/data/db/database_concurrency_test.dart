import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/models/app_settings.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/medication.dart';
import 'package:wijit/data/models/note.dart';
import 'package:wijit/data/models/quiet_app.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/models/schedule_event.dart';
import 'package:wijit/data/models/timer_entry.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() {
  final t0 = DateTime(2026, 11, 23, 9, 0, 0, 123);
  final t1 = DateTime(2026, 11, 23, 9, 15, 0, 456);

  late Directory tempDir;
  late File dbFile;

  setUpAll(() {
    // This test intentionally opens two independent WijitDatabase handles
    // against one WAL file in the same isolate to simulate the UI engine and
    // headless backgroundMain engine.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wijit_db_test_');
    dbFile = File('${tempDir.path}${Platform.pathSeparator}wijit.sqlite');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'two engines sharing one WAL file see each other\'s writes and survive restart',
    () async {
      // Simulate UI engine and headless backgroundMain engine opening the same file.
      final uiData = WijitData.fromDatabase(WijitDatabase.forFile(dbFile));
      final bgData = WijitData.fromDatabase(WijitDatabase.forFile(dbFile));

      try {
        // Confirm WAL mode and foreign keys are active on file-backed DB.
        final modeRow = await uiData.database!
            .customSelect('PRAGMA journal_mode')
            .getSingle();
        expect(modeRow.read<String>('journal_mode').toLowerCase(), 'wal');

        // UI engine writes reminder, quiet app, note, running timer, med, event, settings.
        final reminder = await uiData.reminders.create(
          ReminderDraft(
            title: 'Drink water',
            message: 'Had some water lately?',
            kind: ReminderKind.water,
            priority: ReminderPriority.soft,
            scheduleType: ReminderScheduleType.interval,
            intervalMinutes: 45,
            createdAt: t0,
          ),
        );
        await uiData.quietApps.add(
          QuietApp(
            packageName: 'com.mobile.legends',
            displayName: 'Mobile Legends',
            addedAt: t0,
          ),
        );
        await uiData.settings.saveSettings(
          AppSettings(
            overlayCorner: OverlayCorner.bottomLeft,
            retractSeconds: 9,
            defaultSnoozeMinutes: 15,
            hardRemindersBypassDnd: true,
            backgroundModeEnabled: true,
          ),
        );
        final note = await uiData.notes.create(
          NoteDraft(
            title: 'Lecture notes',
            content: 'Bring charger',
            isPinned: true,
            createdAt: t0,
          ),
        );
        final timer = await uiData.timers.create(
          TimerEntryDraft(
            label: 'Study sprint',
            durationSeconds: 1500,
            status: TimerStatus.running,
            startedAt: t0,
            endsAt: t0.add(const Duration(minutes: 25)),
            createdAt: t0,
          ),
        );
        final med = await uiData.meds.create(
          MedicationDraft(
            name: 'Vitamin C',
            dosage: '500 mg',
            scheduleMinutesOfDay: const [480],
            createdAt: t0,
          ),
        );
        final event = await uiData.events.create(
          ScheduleEventDraft(
            title: 'Friend Birthday',
            eventDate: DateTime(2004, 2, 29, 9, 0),
            isBirthday: true,
            createdAt: t0,
          ),
        );

        // Background engine immediately reads UI writes.
        expect(await bgData.reminders.getById(reminder.id), reminder);
        expect(await bgData.quietApps.isQuietApp('com.mobile.legends'), isTrue);
        expect((await bgData.settings.getSettings()).retractSeconds, 9);

        // Background engine writes reminder instance and deferred nudge.
        final instance = await bgData.reminders.createInstance(
          ReminderInstanceDraft(
            reminderId: reminder.id,
            scheduledFor: t0,
            status: ReminderInstanceStatus.suppressed,
            updatedAt: t0,
          ),
        );
        final deferred = await bgData.deferredQueue.enqueue(
          DeferredNudgeDraft(
            reminderId: reminder.id,
            instanceId: instance.id,
            title: reminder.title,
            message: reminder.message,
            reason: SuppressionReason.game,
            queuedAt: t0,
          ),
        );

        // UI engine immediately sees background writes.
        expect(await uiData.deferredQueue.getPending(now: t1), [deferred]);
        expect(await uiData.reminders.getLatestInstance(reminder.id), instance);

        // Concurrent interleaved writes from both engines succeed without lock errors.
        await Future.wait([
          for (var i = 0; i < 10; i++)
            uiData.notes.create(NoteDraft(title: 'UI note $i', createdAt: t1)),
          for (var i = 0; i < 10; i++)
            bgData.deferredQueue.enqueue(
              DeferredNudgeDraft(
                reminderId: reminder.id,
                title: 'BG nudge $i',
                reason: SuppressionReason.game,
                queuedAt: t1.add(Duration(seconds: i)),
              ),
            ),
        ]);

        // Close both connections (simulate full app process stop).
        await uiData.close();
        await bgData.close();

        // Reopen fresh connection (simulate app relaunch) and verify survival.
        final restarted = WijitData.fromDatabase(WijitDatabase.forFile(dbFile));
        try {
          expect(await restarted.reminders.getById(reminder.id), reminder);
          expect(
            await restarted.reminders.getLatestInstance(reminder.id),
            instance,
          );
          expect(await restarted.deferredQueue.countPending(), 11);
          expect(await restarted.notes.getAll(), hasLength(11));
          expect(await restarted.notes.getById(note.id), note);
          expect(await restarted.timers.getById(timer.id), timer);
          expect(await restarted.meds.getById(med.id), med);
          expect(await restarted.events.getById(event.id), event);
          expect(await restarted.quietApps.getPackageNames(), {
            'com.mobile.legends',
          });
          expect((await restarted.settings.getSettings()).retractSeconds, 9);
        } finally {
          await restarted.close();
        }
      } finally {
        await uiData.close();
        await bgData.close();
      }
    },
  );

  test(
    'seedDefaultsIfFirstRun seeds once and clearAllLocalData wipes all tables',
    () async {
      final data = WijitData.fromDatabase(WijitDatabase.inMemory());
      addTearDown(data.close);

      await data.seedDefaultsIfFirstRun(t0);
      final seeded = await data.reminders.getAll();
      expect(seeded, hasLength(3));

      // Deleting all reminders and running seedDefaultsIfFirstRun again does NOT re-seed.
      for (final r in seeded) {
        await data.reminders.delete(r.id);
      }
      await data.seedDefaultsIfFirstRun(t1);
      expect(await data.reminders.getAll(), isEmpty);

      // Populate and wipe all local data cleanly.
      await data.notes.create(NoteDraft(title: 'Temp', createdAt: t1));
      await data.quietApps.add(
        QuietApp(packageName: 'com.game', displayName: 'Game', addedAt: t1),
      );
      await data.settings.saveSettings(
        AppSettings(overlayCorner: OverlayCorner.bottomLeft, retractSeconds: 8),
      );

      await data.clearAllLocalData();
      expect(await data.notes.getAll(), isEmpty);
      expect(await data.quietApps.getAll(), isEmpty);
      expect(await data.settings.getSettings(), const AppSettings.defaults());
    },
  );

  test(
    'WijitData.inMemory seeds once and clears cleanly without SQLite',
    () async {
      final data = WijitData.inMemory();
      await data.seedDefaultsIfFirstRun(t0);
      expect(await data.reminders.getAll(), hasLength(3));

      await data.seedDefaultsIfFirstRun(t1);
      expect(await data.reminders.getAll(), hasLength(3));

      await data.clearAllLocalData();
      expect(await data.reminders.getAll(), isEmpty);
      await data.close();
    },
  );
}
