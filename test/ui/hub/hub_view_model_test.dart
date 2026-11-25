import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/models/app_settings.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/overlay_request.dart';
import 'package:wijit/ui/hub/hub_view_model.dart';

void _runHubContractTests(
  String label,
  Future<HubViewModel> Function(FakeClock clock, {required bool seeded})
  createVm,
) {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  group(label, () {
    test(
      'toggles and updates quick reminder interval and daily time',
      () async {
        final clock = FakeClock(t0);
        final vm = await createVm(clock, seeded: true);
        var notifications = 0;
        vm.addListener(() => notifications++);

        final intervalReminder = vm.quickReminders.firstWhere(
          (r) => r.intervalMinutes != null,
        );
        final dailyReminder = vm.quickReminders.firstWhere(
          (r) => r.timeOfDayMinutes != null,
        );

        await vm.toggleQuickReminder(intervalReminder.id, false);
        expect(
          vm.quickReminders
              .firstWhere((r) => r.id == intervalReminder.id)
              .enabled,
          isFalse,
        );

        await vm.updateQuickReminderInterval(intervalReminder.id, 90);
        expect(
          vm.quickReminders
              .firstWhere((r) => r.id == intervalReminder.id)
              .intervalMinutes,
          90,
        );

        await vm.updateQuickReminderDailyTime(dailyReminder.id, 22 * 60 + 30);
        expect(
          vm.quickReminders
              .firstWhere((r) => r.id == dailyReminder.id)
              .timeOfDayMinutes,
          22 * 60 + 30,
        );
        expect(notifications, greaterThanOrEqualTo(3));
      },
    );

    test('dismisses one deferred nudge and clears remaining queue', () async {
      final vm = await createVm(FakeClock(t0), seeded: true);
      final initialCount = vm.deferredCount;
      expect(initialCount, greaterThanOrEqualTo(2));

      final firstId = vm.deferredQueue.first.id;
      await vm.dismissDeferred(firstId);
      expect(vm.deferredCount, initialCount - 1);
      expect(vm.deferredQueue.any((n) => n.id == firstId), isFalse);

      await vm.clearDeferredQueue();
      expect(vm.deferredQueue, isEmpty);
      expect(vm.deferredCount, 0);
    });

    test('adds and removes quiet apps and updates settings', () async {
      final vm = await createVm(FakeClock(t0), seeded: false);
      expect(vm.quietApps, isEmpty);

      await vm.addQuietApp(
        packageName: 'com.riotgames.league.wildrift',
        displayName: 'Wild Rift',
      );
      expect(vm.quietApps, hasLength(1));
      expect(vm.quietApps.first.packageName, 'com.riotgames.league.wildrift');

      await vm.removeQuietApp('com.riotgames.league.wildrift');
      expect(vm.quietApps, isEmpty);

      final updated = AppSettings(
        overlayCorner: OverlayCorner.bottomLeft,
        retractSeconds: 9,
        defaultSnoozeMinutes: 5,
        hardRemindersBypassDnd: true,
        backgroundModeEnabled: true,
      );
      await vm.updateSettings(updated);
      expect(vm.settings, updated);

      await vm.refresh();
      expect(vm.settings, updated);
    });

    test(
      'clearError clears errorMessage and notifies only when non-null',
      () async {
        final vm = await createVm(FakeClock(t0), seeded: false);
        await expectLater(
          () => vm.addQuietApp(packageName: '  ', displayName: 'Invalid'),
          throwsArgumentError,
        );
        expect(vm.errorMessage, isNotNull);

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.clearError();
        expect(vm.errorMessage, isNull);
        expect(notifications, 1);

        vm.clearError();
        expect(notifications, 1);
      },
    );

    test('resetSettingsToDefaults restores default AppSettings', () async {
      final vm = await createVm(FakeClock(t0), seeded: false);
      await vm.updateSettings(
        AppSettings(
          overlayCorner: OverlayCorner.bottomLeft,
          retractSeconds: 8,
          defaultSnoozeMinutes: 5,
          hardRemindersBypassDnd: false,
          backgroundModeEnabled: true,
        ),
      );
      expect(vm.settings, isNot(const AppSettings.defaults()));

      await vm.resetSettingsToDefaults();
      expect(vm.settings, const AppSettings.defaults());
    });
  });
}

void main() {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  test(
    'FakeHubViewModel exposes seeded state synchronously on construction',
    () {
      final HubViewModel vm = FakeHubViewModel(clock: FakeClock(t0));
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNull);
      expect(vm.quickReminders, isNotEmpty);
      expect(vm.deferredQueue, isNotEmpty);
      expect(vm.deferredCount, vm.deferredQueue.length);
      expect(vm.quietApps, isNotEmpty);
      expect(vm.settings, const AppSettings.defaults());
    },
  );

  _runHubContractTests(
    'FakeHubViewModel (HubViewModel contract)',
    (clock, {required seeded}) async =>
        FakeHubViewModel(clock: clock, seeded: seeded),
  );

  _runHubContractTests(
    'RepositoryHubViewModel backed by Drift SQLite (HubViewModel contract)',
    (clock, {required seeded}) async {
      final data = WijitData.fromDatabase(WijitDatabase.inMemory());
      addTearDown(data.close);
      if (seeded) {
        await data.seedDefaultsIfFirstRun(clock.now());
        final r1 = (await data.reminders.getByKind(ReminderKind.water)).first;
        await data.deferredQueue.enqueue(
          DeferredNudgeDraft(
            reminderId: r1.id,
            title: 'Water',
            reason: SuppressionReason.game,
            queuedAt: clock.now().subtract(const Duration(minutes: 20)),
          ),
        );
        await data.deferredQueue.enqueue(
          DeferredNudgeDraft(
            reminderId: r1.id,
            title: 'Stretch',
            reason: SuppressionReason.call,
            queuedAt: clock.now().subtract(const Duration(minutes: 10)),
          ),
        );
      }
      final vm = RepositoryHubViewModel.fromData(data, clock: clock);
      await vm.refresh();
      return vm;
    },
  );

  test(
    'WijitData.resetToDefaults wipes all tables and re-seeds default wellness reminders',
    () async {
      final data = WijitData.fromDatabase(WijitDatabase.inMemory());
      addTearDown(data.close);
      await data.seedDefaultsIfFirstRun(t0);
      await data.settings.saveSettings(
        AppSettings(
          overlayCorner: OverlayCorner.bottomLeft,
          retractSeconds: 8,
          defaultSnoozeMinutes: 5,
          hardRemindersBypassDnd: false,
          backgroundModeEnabled: true,
        ),
      );
      await data.reminders.create(
        ReminderDraft(
          title: 'Custom alarm',
          kind: ReminderKind.alarm,
          priority: ReminderPriority.hard,
          scheduleType: ReminderScheduleType.dailyTime,
          timeOfDayMinutes: 7 * 60,
          createdAt: t0,
        ),
      );

      await data.resetToDefaults(t0.add(const Duration(hours: 1)));

      final reminders = await data.reminders.getAll();
      expect(reminders, hasLength(3));
      expect(reminders.map((r) => r.kind).toSet(), {
        ReminderKind.water,
        ReminderKind.stretch,
        ReminderKind.bedtime,
      });
      expect(await data.settings.getSettings(), const AppSettings.defaults());
    },
  );

  test(
    'RepositoryHubViewModel startWatching updates live and refreshSilently pulls cross-engine WAL writes without loading flicker',
    () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );

      final dir = await Directory.systemTemp.createTemp('wijit_hub_wal_');
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      final dbFile = File('${dir.path}${Platform.pathSeparator}wijit.sqlite');

      final clock = FakeClock(t0);
      final uiData = WijitData.fromDatabase(WijitDatabase.forFile(dbFile));
      final bgData = WijitData.fromDatabase(WijitDatabase.forFile(dbFile));
      addTearDown(() async {
        await bgData.close();
        await uiData.close();
      });

      await uiData.seedDefaultsIfFirstRun(t0);
      final vm = RepositoryHubViewModel.fromData(uiData, clock: clock);
      addTearDown(vm.dispose);

      // 1. Live same-engine watch picks up enqueue immediately.
      expect(vm.isWatching, isFalse);
      vm.startWatching();
      expect(vm.isWatching, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(vm.quickReminders, hasLength(3));
      expect(vm.deferredCount, 0);

      final waterId = vm.quickReminders.first.id;
      await uiData.deferredQueue.enqueue(
        DeferredNudgeDraft(
          reminderId: waterId,
          title: 'Water',
          reason: SuppressionReason.game,
          queuedAt: t0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(vm.deferredCount, 1);

      await vm.stopWatching();
      expect(vm.isWatching, isFalse);

      // 2. Second engine (backgroundMain) writes a deferred nudge to WAL SQLite;
      // refreshSilently pulls it on app resume without setting isLoading = true.
      await bgData.deferredQueue.enqueue(
        DeferredNudgeDraft(
          reminderId: waterId,
          title: 'Stretch',
          reason: SuppressionReason.fullscreenVideo,
          queuedAt: t0.add(const Duration(minutes: 5)),
        ),
      );

      final loadingStates = <bool>[];
      vm.addListener(() => loadingStates.add(vm.isLoading));
      await vm.refreshSilently();

      expect(vm.deferredCount, 2);
      expect(loadingStates, isNotEmpty);
      expect(loadingStates.every((loading) => loading == false), isTrue);
    },
  );
}
