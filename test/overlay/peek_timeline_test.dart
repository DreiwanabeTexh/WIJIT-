import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/peek_timeline.dart';

Duration ms(int v) => Duration(milliseconds: v);

void main() {
  PeekTimeline plan({int retractSeconds = 10, Duration? tap}) => PeekTimeline(
    retract: Duration(seconds: retractSeconds),
    tappedAt: tap,
  );

  group('enter', () {
    test('OJO slides in over 650 ms with an ease-out-back overshoot', () {
      final p = plan();
      expect(p.ojoIn(ms(0)), 0);
      expect(p.ojoIn(ms(650)), closeTo(1, 1e-9));
      final peak = [
        for (var t = 0; t <= 650; t += 10) p.ojoIn(ms(t)),
      ].reduce((a, b) => a > b ? a : b);
      expect(peak, greaterThan(1.02), reason: 'springs a little past home');
      expect(p.ojoIn(ms(2000)), 1);
    });

    test('the bubble pops in from the tail 400 to 700 ms, after OJO', () {
      final p = plan();
      expect(p.bubbleIn(ms(0)), 0);
      expect(p.bubbleIn(ms(399)), 0);
      expect(p.bubbleIn(ms(550)), inExclusiveRange(0, 1));
      expect(p.bubbleIn(ms(700)), closeTo(1, 1e-9));
      expect(p.bubbleIn(ms(3000)), 1);
    });

    test('everything is still from 700 ms until the exit', () {
      final p = plan();
      expect(p.isSteady(ms(699)), isFalse);
      expect(p.isSteady(ms(700)), isTrue);
      expect(p.isSteady(p.exitStart - ms(1)), isTrue);
      expect(p.isSteady(p.exitStart), isFalse);
    });
  });

  group('timeout exit', () {
    test('starts 850 ms before the deadline and is over 200 ms before it', () {
      final p = plan();
      expect(p.exitStart, ms(10000 - 850));
      expect(p.exitEnd, ms(10000 - 200));
    });

    test('follows the retract time, which is clamped to 8-12 s', () {
      expect(plan(retractSeconds: 8).exitStart, ms(8000 - 850));
      expect(plan(retractSeconds: 12).exitStart, ms(12000 - 850));
      expect(plan(retractSeconds: 3).retract, const Duration(seconds: 8));
      expect(plan(retractSeconds: 99).retract, const Duration(seconds: 12));
    });

    test('the bubble shrinks into the tail, then OJO slides out', () {
      final p = plan();
      final s = p.exitStart;
      expect(p.bubbleIn(s), 1);
      expect(p.bubbleIn(s + ms(110)), inExclusiveRange(0, 1));
      expect(p.bubbleIn(s + ms(220)), 0);
      expect(p.ojoIn(s + ms(200)), 1, reason: 'OJO waits for the bubble');
      expect(p.ojoIn(s + ms(425)), inExclusiveRange(0, 1));
      expect(p.ojoIn(p.exitEnd), closeTo(0, 1e-9));
      expect(p.ojoIn(p.exitEnd + ms(500)), 0);
    });

    test('nothing hops and no action is reported without a tap', () {
      final p = plan();
      expect(p.hops, isFalse);
      expect(p.hop(ms(3000)), isNull);
      expect(p.actionAt, isNull);
    });
  });

  group('tap', () {
    test('the exit starts at the tap, takes 650 ms, then the action goes', () {
      final p = plan(tap: ms(3000));
      expect(p.hops, isTrue);
      expect(p.exitStart, ms(3000));
      expect(p.exitEnd, ms(3650));
      expect(p.actionAt, ms(3650));
      expect(
        p.exitEnd - p.exitStart,
        lessThanOrEqualTo(ms(800)),
        reason: 'it has to feel snappy',
      );
    });

    test('OJO hops for 280 ms, then slides out while the bubble shrinks', () {
      final p = plan(tap: ms(3000));
      expect(p.hop(ms(2999)), isNull);
      expect(p.hop(ms(3000)), 0);
      expect(p.hop(ms(3140)), closeTo(.5, 1e-9));
      expect(p.hop(ms(3280)), isNull);
      expect(p.bubbleIn(ms(3220)), 0);
      expect(p.ojoIn(ms(3200)), 1);
      expect(p.ojoIn(ms(3650)), closeTo(0, 1e-9));
    });

    test('a tap while he is still coming in leaves from where he is', () {
      final p = plan(tap: ms(600));
      expect(p.hops, isTrue);
      expect(p.ojoIn(ms(650)), lessThanOrEqualTo(1.2));
      expect(p.ojoIn(p.exitEnd), closeTo(0, 1e-9));
    });

    test('a tap too late for the hop is reported at once', () {
      final late = plan(tap: ms(10000 - 850));
      expect(late.hops, isFalse);
      expect(late.actionAt, ms(10000 - 850));
      expect(late.exitStart, ms(10000 - 850), reason: 'the timeout exit runs');
      final later = plan(tap: ms(9500));
      expect(later.hops, isFalse);
      expect(later.actionAt, ms(9500));
      expect(later.hop(ms(9600)), isNull);
    });

    test('the last tap that hops still finishes before the deadline', () {
      final p = plan(tap: ms(10000 - 850 - 1));
      expect(p.hops, isTrue);
      expect(p.actionAt, lessThan(const Duration(seconds: 10)));
    });
  });

  group('reduce motion', () {
    test('fades in over 200 ms and out over 200 ms from the exit start', () {
      final p = plan();
      expect(p.fade(ms(0)), 0);
      expect(p.fade(ms(100)), closeTo(.5, 1e-9));
      expect(p.fade(ms(200)), 1);
      expect(p.fade(p.exitStart), 1);
      expect(p.fade(p.exitStart + ms(100)), closeTo(.5, 1e-9));
      expect(p.fade(p.exitStart + ms(200)), 0);
    });
  });

  group('a late start (spec 015 sneak)', () {
    test('the enter starts late, the timeout exit does not move', () {
      final p = PeekTimeline(
        retract: const Duration(seconds: 10),
        start: ms(3000),
      );
      expect(p.ojoIn(ms(2900)), 0);
      expect(p.bubbleIn(ms(3399)), 0);
      expect(p.ojoIn(ms(3650)), closeTo(1, 1e-9));
      expect(p.bubbleIn(ms(3700)), closeTo(1, 1e-9));
      expect(p.isSteady(ms(3500)), isFalse);
      expect(p.isSteady(ms(3800)), isTrue);
      expect(p.exitStart, plan().exitStart);
      expect(p.ojoIn(ms(9800)), closeTo(0, 1e-9));
    });

    test('a tap after the late start hops as usual', () {
      final p = PeekTimeline(start: ms(3000), tappedAt: ms(5000));
      expect(p.hops, isTrue);
      expect(p.hop(ms(5100)), isNotNull);
      expect(p.ojoIn(ms(5650)), closeTo(0, 1e-9));
    });
  });
}
