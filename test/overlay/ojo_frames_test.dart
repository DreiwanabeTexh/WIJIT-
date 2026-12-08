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

    // Swapping between two different full drawings (wave_1/wave_2, talk/idle2,
    // sleepy/sleepy2) looked like OJO glitching on a real phone. Only blinks,
    // which change the eyes alone, swap pictures; the rest is smooth motion.
    test('happy, sleepy and talk hold their own picture (no body swaps)', () {
      for (final pose in ['happy', 'sleepy', 'talk']) {
        expect(seen(pose), {pose}, reason: pose);
      }
    });

    test('the only swaps are blinks', () {
      expect(ojoExtraFrames, ['idle2', 'blink', 'peek_blink']);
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
