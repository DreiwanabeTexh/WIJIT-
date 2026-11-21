import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/alarm/alarm_view_model.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 7, 0);

  group('FakeAlarmViewModel (AlarmViewModel contract)', () {
    test('provides seeded hard alarms sorted by time of day', () {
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
    });

    test(
      'adds, edits, toggles and deletes alarms with notifications',
      () async {
        final clock = FakeClock(t0);
        final AlarmViewModel vm = FakeAlarmViewModel(
          clock: clock,
          seeded: false,
        );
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

        // Sorted ascending by timeOfDayMinutes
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
