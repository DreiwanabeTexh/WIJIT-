import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/timer_entry.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/timer/timer_view_model.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 10, 0);

  group('FakeTimerViewModel (TimerViewModel contract)', () {
    test('provides seeded sample timers by default', () {
      final TimerViewModel vm = FakeTimerViewModel(clock: FakeClock(t0));
      expect(vm.timers, isNotEmpty);
    });

    test(
      'creates, starts, pauses (computing remaining via Clock), resets and deletes',
      () async {
        final clock = FakeClock(t0);
        final TimerViewModel vm = FakeTimerViewModel(
          clock: clock,
          seeded: false,
        );
        var notifications = 0;
        vm.addListener(() => notifications++);

        final created = await vm.addTimer(
          label: 'Pomodoro',
          durationSeconds: 1500,
        );
        expect(created.status, TimerStatus.idle);
        expect(created.remainingSeconds, 1500);

        await vm.startTimer(created.id);
        final running = vm.timers.first;
        expect(running.status, TimerStatus.running);
        expect(running.startedAt, t0);
        expect(running.endsAt, t0.add(const Duration(seconds: 1500)));

        // Advance 5 minutes (300 s), then pause -> remaining becomes 1200 s
        clock.advance(const Duration(seconds: 300));
        await vm.pauseTimer(created.id);
        final paused = vm.timers.first;
        expect(paused.status, TimerStatus.paused);
        expect(paused.remainingSeconds, 1200);
        expect(paused.endsAt, isNull);

        // Reset restores full duration and idle state
        await vm.resetTimer(created.id);
        final reset = vm.timers.first;
        expect(reset.status, TimerStatus.idle);
        expect(reset.remainingSeconds, 1500);
        expect(reset.startedAt, isNull);
        expect(reset.endsAt, isNull);

        await vm.deleteTimer(created.id);
        expect(vm.timers, isEmpty);
        expect(notifications, greaterThanOrEqualTo(5));
      },
    );
  });
}
