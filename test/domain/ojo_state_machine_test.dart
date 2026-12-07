import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/domain/ojo_state_machine.dart';

final start = DateTime(2026, 12, 7, 10);
final water = OjoNudge(reminderId: 1, kind: ReminderKind.water, title: 'Water');
final screen = OjoNudge(
  reminderId: 4,
  kind: ReminderKind.screenTime,
  title: 'Screen break',
);

late FakeClock clock;
late OjoStateMachine ojo;

void main() {
  setUp(() {
    clock = FakeClock(start);
    ojo = OjoStateMachine(clock: clock, retractSeconds: 10, snoozeMinutes: 15);
  });

  group('peeking (US2 scenario 1)', () {
    test('starts idle', () {
      expect(ojo.state, OjoState.idle);
    });

    test('a due nudge the policy allows asks for a bubble and is peeking', () {
      final effects = ojo.nudgeDue(water, null);

      expect(ojo.state, OjoState.peeking);
      expect(effects, [
        isA<ShowBubble>().having((e) => e.nudge, 'nudge', water),
      ]);
    });

    test('once the overlay shows the bubble, OJO awaits a response', () {
      ojo.nudgeDue(water, null);

      final effects = ojo.overlayShown();

      expect(ojo.state, OjoState.awaitingResponse);
      expect(effects, isEmpty);
    });
  });

  group('busy phone (US2 scenario 2, FR-013)', () {
    test('a held nudge is reported with its reason and OJO stays idle', () {
      final effects = ojo.nudgeDue(water, SuppressionReason.game);

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<HoldNudge>()
            .having((e) => e.nudge, 'nudge', water)
            .having((e) => e.reason, 'reason', SuppressionReason.game)
            .having((e) => e.cause, 'cause', HoldCause.busyPhone),
      ]);
    });

    test('a screen-time nudge is dropped, never held (D7)', () {
      final effects = ojo.nudgeDue(screen, SuppressionReason.call);

      expect(ojo.state, OjoState.idle);
      expect(effects, [
        isA<DropNudge>().having((e) => e.nudge, 'nudge', screen),
      ]);
    });
  });
}
