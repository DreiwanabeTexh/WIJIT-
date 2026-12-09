/// OJO's animation frames and which one to show when (pure Dart, no Flutter).
///
/// A *frame* is one picture. The six pose key frames keep their old files
/// (`assets/ojo/ojo_<pose>.png`, see `ojo_poses.dart`); the extra frames used
/// only for animation live in `assets/ojo/frames/`. All are 512 px, aligned on
/// the same baseline so swapping them never makes OJO jump.
library;

import 'ojo_poses.dart';

/// Frames that are not a pose of their own (they only exist for animation).
///
/// Only blink frames: they change the eyes alone. Swapping between two
/// different full drawings (waves, talking, dozing) looked like OJO glitching
/// on a real phone, so those poses hold one picture and move smoothly instead.
const ojoExtraFrames = ['idle2', 'blink', 'peek_blink'];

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
  _ => [pose],
};

/// Which frame OJO shows [elapsed] after he starts being on screen in [pose].
/// Pure and deterministic: the same [seed] gives the same blinks.
///
/// - idle: stands on `idle2`, blinks for 120 ms every 2.5 to 5 s.
/// - peek: the same, with `peek` and `peek_blink`.
/// - every other pose (happy, sleepy, talk, shh, unknown) holds its own
///   picture; its motion comes from the widget's smooth transforms.
String ojoFrameAt(String pose, Duration elapsed, {int seed = 0}) {
  final t = elapsed.inMilliseconds < 0 ? 0 : elapsed.inMilliseconds;
  switch (pose) {
    case 'idle':
      return _blinking(t, seed, 'idle2', 'blink');
    case 'peek':
      return _blinking(t, seed, 'peek', 'peek_blink');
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
