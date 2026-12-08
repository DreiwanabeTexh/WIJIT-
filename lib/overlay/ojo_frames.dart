/// OJO's animation frames and which one to show when (pure Dart, no Flutter).
///
/// A *frame* is one picture. The six pose key frames keep their old files
/// (`assets/ojo/ojo_<pose>.png`, see `ojo_poses.dart`); the extra frames used
/// only for animation live in `assets/ojo/frames/`. All are 512 px, aligned on
/// the same baseline so swapping them never makes OJO jump.
library;

import 'ojo_poses.dart';

/// Frames that are not a pose of their own (they only exist for animation).
const ojoExtraFrames = [
  'idle2',
  'blink',
  'peek_blink',
  'sleepy2',
  'sleepy3',
  'walk_1',
  'walk_2',
  'wave_1',
  'wave_2',
];

/// Every picture bundled for OJO: the key frames plus the extras.
const ojoAllFrames = [...ojoPoses, ...ojoExtraFrames];

/// The asset path of a frame (a pose name is also a frame name).
String assetForFrame(String frame) => ojoPoses.contains(frame)
    ? assetForPose(frame)
    : 'assets/ojo/frames/ojo_$frame.png';

/// A blink is the eyes shut for this long.
const ojoBlinkLength = Duration(milliseconds: 120);

/// The frames [ojoFrameAt] can return for [pose]: what to precache so a swap
/// never waits for a decode. An unknown pose has only its own picture.
List<String> ojoFramesOf(String pose) => switch (pose) {
  'idle' => ['idle2', 'blink'],
  'peek' => ['peek', 'peek_blink'],
  'happy' => ['happy', 'wave_1', 'wave_2'],
  'sleepy' => ['sleepy', 'sleepy2', 'sleepy3'],
  'talk' => ['talk', 'idle2'],
  _ => [pose],
};

/// Which frame OJO shows [elapsed] after he starts being on screen in [pose].
/// Pure and deterministic: the same [seed] gives the same blinks.
///
/// - idle: stands on `idle2`, blinks for 120 ms every 2.5 to 5 s.
/// - peek: the same, with `peek` and `peek_blink`.
/// - happy: waves (`wave_1`, `wave_2` twice) over the first second of a 4.4 s
///   loop, then rests on `happy`.
/// - sleepy: `sleepy`, `sleepy2`, `sleepy3`, 3 s each.
/// - talk: a 1.5 s burst alternating `talk` and `idle2`, then rests on `talk`,
///   in a 3.2 s loop.
/// - shh (and any unknown pose): holds its own picture.
String ojoFrameAt(String pose, Duration elapsed, {int seed = 0}) {
  final t = elapsed.inMilliseconds < 0 ? 0 : elapsed.inMilliseconds;
  switch (pose) {
    case 'idle':
      return _blinking(t, seed, 'idle2', 'blink');
    case 'peek':
      return _blinking(t, seed, 'peek', 'peek_blink');
    case 'happy':
      final p = t % 4400;
      if (p < 200 || p >= 1000) return 'happy';
      return (p - 200) ~/ 200 % 2 == 0 ? 'wave_1' : 'wave_2';
    case 'sleepy':
      return const ['sleepy', 'sleepy2', 'sleepy3'][t % 9000 ~/ 3000];
    case 'talk':
      final p = t % 3200;
      if (p >= 1500) return 'talk';
      return p % 300 < 170 ? 'talk' : 'idle2';
    default:
      return pose;
  }
}

/// [base] with a [blink] frame at pseudo-random gaps of 2.5 to 5 s.
String _blinking(int t, int seed, String base, String blink) {
  var cursor = 0;
  for (var i = 0; ; i++) {
    cursor += _gap(seed, i);
    if (t < cursor) return base;
    cursor += ojoBlinkLength.inMilliseconds;
    if (t < cursor) return blink;
  }
}

/// The i-th wait between blinks, 2500 to 5000 ms (an integer hash, so a seed
/// always gives the same sequence).
int _gap(int seed, int i) {
  var h = (seed * 73856093) ^ (i * 19349663) ^ 0x5bd1e995;
  h = (h ^ (h >> 15)) * 0x2c1b3c6d & 0x7fffffff;
  h = (h ^ (h >> 12)) * 0x297a2d39 & 0x7fffffff;
  h ^= h >> 15;
  return 2500 + h % 2501;
}
