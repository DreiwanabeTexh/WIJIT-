import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/overlay_choreography.dart';

Duration ms(int v) => Duration(milliseconds: v);

void main() {
  const retract = Duration(seconds: 10);

  OverlayChoreography walker([Duration? tap]) =>
      OverlayChoreography(pose: 'idle', retract: retract, tappedAt: tap);
  OverlayChoreography riser([Duration? tap]) =>
      OverlayChoreography(pose: 'peek', retract: retract, tappedAt: tap);

  group('who walks in', () {
    test('idle, happy and talk walk in; peek, sleepy and shh rise', () {
      for (final p in ['idle', 'happy', 'talk']) {
        expect(OverlayChoreography(pose: p).walksIn, isTrue, reason: p);
      }
      for (final p in ['peek', 'sleepy', 'shh', 'nonsense']) {
        expect(OverlayChoreography(pose: p).walksIn, isFalse, reason: p);
      }
    });
  });

  group('exit before the retract deadline', () {
    test(
      'the exit starts 1150 ms before and ends 450 ms before the deadline',
      () {
        for (final c in [walker(), riser()]) {
          expect(c.exitStart, ms(10000 - 1150));
          expect(c.exitEnd, ms(10000 - 450));
        }
      },
    );

    test('a shorter or longer retract moves the exit with it', () {
      for (final s in [8, 9, 12]) {
        final c = OverlayChoreography(
          pose: 'idle',
          retract: Duration(seconds: s),
        );
        expect(c.exitEnd, Duration(seconds: s) - ms(450));
      }
    });

    test('retract outside 8-12 s is clamped (constitution V)', () {
      expect(
        OverlayChoreography(
          pose: 'idle',
          retract: const Duration(seconds: 30),
        ).retract,
        const Duration(seconds: 12),
      );
      expect(
        OverlayChoreography(
          pose: 'idle',
          retract: const Duration(seconds: 2),
        ).retract,
        const Duration(seconds: 8),
      );
    });

    test(
      'whenever the user taps, everything is gone 450 ms before the deadline',
      () {
        for (final base in [walker, riser]) {
          for (var tap = 0; tap <= 12000; tap += 50) {
            final c = base(ms(tap));
            expect(
              c.exitEnd <= retract - ms(450),
              isTrue,
              reason: 'tap at $tap',
            );
            expect(c.exitStart <= c.exitEnd - ms(700), isTrue);
          }
        }
      },
    );

    test('nothing is visible once the exit is over', () {
      for (final c in [walker(), riser(), walker(ms(3000))]) {
        for (final t in [c.exitEnd, c.exitEnd + ms(1), retract]) {
          expect(c.exitProgress(t), 1);
          expect(c.ojoOpacity(t), 0, reason: '$t');
          expect(c.bubbleOpacity(t), 0, reason: '$t');
        }
      }
    });

    test('before the exit OJO and the bubble are fully shown', () {
      for (final c in [walker(), riser()]) {
        final t = c.exitStart - ms(1);
        expect(c.exitProgress(t), 0);
        expect(c.ojoOpacity(t), 1);
        expect(c.bubbleOpacity(t), 1);
        expect(c.bubbleScale(t), 1);
      }
    });
  });

  group('entering', () {
    test(
      'a walker walks in over 700 ms on walk_1 / walk_2, mirrored by the app',
      () {
        final c = walker();
        expect(c.walkProgress(ms(0)), 0);
        expect(c.walkProgress(ms(350)), closeTo(.5, .001));
        expect(c.walkProgress(ms(700)), 1);
        final frames = [for (var t = 0; t < 700; t += 20) c.frameAt(ms(t))];
        expect(frames.toSet(), {'walk_1', 'walk_2'});
        expect(frames.first, 'walk_1');
      },
    );

    test(
      'the bubble springs open after the walk; a riser opens it at once',
      () {
        final w = walker();
        expect(w.bubbleProgress(ms(600)), 0);
        expect(w.bubbleProgress(ms(1150)), 1);
        expect(w.bubbleOpacity(ms(0)), 0);
        final r = riser();
        expect(r.bubbleProgress(ms(0)), 0);
        expect(r.bubbleProgress(ms(450)), 1);
      },
    );

    test(
      'OJO is hidden (ducked) while walking and rises behind the bubble',
      () {
        final w = walker();
        expect(w.riseProgress(ms(300)), 0);
        expect(w.riseProgress(ms(1300)), 1);
        final r = riser();
        expect(r.riseProgress(ms(0)), 0);
        expect(r.riseProgress(ms(850)), 1);
      },
    );

    test('a walker waves twice, then settles on his pose', () {
      final w = walker();
      final waves = [
        for (var t = 1000; t < 1800; t += 20) w.frameAt(ms(t), seed: 1),
      ];
      expect(waves.toSet(), {'wave_1', 'wave_2'});
      expect(w.frameAt(ms(1900), seed: 1), 'idle2');
      expect(w.frameAt(ms(8000), seed: 1), anyOf('idle2', 'blink'));
    });

    test('a riser keeps its own pose from the start', () {
      expect(riser().frameAt(ms(0)), 'peek');
      expect(OverlayChoreography(pose: 'shh').frameAt(ms(5000)), 'shh');
      expect(
        OverlayChoreography(pose: 'sleepy').frameAt(ms(4000)),
        'sleepy2', // 850 ms in, 3 s per frame
      );
    });
  });

  group('tap', () {
    test('the hop is 320 ms of happy, then the exit follows at once', () {
      final c = walker(ms(5000));
      expect(c.hops, isTrue);
      expect(c.exitStart, ms(5320));
      expect(c.hopProgress(ms(4999)), isNull);
      expect(c.hopProgress(ms(5000)), 0);
      expect(c.hopProgress(ms(5160)), closeTo(.5, .001));
      expect(c.hopProgress(ms(5320)), isNull);
      expect(c.frameAt(ms(5100)), 'happy');
      expect(
        c.actionAt,
        c.exitEnd,
        reason: 'the app reports the tap when OJO is gone',
      );
    });

    test('a tap before OJO settles waits for him to settle', () {
      expect(walker(ms(200)).exitStart, ms(1300 + 320));
      expect(riser(ms(200)).exitStart, ms(850 + 320));
    });

    test(
      'a tap after the timeout exit started does not hop; report it now',
      () {
        final c = walker(ms(9000));
        expect(c.hops, isFalse);
        expect(c.exitStart, ms(10000 - 1150));
        expect(c.actionAt, ms(9000));
      },
    );

    test(
      'walking out on the way off shows walk frames, ducking shows happy',
      () {
        final c = walker(ms(5000));
        expect(c.frameAt(c.exitStart + ms(100)), 'happy');
        expect(
          {for (var t = 300; t < 700; t += 20) c.frameAt(c.exitStart + ms(t))},
          {'walk_1', 'walk_2'},
        );
      },
    );
  });

  group('exit', () {
    test('the bubble fades after OJO has started to duck, gone by 450 ms', () {
      final c = walker();
      expect(c.bubbleOpacity(c.exitStart + ms(100)), 1);
      expect(c.bubbleOpacity(c.exitStart + ms(300)), closeTo(.5, .001));
      expect(c.bubbleOpacity(c.exitStart + ms(450)), 0);
    });

    test('a walker ducks, then walks out; a riser ducks and fades', () {
      final w = walker();
      expect(w.riseProgress(w.exitStart), 1);
      expect(w.riseProgress(w.exitStart + ms(250)), 0, reason: 'ducked');
      expect(w.walkOutProgress(w.exitStart + ms(250)), 0);
      expect(w.walkOutProgress(w.exitEnd), 1);
      final r = riser();
      expect(r.riseProgress(r.exitStart + ms(400)), 0);
      expect(r.walkOutProgress(r.exitEnd), 0, reason: 'no walking out');
    });
  });
}
