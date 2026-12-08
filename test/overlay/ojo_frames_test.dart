import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/ojo_frames.dart';
import 'package:wijit/overlay/ojo_poses.dart';

Duration ms(int v) => Duration(milliseconds: v);

/// Every frame the schedule shows for [pose] in its first [seconds] seconds.
Set<String> seen(String pose, {int seconds = 60, int seed = 7}) => {
  for (var t = 0; t < seconds * 1000; t += 20)
    ojoFrameAt(pose, ms(t), seed: seed),
};

void main() {
  group('assets', () {
    test('every frame in the schedule has a file, and no file is unused', () {
      final files = <String>{
        for (final f in Directory('assets/ojo').listSync(recursive: true))
          if (f is File && f.path.endsWith('.png'))
            f.path.replaceAll('\\', '/'),
      };
      expect(files, ojoAllFrames.map(assetForFrame).toSet());
    });

    test('the pubspec bundles the frames folder', () {
      final pubspec = File(
        'pubspec.yaml',
      ).readAsStringSync().replaceAll('\r\n', '\n');
      expect(pubspec, contains('- assets/ojo/\n'));
      expect(pubspec, contains('- assets/ojo/frames/\n'));
    });

    test('key frames keep their old names, extras live in frames/', () {
      for (final pose in ojoPoses) {
        expect(assetForFrame(pose), 'assets/ojo/ojo_$pose.png');
      }
      expect(assetForFrame('blink'), 'assets/ojo/frames/ojo_blink.png');
      expect(assetForFrame('walk_1'), 'assets/ojo/frames/ojo_walk_1.png');
    });
  });

  group('frame schedule per pose', () {
    test('every pose starts on its own key frame', () {
      for (final pose in ojoPoses) {
        // idle breathes on the standing frame; its key frame is for still use.
        expect(
          ojoFrameAt(pose, Duration.zero),
          pose == 'idle' ? 'idle2' : pose,
          reason: pose,
        );
      }
    });

    test('idle: stands on idle2 and blinks for ~120 ms every 2.5 to 5 s', () {
      expect(seen('idle'), {'idle2', 'blink'});
      var blinkStart = <int>[];
      var last = 'idle2';
      for (var t = 0; t < 60000; t++) {
        final f = ojoFrameAt('idle', ms(t), seed: 3);
        if (f == 'blink' && last != 'blink') blinkStart.add(t);
        if (f != 'blink' && last == 'blink') {
          expect(t - blinkStart.last, 120, reason: 'blink length');
        }
        last = f;
      }
      expect(blinkStart.length, greaterThan(8));
      expect(blinkStart.first, inInclusiveRange(2500, 5000));
      for (var i = 1; i < blinkStart.length; i++) {
        final gap = blinkStart[i] - blinkStart[i - 1] - 120;
        expect(gap, inInclusiveRange(2500, 5000), reason: 'gap $i');
      }
    });

    test(
      'the blink schedule is deterministic per seed and differs between',
      () {
        List<String> run(int seed) => [
          for (var t = 0; t < 30000; t += 40)
            ojoFrameAt('idle', ms(t), seed: seed),
        ];
        expect(run(1), run(1));
        expect(run(1), isNot(run(2)));
      },
    );

    test('peek: peek with an occasional peek_blink', () {
      expect(seen('peek'), {'peek', 'peek_blink'});
    });

    test(
      'happy: waves wave_1 / wave_2 a couple of times, then rests on happy',
      () {
        expect(ojoFrameAt('happy', ms(100)), 'happy');
        expect(ojoFrameAt('happy', ms(300)), 'wave_1');
        expect(ojoFrameAt('happy', ms(500)), 'wave_2');
        expect(ojoFrameAt('happy', ms(700)), 'wave_1');
        expect(ojoFrameAt('happy', ms(900)), 'wave_2');
        expect(ojoFrameAt('happy', ms(1200)), 'happy');
        expect(ojoFrameAt('happy', ms(4000)), 'happy');
        expect(ojoFrameAt('happy', ms(4400 + 300)), 'wave_1', reason: 'loops');
      },
    );

    test('sleepy: slow cycle sleepy, sleepy2, sleepy3', () {
      expect(ojoFrameAt('sleepy', ms(0)), 'sleepy');
      expect(ojoFrameAt('sleepy', ms(2900)), 'sleepy');
      expect(ojoFrameAt('sleepy', ms(3100)), 'sleepy2');
      expect(ojoFrameAt('sleepy', ms(6100)), 'sleepy3');
      expect(ojoFrameAt('sleepy', ms(9100)), 'sleepy', reason: 'loops');
    });

    test('talk: talk / idle2 alternate in short bursts, then rest on talk', () {
      final burst = [
        for (var t = 0; t < 1500; t += 10) ojoFrameAt('talk', ms(t)),
      ];
      expect(burst.toSet(), {'talk', 'idle2'});
      final changes = [
        for (var i = 1; i < burst.length; i++)
          if (burst[i] != burst[i - 1]) i,
      ];
      expect(changes.length, greaterThan(5), reason: 'speaks in several beats');
      expect(ojoFrameAt('talk', ms(2500)), 'talk');
      expect(
        ojoFrameAt('talk', ms(3200)),
        'talk',
        reason: 'loops at its start',
      );
    });

    test('shh: holds shh', () {
      expect(seen('shh'), {'shh'});
    });

    test('an unknown pose just holds its own picture', () {
      expect(seen('does_not_exist', seconds: 5), {'does_not_exist'});
    });

    test('every frame a schedule uses is listed for precaching', () {
      for (final pose in ojoPoses) {
        expect(ojoFramesOf(pose), containsAll(seen(pose)), reason: pose);
      }
      expect(ojoFramesOf('nonsense'), ['nonsense']);
    });
  });
}
