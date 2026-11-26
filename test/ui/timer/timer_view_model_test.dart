import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_timer_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/models/timer_entry.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/timer/timer_view_model.dart';

void _runTimerContractTests(
  String label,
  Future<TimerViewModel> Function(FakeClock clock) createEmptyVm,
) {
  final t0 = DateTime(2026, 11, 22, 10, 0);

  group(label, () {
    test(
      'creates, starts, pauses (computing remaining via Clock), resets and deletes',
      () async {
        final clock = FakeClock(t0);
        final vm = await createEmptyVm(clock);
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

        clock.advance(const Duration(seconds: 300));
        await vm.pauseTimer(created.id);
        final paused = vm.timers.first;
        expect(paused.status, TimerStatus.paused);
        expect(paused.remainingSeconds, 1200);
        expect(paused.endsAt, isNull);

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

    test('clearError clears validation errorMessage', () async {
      final vm = await createEmptyVm(FakeClock(t0));
      await expectLater(
        () => vm.addTimer(label: ' ', durationSeconds: 60),
        throwsArgumentError,
      );
      expect(vm.errorMessage, isNotNull);
      vm.clearError();
      expect(vm.errorMessage, isNull);
    });

    test(
      'supports editTimer, live remainingSecondsFor, hasRunningTimers, and tick() auto-completion',
      () async {
        final clock = FakeClock(t0);
        final vm = await createEmptyVm(clock);
        addTearDown(vm.dispose);

        final timer = await vm.addTimer(label: 'Tea', durationSeconds: 120);
        expect(vm.hasRunningTimers, isFalse);
        expect(vm.remainingSecondsFor(timer), 120);

        await vm.editTimer(timer.id, label: 'Green tea', durationSeconds: 180);
        expect(vm.timers.first.label, 'Green tea');
        expect(vm.timers.first.durationSeconds, 180);

        await vm.startTimer(timer.id);
        expect(vm.hasRunningTimers, isTrue);

        clock.advance(const Duration(seconds: 50));
        expect(vm.remainingSecondsFor(vm.timers.first), 130);

        clock.advance(const Duration(seconds: 130));
        final completed = await vm.tick();
        expect(completed.map((t) => t.id), [timer.id]);
        expect(vm.timers.first.status, TimerStatus.completed);
        expect(vm.timers.first.remainingSeconds, 0);
        expect(vm.hasRunningTimers, isFalse);
      },
    );
  });
}

void main() {
  final t0 = DateTime(2026, 11, 22, 10, 0);

  test('FakeTimerViewModel provides seeded sample timers by default', () {
    final TimerViewModel vm = FakeTimerViewModel(clock: FakeClock(t0));
    expect(vm.timers, isNotEmpty);
  });

  _runTimerContractTests(
    'FakeTimerViewModel (TimerViewModel contract)',
    (clock) async => FakeTimerViewModel(clock: clock, seeded: false),
  );

  _runTimerContractTests(
    'RepositoryTimerViewModel backed by Drift SQLite (TimerViewModel contract)',
    (clock) async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryTimerViewModel(
        DriftTimerRepository(db),
        clock: clock,
      );
      await vm.refresh();
      return vm;
    },
  );

  test(
    'periodic ticker runs only when hasRunningTimers && hasListeners and auto-stops on completion or unlisten',
    () async {
      final clock = FakeClock(t0);
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryTimerViewModel(
        DriftTimerRepository(db),
        clock: clock,
        tickInterval: const Duration(milliseconds: 20),
      );
      addTearDown(vm.dispose);

      final timer = await vm.addTimer(label: 'Quick rest', durationSeconds: 10);
      await vm.startTimer(timer.id);
      // No listeners attached yet -> ticker stays idle!
      expect(vm.isTicking, isFalse);

      var notifications = 0;
      void listener() => notifications++;
      vm.addListener(listener);
      expect(vm.isTicking, isTrue);

      // Removing last listener immediately pauses the ticker.
      vm.removeListener(listener);
      expect(vm.isTicking, isFalse);

      // Re-attach listener, advance clock past endsAt -> periodic tick completes timer and stops ticking.
      vm.addListener(listener);
      expect(vm.isTicking, isTrue);
      clock.advance(const Duration(seconds: 10));
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(vm.timers.first.status, TimerStatus.completed);
      expect(vm.hasRunningTimers, isFalse);
      expect(vm.isTicking, isFalse);
      expect(notifications, greaterThanOrEqualTo(1));
    },
  );
}
