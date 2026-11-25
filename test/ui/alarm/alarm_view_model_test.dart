import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_reminder_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/ui/alarm/alarm_view_model.dart';

class _ToggleRefusingAlarmScheduler implements AlarmScheduler {
  _ToggleRefusingAlarmScheduler(this._delegate);

  final FakeAlarmScheduler _delegate;
  String? refuseReason;

  @override
  Future<void> schedule(AlarmRequest request) async {
    if (refuseReason != null) throw AlarmRefused(refuseReason!);
    await _delegate.schedule(request);
  }

  @override
  Future<void> cancel(int id) => _delegate.cancel(id);

  @override
  Future<List<AlarmRequest>> pending() => _delegate.pending();

  @override
  Stream<AlarmEvent> get events => _delegate.events;
}

void _runAlarmContractTests(
  String label,
  Future<AlarmViewModel> Function(FakeClock clock) createEmptyVm,
) {
  final t0 = DateTime(2026, 11, 22, 7, 0);

  group(label, () {
    test(
      'adds, edits, toggles and deletes alarms with notifications',
      () async {
        final clock = FakeClock(t0);
        final vm = await createEmptyVm(clock);
        var notifications = 0;
        vm.addListener(() => notifications++);

        final lateAlarm = await vm.addAlarm(
          title: 'Afternoon lab',
          timeOfDayMinutes: 13 * 60 + 30,
        );
        final morningAlarm = await vm.addAlarm(
          title: 'Wake up',
          timeOfDayMinutes: 6 * 60 + 30,
          repeatDays: const {1, 2, 3, 4, 5},
        );

        expect(vm.alarms.map((a) => a.id).toList(), [
          morningAlarm.id,
          lateAlarm.id,
        ]);
        expect(morningAlarm.scheduleType, ReminderScheduleType.weeklyDays);
        expect(lateAlarm.scheduleType, ReminderScheduleType.dailyTime);

        await vm.toggleAlarm(morningAlarm.id, false);
        expect(vm.alarms.first.enabled, isFalse);

        clock.advance(const Duration(minutes: 10));
        await vm.editAlarm(
          lateAlarm.copyWith(title: 'Capstone lab', updatedAt: clock.now()),
        );
        expect(vm.alarms.last.title, 'Capstone lab');

        await vm.deleteAlarm(morningAlarm.id);
        expect(vm.alarms.map((a) => a.id).toList(), [lateAlarm.id]);

        await vm.refresh();
        expect(vm.alarms, hasLength(1));
        expect(notifications, greaterThanOrEqualTo(5));
      },
    );
  });
}

void main() {
  final t0 = DateTime(2026, 11, 22, 7, 0);

  test(
    'FakeAlarmViewModel provides seeded hard alarms sorted by time of day',
    () {
      final AlarmViewModel vm = FakeAlarmViewModel(clock: FakeClock(t0));
      expect(vm.alarms, isNotEmpty);
      expect(
        vm.alarms.every(
          (a) =>
              a.kind == ReminderKind.alarm &&
              a.priority == ReminderPriority.hard,
        ),
        isTrue,
      );
    },
  );

  _runAlarmContractTests(
    'FakeAlarmViewModel (AlarmViewModel contract)',
    (clock) async => FakeAlarmViewModel(clock: clock, seeded: false),
  );

  _runAlarmContractTests(
    'RepositoryAlarmViewModel backed by Drift SQLite (AlarmViewModel contract)',
    (clock) async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryAlarmViewModel(
        DriftReminderRepository(db),
        clock: clock,
      );
      await vm.refresh();
      return vm;
    },
  );

  test(
    'RepositoryAlarmViewModel syncs native AlarmScheduler when provided',
    () async {
      final clock = FakeClock(t0);
      final scheduler = FakeAlarmScheduler(clock);
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryAlarmViewModel(
        DriftReminderRepository(db),
        clock: clock,
        alarmScheduler: scheduler,
      );

      final created = await vm.addAlarm(
        title: 'Class alarm',
        timeOfDayMinutes: 8 * 60,
      );
      expect(await scheduler.pending(), hasLength(1));
      expect((await scheduler.pending()).first.kind, AlarmKind.alarm);

      await vm.toggleAlarm(created.id, false);
      expect(await scheduler.pending(), isEmpty);

      await vm.toggleAlarm(created.id, true);
      expect(await scheduler.pending(), hasLength(1));

      await vm.deleteAlarm(created.id);
      expect(await scheduler.pending(), isEmpty);
    },
  );

  test(
    'RepositoryAlarmViewModel exposes syncWarning on AlarmRefused and supports clearSyncWarning & clearError',
    () async {
      final clock = FakeClock(t0);
      final scheduler = _ToggleRefusingAlarmScheduler(FakeAlarmScheduler(clock))
        ..refuseReason = 'exact_alarm_not_allowed';
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryAlarmViewModel(
        DriftReminderRepository(db),
        clock: clock,
        alarmScheduler: scheduler,
      );

      final created = await vm.addAlarm(
        title: 'Lab alarm',
        timeOfDayMinutes: 8 * 60,
      );
      expect(vm.alarms.map((a) => a.id), [created.id]);
      expect(vm.syncWarning, isNotNull);
      expect(vm.syncWarning!.toLowerCase(), contains('exact alarm'));

      var notifications = 0;
      vm.addListener(() => notifications++);
      vm.clearSyncWarning();
      expect(vm.syncWarning, isNull);
      expect(notifications, 1);
      // Idempotent no-op when already cleared
      vm.clearSyncWarning();
      expect(notifications, 1);

      // Re-trigger warning, then clear automatically on next successful sync
      await vm.toggleAlarm(created.id, true);
      expect(vm.syncWarning, isNotNull);
      scheduler.refuseReason = null;
      await vm.toggleAlarm(created.id, true);
      expect(vm.syncWarning, isNull);

      // Validation error cleared via clearError()
      await expectLater(
        () => vm.addAlarm(title: '   ', timeOfDayMinutes: 8 * 60),
        throwsArgumentError,
      );
      expect(vm.errorMessage, isNotNull);
      vm.clearError();
      expect(vm.errorMessage, isNull);
    },
  );
}
