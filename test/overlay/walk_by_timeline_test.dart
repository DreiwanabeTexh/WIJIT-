import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/stage_geometry.dart';
import 'package:wijit/overlay/walk_by_timeline.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet_motion.dart';

Duration s(num v) => Duration(microseconds: (v * 1e6).round());

void main() {
  const width = 360.0;
  const still = PuppetFrame();

  WalkByTimeline plan(OjoStage stage, {bool left = true, int retract = 10}) =>
      WalkByTimeline(
        stage: stage,
        left: left,
        retract: Duration(seconds: retract),
      );

  bool offScreen(double x) => x < -40 || x > width + 40;

  group('walk', () {
    test('in 2 s, talks, out 2 s, gone 200 ms before the window goes', () {
      final p = plan(OjoStage.walk);
      expect(p.talkStart, s(2));
      expect(p.end, s(9.8));
      expect(p.talkEnd, s(7.8));
      expect(offScreen(p.feetX(Duration.zero, width)), isTrue);
      expect(p.feetX(s(2), width), closeTo(width / 2, .01));
      expect(p.feetX(s(5), width), closeTo(width / 2, .01));
      expect(offScreen(p.feetX(s(9.8), width)), isTrue);
      expect(p.isOver(s(9.79)), isFalse);
      expect(p.isOver(s(9.8)), isTrue);
    });

    test('the talking part gets whatever time the retract leaves', () {
      for (final r in [8, 10, 12]) {
        final p = plan(OjoStage.walk, retract: r);
        expect(p.end, s(r - .2));
        expect(p.talkEnd - p.talkStart, s(r - .2 - 4));
      }
      // Clamped like every peek (8-12 s).
      expect(plan(OjoStage.walk, retract: 30).end, s(11.8));
      expect(plan(OjoStage.walk, retract: 2).end, s(7.8));
    });

    test('from the user\'s side across to the other', () {
      final l = plan(OjoStage.walk);
      expect(l.feetX(Duration.zero, width), lessThan(0));
      expect(l.feetX(s(9.8), width), greaterThan(width));
      final r = plan(OjoStage.walk, left: false);
      expect(r.feetX(Duration.zero, width), greaterThan(width));
      expect(r.feetX(s(9.8), width), lessThan(0));
    });

    test('waddles while moving, stands still while talking', () {
      final p = plan(OjoStage.walk);
      final walking = [
        for (var t = .5; t < 1.4; t += .05) p.gait(still, s(t)).legLDeg.abs(),
      ];
      expect(walking.reduce((a, b) => a > b ? a : b), greaterThan(6));
      for (var t = 2.0; t < 7.8; t += .1) {
        final f = p.gait(still, s(t));
        expect(f.legLDeg, 0, reason: '$t');
        expect(f.bodyDeg, 0, reason: '$t');
      }
      final out = [
        for (var t = 8.4; t < 9.6; t += .05) p.gait(still, s(t)).legLDeg.abs(),
      ];
      expect(out.reduce((a, b) => a > b ? a : b), greaterThan(6));
    });

    test('the bubble shows his line only while he stands and talks', () {
      final p = plan(OjoStage.walk);
      expect(p.bubbleOpen(s(1)), 0);
      expect(p.bubbleOpen(s(3)), 1);
      expect(p.lineAt(s(3)), WalkByLine.line);
      expect(p.bubbleOpen(s(7.8)), 0);
      expect(p.bubbleOpen(s(9)), 0);
    });

    test('waves when he stops, then talks', () {
      final p = plan(OjoStage.walk);
      expect(p.poseAt(s(2.5), OjoPose.talk), OjoPose.wave);
      expect(p.poseAt(s(6), OjoPose.talk), OjoPose.talk);
    });

    test('a joke shows its punchline halfway through the talking part', () {
      final p = plan(OjoStage.walk);
      expect(p.revealAt, s(4.9));
      expect(p.lineAt(s(4.8)), WalkByLine.line);
      expect(p.lineAt(s(5)), WalkByLine.reveal);
    });
  });

  group('run', () {
    test('crosses in about 2.6 s, the bubble riding along, then gone', () {
      final p = plan(OjoStage.run);
      expect(offScreen(p.feetX(Duration.zero, width)), isTrue);
      expect(offScreen(p.feetX(s(2.6), width)), isTrue);
      final mid = p.feetX(s(1.3), width);
      expect(mid, closeTo(width / 2, 20));
      expect(p.bubbleOpen(s(.3)), 0);
      expect(p.bubbleOpen(s(1.5)), 1);
      expect(p.bubbleOpen(s(2.6)), 0);
      expect(p.isOver(s(3)), isTrue, reason: 'the window may sit empty');
    });

    test('runs leaning into the way, faster steps', () {
      final p = plan(OjoStage.run);
      expect(p.gait(still, s(1)).eyes, PuppetEyes.happy);
      final leans = [for (var t = 0.0; t < 2.5; t += .01) p.gait(still, s(t))];
      final mean =
          leans.map((f) => f.bodyDeg).reduce((a, b) => a + b) / leans.length;
      expect(mean, closeTo(10, 1.5));
    });

    test('dust puffs at his steps, behind him, short-lived', () {
      final p = plan(OjoStage.run);
      final puffs = p.dust(s(1.2), width);
      expect(puffs, isNotEmpty);
      final x = p.feetX(s(1.2), width);
      for (final d in puffs) {
        expect(d.age, inInclusiveRange(0, .35));
        expect(d.x, lessThan(x), reason: 'behind him, he runs to the right');
      }
      expect(p.dust(s(3.2), width), isEmpty);
    });
  });

  group('trip', () {
    test('in 1.4 s, trips for 2.5 s, "Oops" before his line, out 1.8 s', () {
      final p = plan(OjoStage.trip);
      expect(p.gait(still, s(2.5)).bodyDeg, closeTo(85, 6), reason: 'lies');
      expect(p.dizzy(s(2.5)), isTrue);
      expect(p.dizzy(s(1)), isFalse);
      expect(p.gait(still, s(3.7)).eyes, PuppetEyes.sad);
      expect(p.lineAt(s(4.2)), WalkByLine.oops);
      expect(p.bubbleOpen(s(4.2)), 1);
      expect(p.lineAt(s(6)), WalkByLine.line);
      expect(p.talkEnd, s(9.8 - 1.8));
      expect(offScreen(p.feetX(s(9.8), width)), isTrue);
      expect(WalkByTimeline.oops, "Oops! I'm okay! 😅");
    });

    test('sad and pouting right after getting up, then happy', () {
      final p = plan(OjoStage.trip);
      final up = p.gait(still, s(4));
      expect(up.eyes, PuppetEyes.sad);
      expect(up.mouth, PuppetMouth.pout);
      expect(p.poseAt(s(4.8), OjoPose.talk), OjoPose.wave);
    });

    test('tips over toward the way he walks', () {
      expect(
        plan(OjoStage.trip, left: false).gait(still, s(2.5)).bodyDeg,
        lessThan(-80),
      );
    });

    test('the walk blends into the stumble, no snap', () {
      final p = plan(OjoStage.trip);
      PuppetFrame? prev;
      for (var t = 1.2; t < 2; t += .004) {
        final f = p.gait(still, s(t));
        if (prev != null) {
          expect((f.legLDeg - prev.legLDeg).abs(), lessThan(2.5), reason: '$t');
          expect((f.bodyDeg - prev.bodyDeg).abs(), lessThan(2), reason: '$t');
        }
        prev = f;
      }
    });

    test('at 8 s his own line still gets a moment', () {
      final p = plan(OjoStage.trip, retract: 8);
      expect(p.talkEnd - p.lineStart, greaterThanOrEqualTo(s(.8)));
    });
  });

  test('reduce motion: in place, the line all along, a fade in and out', () {
    for (final stage in [OjoStage.walk, OjoStage.run, OjoStage.trip]) {
      final p = WalkByTimeline(
        stage: stage,
        left: true,
        retract: const Duration(seconds: 10),
        reduce: true,
      );
      expect(p.feetX(s(1), width), width / 2);
      expect(p.feetX(s(9), width), width / 2);
      expect(p.gait(still, s(1)).legLDeg, 0);
      expect(p.gait(still, s(2.5)).bodyDeg, 0);
      expect(p.lineAt(s(1)), WalkByLine.line);
      expect(p.bubbleOpen(s(1)), 1);
      expect(p.fade(Duration.zero), 0);
      expect(p.fade(s(1)), 1);
      expect(p.fade(s(9.8)), 0);
      expect(p.dust(s(1), width), isEmpty);
      expect(p.dizzy(s(2.5)), isFalse);
    }
  });
}
