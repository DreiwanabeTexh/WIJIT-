import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/app_data.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/features/alarm_feature.dart';
import 'package:wijit/data/models/app_settings.dart';
import 'package:wijit/data/models/timer_entry.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/installed_app.dart';
import 'package:wijit/platform/overlay_request.dart';
import 'package:wijit/ui/alarm/alarm_view_model.dart';
import 'package:wijit/ui/events/events_view_model.dart';
import 'package:wijit/ui/hub/hub_view_model.dart';
import 'package:wijit/ui/meds/meds_view_model.dart';
import 'package:wijit/ui/notes/notes_view_model.dart';
import 'package:wijit/ui/quiet_apps/quiet_apps_view_model.dart';
import 'package:wijit/ui/timer/timer_view_model.dart';

void main() {
  late Directory tempDir;
  late File dbFile;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wijit_e2e_data_');
    dbFile = File('${tempDir.path}${Platform.pathSeparator}wijit.sqlite');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'view-model writes survive force-stop, re-arm alarms/meds on openAppData, and auto-rearm after rang',
    () async {
      // Monday 2026-11-23 07:00
      final clock = FakeClock(DateTime(2026, 11, 23, 7, 0));
      final scheduler1 = FakeAlarmScheduler(clock);
      const installed = [
        InstalledApp(
          packageName: 'com.mobile.legends',
          label: 'Mobile Legends',
          isGameLikely: true,
        ),
        InstalledApp(
          packageName: 'com.android.chrome',
          label: 'Chrome',
          isGameLikely: false,
        ),
      ];

      // --- Session 1: user interacts with all real view-models ---
      final boot1 = await openAppData(
        open: () async => WijitDatabase.forFile(dbFile),
        scheduler: scheduler1,
        clock: clock,
      );
      expect(boot1, isNotNull);

      final hub1 = RepositoryHubViewModel.fromData(boot1!.data, clock: clock);
      final notes1 = RepositoryNotesViewModel(boot1.data.notes, clock: clock);
      final alarms1 = RepositoryAlarmViewModel(
        boot1.data.reminders,
        clock: clock,
        alarmScheduler: scheduler1,
      );
      final timers1 = RepositoryTimerViewModel(boot1.data.timers, clock: clock);
      final meds1 = RepositoryMedsViewModel(
        boot1.data.meds,
        clock: clock,
        alarmScheduler: scheduler1,
      );
      final events1 = RepositoryEventsViewModel(
        boot1.data.events,
        clock: clock,
      );
      final quiet1 = RepositoryQuietAppsViewModel(
        installedApps: FakeInstalledApps(installed),
        quietApps: boot1.data.quietApps,
        clock: clock,
      );

      await Future.wait([
        hub1.refresh(),
        notes1.refresh(),
        alarms1.refresh(),
        timers1.refresh(),
        meds1.refresh(),
        events1.refresh(),
        quiet1.refresh(),
      ]);

      expect(hub1.quickReminders, hasLength(3));
      await hub1.updateSettings(
        AppSettings(
          overlayCorner: OverlayCorner.bottomLeft,
          retractSeconds: 9,
          defaultSnoozeMinutes: 15,
          hardRemindersBypassDnd: true,
          backgroundModeEnabled: true,
        ),
      );
      await notes1.addNote(
        title: 'Defense checklist',
        content: 'Bring USB cable',
        isPinned: true,
      );
      final createdAlarm = await alarms1.addAlarm(
        title: 'Morning class',
        timeOfDayMinutes: 8 * 60,
        repeatDays: const {1, 2, 3, 4, 5},
      );
      final createdTimer = await timers1.addTimer(
        label: 'Study block',
        durationSeconds: 1500,
      );
      await timers1.startTimer(createdTimer.id);
      await meds1.addMedication(
        name: 'Vitamin C',
        dosage: '500 mg',
        scheduleMinutesOfDay: const [8 * 60 + 30, 20 * 60],
      );
      await events1.addEvent(
        title: 'Leap Birthday',
        eventDate: DateTime(2000, 2, 29, 9, 0),
        isBirthday: true,
      );
      expect(await quiet1.addAllLikelyGames(), 1);

      // 1 alarm + 2 med doses armed in scheduler1
      expect(await scheduler1.pending(), hasLength(3));

      // --- Simulate force-stop: close DB & lose OS scheduled alarms ---
      await boot1.coordinator.dispose();
      await boot1.data.close();

      // --- Session 2: fresh relaunch via openAppData() ---
      final scheduler2 = FakeAlarmScheduler(clock);
      expect(await scheduler2.pending(), isEmpty);

      final boot2 = await openAppData(
        open: () async => WijitDatabase.forFile(dbFile),
        scheduler: scheduler2,
        clock: clock,
      );
      expect(boot2, isNotNull);
      addTearDown(() async {
        await boot2!.coordinator.dispose();
        await boot2.data.close();
      });

      // All 3 hard alarms/med doses were automatically re-armed on startup!
      final rearmed = await scheduler2.pending();
      expect(rearmed, hasLength(3));
      expect(rearmed.where((r) => r.kind == AlarmKind.alarm), hasLength(1));
      expect(
        rearmed.where((r) => r.kind == AlarmKind.medication),
        hasLength(2),
      );

      // Fresh view-models see all persisted state (and defaults were NOT re-seeded)
      final hub2 = RepositoryHubViewModel.fromData(boot2!.data, clock: clock);
      final notes2 = RepositoryNotesViewModel(boot2.data.notes, clock: clock);
      final alarms2 = RepositoryAlarmViewModel(
        boot2.data.reminders,
        clock: clock,
        alarmScheduler: scheduler2,
      );
      final timers2 = RepositoryTimerViewModel(boot2.data.timers, clock: clock);
      final meds2 = RepositoryMedsViewModel(
        boot2.data.meds,
        clock: clock,
        alarmScheduler: scheduler2,
      );
      final events2 = RepositoryEventsViewModel(
        boot2.data.events,
        clock: clock,
      );

      await Future.wait([
        hub2.refresh(),
        notes2.refresh(),
        alarms2.refresh(),
        timers2.refresh(),
        meds2.refresh(),
        events2.refresh(),
      ]);

      expect(hub2.quickReminders, hasLength(3));
      expect(hub2.settings.overlayCorner, OverlayCorner.bottomLeft);
      expect(hub2.settings.retractSeconds, 9);
      expect(hub2.quietApps.map((q) => q.packageName), ['com.mobile.legends']);
      expect(notes2.notes.single.title, 'Defense checklist');
      expect(notes2.notes.single.isPinned, isTrue);
      expect(alarms2.alarms.single.title, 'Morning class');
      expect(timers2.timers.single.status, TimerStatus.running);
      expect(timers2.timers.single.endsAt, DateTime(2026, 11, 23, 7, 25));
      expect(meds2.medications.single.name, 'Vitamin C');
      expect(events2.birthdays.single.title, 'Leap Birthday');

      // Advance to 08:00 and ring the weekday alarm -> coordinator auto-rearms Tuesday 08:00
      clock.advance(const Duration(hours: 1));
      final alarmNativeId = AlarmFeature.nativeAlarmIdFor(createdAlarm.id);
      scheduler2.fire(alarmNativeId);
      // Allow async stream listener to finish rescheduling
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final afterRing = await scheduler2.pending();
      final nextAlarm = afterRing.firstWhere((r) => r.id == alarmNativeId);
      expect(nextAlarm.at, DateTime(2026, 11, 24, 8, 0));
    },
  );
}
