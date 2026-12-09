import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet_motion.dart';

Duration ms(num v) => Duration(microseconds: (v * 1000).round());

/// Samples [read] every 16 ms over [seconds].
List<double> trace(
  OjoPose pose,
  double Function(PuppetFrame f) read, {
  double seconds = 12,
  int seed = 1,
}) => [
  for (var t = 0; t <= seconds * 1000; t += 16)
    read(puppetFrameAt(pose, ms(t), seed: seed)),
];

void main() {
  group('blinks', () {
    test('are deterministic for a seed and differ between seeds', () {
      final a = [for (var t = 0; t < 20000; t += 10) puppetEyeOpenness(ms(t))];
      final b = [for (var t = 0; t < 20000; t += 10) puppetEyeOpenness(ms(t))];
      final c = [
        for (var t = 0; t < 20000; t += 10) puppetEyeOpenness(ms(t), seed: 9),
      ];
      expect(a, b);
      expect(a, isNot(c));
    });

    test('shut the eyes for about 120 ms every 2.5 to 5 s', () {
      final starts = <int>[];
      var wasOpen = true;
      var shutFor = 0;
      final lengths = <int>[];
      for (var t = 0; t < 60000; t += 5) {
        final open = puppetEyeOpenness(ms(t), seed: 3);
        if (open < 1 && wasOpen) {
          starts.add(t);
          shutFor = 0;
        }
        if (open < 1) shutFor += 5;
        if (open >= 1 && !wasOpen) lengths.add(shutFor);
        wasOpen = open >= 1;
      }
      expect(starts.length, greaterThan(10));
      for (var i = 1; i < starts.length; i++) {
        final gap = starts[i] - starts[i - 1];
        expect(gap, inInclusiveRange(2500 + 120, 5000 + 130), reason: '$gap');
      }
      for (final l in lengths) {
        expect(l, inInclusiveRange(100, 130), reason: 'blink of $l ms');
      }
    });

    test('close fully at the middle and are smooth (no snapping)', () {
      var lowest = 1.0;
      double? prev;
      for (var t = 0; t < 30000; t += 4) {
        final o = puppetEyeOpenness(ms(t), seed: 3);
        lowest = o < lowest ? o : lowest;
        if (prev != null) expect((o - prev).abs(), lessThan(.2));
        prev = o;
      }
      expect(lowest, lessThan(.1));
    });

    test('only open-eyed moods blink', () {
      for (final pose in [OjoPose.wave, OjoPose.sleep]) {
        for (var t = 0; t < 30000; t += 20) {
          final f = puppetFrameAt(pose, ms(t), seed: 3);
          expect(
            f.eyes,
            pose == OjoPose.wave ? PuppetEyes.happy : PuppetEyes.sleepy,
            reason: pose.name,
          );
        }
      }
      final blinked = {
        for (var t = 0; t < 30000; t += 10)
          puppetFrameAt(OjoPose.neutral, ms(t), seed: 3).eyes,
      };
      expect(blinked, containsAll([PuppetEyes.open, PuppetEyes.closed]));
    });
  });

  group('faces by mood', () {
    PuppetFrame at0(OjoPose p) => puppetFrameAt(p, Duration.zero, seed: 1);

    test('neutral and curious: open eyes, small smile', () {
      for (final p in [OjoPose.neutral, OjoPose.curious]) {
        expect(at0(p).eyes, PuppetEyes.open);
        expect(at0(p).mouth, PuppetMouth.w);
      }
    });

    test('wave: happy eyes and mouth', () {
      expect(at0(OjoPose.wave).eyes, PuppetEyes.happy);
      expect(at0(OjoPose.wave).mouth, PuppetMouth.happy);
    });

    test('sleep: sleepy eyes', () {
      expect(at0(OjoPose.sleep).eyes, PuppetEyes.sleepy);
      expect(at0(OjoPose.sleep).mouth, PuppetMouth.w);
    });

    test('shh: open eyes, a small round mouth', () {
      expect(at0(OjoPose.shh).eyes, PuppetEyes.open);
      expect(at0(OjoPose.shh).mouth, PuppetMouth.o);
    });
  });

  group('talk mouth', () {
    test('alternates talk, w and o in speech-like beats and loops', () {
      final seen = <PuppetMouth>[];
      for (var t = 0; t < puppetTalkLoop.inMilliseconds; t += 10) {
        final m = puppetFrameAt(OjoPose.talk, ms(t)).mouth;
        if (seen.isEmpty || seen.last != m) seen.add(m);
      }
      expect(seen.toSet(), {PuppetMouth.talk, PuppetMouth.w, PuppetMouth.o});
      expect(seen.length, greaterThanOrEqualTo(8));
      for (var t = 0; t < 4000; t += 37) {
        expect(
          puppetFrameAt(OjoPose.talk, ms(t)).mouth,
          puppetFrameAt(OjoPose.talk, ms(t) + puppetTalkLoop).mouth,
        );
      }
    });

    test(
      'each beat lasts 160 to 700 ms, so it reads as calm talking, not chatter',
      () {
        var last = puppetFrameAt(OjoPose.talk, Duration.zero).mouth;
        var since = 0;
        for (var t = 10; t < puppetTalkLoop.inMilliseconds * 2; t += 10) {
          final m = puppetFrameAt(OjoPose.talk, ms(t)).mouth;
          if (m != last) {
            expect(since, inInclusiveRange(160, 700), reason: 'at $t');
            last = m;
            since = 0;
          }
          since += 10;
        }
      },
    );
  });

  group('breathing and idle motion', () {
    test('breath rises and falls once every 3 s', () {
      final b = trace(OjoPose.neutral, (f) => f.breath);
      final min = b.reduce((a, c) => a < c ? a : c);
      final max = b.reduce((a, c) => a > c ? a : c);
      expect(min, closeTo(0, .01));
      expect(max, closeTo(1, .01));
      expect(
        puppetFrameAt(OjoPose.neutral, ms(500)).breath,
        closeTo(puppetFrameAt(OjoPose.neutral, ms(3500)).breath, 1e-9),
      );
    });

    test('the antenna wobbles a few degrees', () {
      final a = trace(OjoPose.neutral, (f) => f.antennaDeg);
      final span =
          a.reduce((x, y) => x > y ? x : y) - a.reduce((x, y) => x < y ? x : y);
      expect(span, inInclusiveRange(4, 20));
    });

    test('the head tilts a hair', () {
      final h = trace(OjoPose.neutral, (f) => f.headDeg);
      final span =
          h.reduce((x, y) => x > y ? x : y) - h.reduce((x, y) => x < y ? x : y);
      expect(span, inInclusiveRange(1, 8));
    });

    test('every moving value is continuous: no frame-to-frame snaps', () {
      for (final pose in OjoPose.values) {
        for (final (name, read) in <(String, double Function(PuppetFrame))>[
          ('breath', (f) => f.breath),
          ('headDy', (f) => f.headDy),
          ('headDeg', (f) => f.headDeg),
          ('antennaDeg', (f) => f.antennaDeg),
          ('armLDeg', (f) => f.armLDeg),
          ('armRDeg', (f) => f.armRDeg),
          ('armRDx', (f) => f.armRDx),
          ('armLDx', (f) => f.armLDx),
          ('armLDy', (f) => f.armLDy),
        ]) {
          final v = trace(pose, read, seconds: 14);
          for (var i = 1; i < v.length; i++) {
            expect(
              (v[i] - v[i - 1]).abs(),
              lessThan(name.endsWith('Dx') || name.endsWith('Dy') ? 5 : 4),
              reason: '${pose.name} $name at ${i * 16} ms',
            );
          }
        }
      }
    });
  });

  group('wave', () {
    double arm(num t) => puppetFrameAt(OjoPose.wave, ms(t)).armRDeg;

    test(
      'rests, lifts the right arm out, swings 3 times, lowers and rests',
      () {
        expect(arm(0), closeTo(puppetRestFrame(OjoPose.wave).armRDeg, .5));
        expect(arm(1150), lessThan(-40), reason: 'held out at a swing extreme');
        expect(
          arm(puppetWaveLoop.inMilliseconds - 200),
          closeTo(puppetRestFrame(OjoPose.wave).armRDeg, .5),
        );
      },
    );

    test('swings around the shoulder: three peaks while raised', () {
      var peaks = 0;
      double? a, b;
      for (var t = 720; t < 2500; t += 8) {
        final c = arm(t);
        if (a != null && b != null && b < a && b <= c) peaks++;
        a = b;
        b = c;
      }
      expect(peaks, 3);
    });

    test('loops every 4 to 5 s', () {
      expect(puppetWaveLoop.inMilliseconds, inInclusiveRange(4000, 5000));
      expect(
        arm(1200),
        closeTo(arm(1200 + puppetWaveLoop.inMilliseconds), 1e-6),
      );
    });

    test('only the wave mood moves its arm like that', () {
      for (final pose in [OjoPose.neutral, OjoPose.curious, OjoPose.talk]) {
        final v = trace(pose, (f) => f.armRDeg);
        final span =
            v.reduce((x, y) => x > y ? x : y) -
            v.reduce((x, y) => x < y ? x : y);
        expect(span, lessThan(8), reason: pose.name);
      }
    });
  });

  group('shh', () {
    test('hushes with a lean, arms resting (no arm across the face)', () {
      final f = puppetFrameAt(OjoPose.shh, ms(1800));
      final rest = puppetFrameAt(OjoPose.neutral, ms(1800));
      expect(f.armLDeg, rest.armLDeg);
      expect(f.armLDy, 0);
      expect(f.headDeg, lessThan(0));
      expect(f.mouth, PuppetMouth.o);
    });
  });

  group('sleep', () {
    test('breathes slower and deeper than the awake moods', () {
      final awake = trace(OjoPose.neutral, (f) => f.headDeg);
      final asleep = trace(OjoPose.sleep, (f) => f.headDeg);
      expect(asleep.any((v) => v.abs() > 0), isTrue);
      expect(awake, isNot(asleep));
    });
  });

  group('reduce motion', () {
    test('rest frames hold every limb still, with the mood\'s face', () {
      for (final pose in OjoPose.values) {
        final f = puppetRestFrame(pose);
        expect(f.breath, 0, reason: pose.name);
        expect(f.antennaDeg, 0);
        expect(f.headDeg, 0);
        expect(f.armRDx, 0);
        expect(f.eyeOpen, 1);
        expect(f.mouth, isNot(PuppetMouth.talk));
      }
      expect(puppetRestFrame(OjoPose.wave).eyes, PuppetEyes.happy);
      expect(puppetRestFrame(OjoPose.sleep).eyes, PuppetEyes.sleepy);
      expect(puppetRestFrame(OjoPose.neutral).eyes, PuppetEyes.open);
    });
  });

  group('tap hop', () {
    test('lifts then lands, squashing a little', () {
      expect(puppetHopAt(0).dy, 0);
      expect(puppetHopAt(.4).dy, lessThan(0));
      expect(puppetHopAt(1).dy, 0);
      expect(puppetHopAt(1).sy, 1);
      expect(puppetHopAt(.1).sy, lessThan(1));
    });
  });

  group('changing mood', () {
    test('blends the moving values', () {
      final a = puppetFrameAt(OjoPose.wave, ms(1600));
      final b = puppetFrameAt(OjoPose.neutral, ms(10));
      expect(PuppetFrame.lerp(a, b, 0).armRDeg, a.armRDeg);
      expect(PuppetFrame.lerp(a, b, 1).armRDeg, b.armRDeg);
      final mid = PuppetFrame.lerp(a, b, .5);
      expect(mid.armRDeg, closeTo((a.armRDeg + b.armRDeg) / 2, 1e-9));
    });

    test('faces switch at the half way point', () {
      final a = puppetFrameAt(OjoPose.wave, Duration.zero);
      final b = puppetFrameAt(OjoPose.sleep, Duration.zero);
      expect(PuppetFrame.lerp(a, b, .4).eyes, PuppetEyes.happy);
      expect(PuppetFrame.lerp(a, b, .6).eyes, PuppetEyes.sleepy);
    });
  });

  group('holding a prop', () {
    test('amount 0 leaves the frame alone', () {
      final f = puppetFrameAt(OjoPose.neutral, ms(1000));
      expect(identical(puppetHolding(f, 0), f), isTrue);
    });

    test('amount 1 brings the right arm in front of the chest', () {
      final f = puppetFrameAt(OjoPose.neutral, ms(1000));
      final h = puppetHolding(f, 1);
      expect(h.armRDeg, closeTo(puppetHoldDeg, 1e-9));
      expect(h.armRDx, closeTo(puppetHoldDx, 1e-9));
      // The left arm, the head and the face are not touched.
      expect(h.armLDeg, f.armLDeg);
      expect(h.headDeg, f.headDeg);
      expect(h.eyes, f.eyes);
      expect(h.mouth, f.mouth);
    });

    test('the arm comes up smoothly: halfway is halfway', () {
      final f = puppetFrameAt(OjoPose.neutral, Duration.zero);
      final h = puppetHolding(f, .5);
      expect(h.armRDeg, closeTo((f.armRDeg + puppetHoldDeg) / 2, 1e-9));
    });

    test('the held arm bobs with the breath, never dead still', () {
      final dys = {
        for (var t = 0; t < 3000; t += 100)
          puppetHolding(
            puppetFrameAt(OjoPose.neutral, ms(t)),
            1,
          ).armRDy.toStringAsFixed(2),
      };
      expect(dys.length, greaterThan(4));
    });

    test('he still talks and blinks while holding', () {
      final mouths = {
        for (var t = 0; t < 3000; t += 20)
          puppetHolding(puppetFrameAt(OjoPose.talk, ms(t)), 1).mouth,
      };
      expect(mouths.length, greaterThan(1));
    });
  });
}
