import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/app_settings.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/overlay_request.dart';
import 'package:wijit/ui/hub/hub_view_model.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  group('FakeHubViewModel (HubViewModel contract)', () {
    test(
      'exposes seeded quick reminders, deferred queue, quiet apps and settings',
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

    test(
      'toggles and updates quick reminder interval and daily time',
      () async {
        final clock = FakeClock(t0);
        final HubViewModel vm = FakeHubViewModel(clock: clock);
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
      final HubViewModel vm = FakeHubViewModel(clock: FakeClock(t0));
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
      final HubViewModel vm = FakeHubViewModel(
        clock: FakeClock(t0),
        seeded: false,
      );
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
  });
}
