import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/background/brain_runner.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/nudge_settings.dart';

const _free = ContextSnapshot(
  foregroundPackage: 'com.example.notes',
  isGameLikely: false,
  isFullscreenLandscapeVideo: false,
  isInCall: false,
  isDnd: false,
);

void main() {
  group('BrainRunner', () {
    late List<String> calls;
    late BrainRunner runner;

    setUp(() {
      calls = [];
      runner = BrainRunner(
        start: () async => calls.add('start'),
        tick: () async => calls.add('tick'),
        dispose: () async => calls.add('dispose'),
      );
    });

    testWidgets('starts the brain and checks once right away', (tester) async {
      await runner.start();
      expect(calls, ['start', 'tick']);
      await runner.stop();
    });

    testWidgets('then checks every 30 seconds', (tester) async {
      await runner.start();
      await tester.pump(const Duration(seconds: 29));
      expect(calls.where((c) => c == 'tick'), hasLength(1));
      await tester.pump(const Duration(seconds: 1));
      expect(calls.where((c) => c == 'tick'), hasLength(2));
      await tester.pump(const Duration(seconds: 60));
      expect(calls.where((c) => c == 'tick'), hasLength(4));
      await runner.stop();
    });

    testWidgets('stop() ends the checks and disposes the brain', (
      tester,
    ) async {
      await runner.start();
      await runner.stop();
      await tester.pump(const Duration(minutes: 5));
      expect(calls, ['start', 'tick', 'dispose']);
    });

    testWidgets('a failing check is logged and the next one still runs', (
      tester,
    ) async {
      var ticks = 0;
      final r = BrainRunner(
        start: () async {},
        tick: () async {
          ticks++;
          throw StateError('boom');
        },
        dispose: () async {},
      );
      await r.start();
      await tester.pump(const Duration(seconds: 30));
      expect(ticks, 2);
      await r.stop();
    });
  });

  test(
    'buildOjoBrain wires the real repositories: a due nudge shows',
    () async {
      final clock = FakeClock(DateTime(2026, 12, 8, 10));
      final gate = FakeContextGate(const [_free], hasOverlay: true);
      final data = WijitData.inMemory();
      await data.reminders.create(
        ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 60,
          createdAt: clock.now(),
        ),
      );
      final brain = buildOjoBrain(data: data, gate: gate, clock: clock);
      await brain.start();
      clock.advance(const Duration(minutes: 61));
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
      await brain.dispose();
    },
  );

  test(
    "buildOjoBrain's bubbles carry the saved auto-retract seconds",
    () async {
      final clock = FakeClock(DateTime(2026, 12, 8, 10));
      final gate = FakeContextGate(const [_free], hasOverlay: true);
      final data = WijitData.inMemory();
      await data.settings.saveSettings(
        (await data.settings.getSettings()).copyWith(retractSeconds: 12),
      );
      await data.reminders.create(
        ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 60,
          createdAt: clock.now(),
        ),
      );
      final brain = buildOjoBrain(data: data, gate: gate, clock: clock);
      await brain.start();
      clock.advance(const Duration(minutes: 61));
      await brain.tick();
      expect(gate.shownRequests.single.retractSeconds, 12);
      await brain.dispose();
    },
  );

  test(
    "buildOjoBrain passes the user's settings: Gaming Gate off shows while gaming",
    () async {
      final clock = FakeClock(DateTime(2026, 12, 8, 10));
      const gaming = ContextSnapshot(
        foregroundPackage: 'com.example.game',
        isGameLikely: true,
        isFullscreenLandscapeVideo: false,
        isInCall: false,
        isDnd: false,
      );
      final gate = FakeContextGate(const [gaming], hasOverlay: true);
      final data = WijitData.inMemory();
      await data.reminders.create(
        ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 60,
          createdAt: clock.now(),
        ),
      );
      final brain = buildOjoBrain(
        data: data,
        gate: gate,
        clock: clock,
        userSettings: const FixedNudgeSettings(
          NudgeSettings(
            gamingGate: false,
            suppressWhenGaming: true,
            suppressWhenVideo: true,
            suppressWhenCall: true,
            suppressWhenDnd: true,
            tone: NudgeTone.cheerful,
            activeHours: {},
            poses: {},
          ),
        ),
      );
      await brain.start();
      clock.advance(const Duration(minutes: 61));
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
      await brain.dispose();
    },
  );
}
