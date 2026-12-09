/// What OJO's puppet does at any moment (pure Dart, no drawing).
///
/// [puppetFrameAt] answers "at time T in this mood, where is every part?". The
/// widget only draws the answer, so every motion here is testable on its own.
/// Angles are in degrees (positive turns clockwise), offsets in the 1254 px
/// drawing's units, see `ojo_puppet_parts.dart`. Everything eases: no value ever
/// jumps between two frames except which face picture is shown.
library;

import 'dart:math' as math;

import 'ojo.dart';

enum PuppetEyes { open, closed, happy, sleepy, sad, grumpy }

enum PuppetMouth { w, happy, talk, o, pout }

/// A face that overrides the mood's (and the tap's happy) face for a moment,
/// such as grumpy after being poked too much. The body keeps moving.
enum PuppetFace { sad, grumpy }

/// One instant of the puppet.
class PuppetFrame {
  const PuppetFrame({
    this.eyes = PuppetEyes.open,
    this.eyeOpen = 1,
    this.mouth = PuppetMouth.w,
    this.breath = 0,
    this.headDy = 0,
    this.headDeg = 0,
    this.antennaDeg = 0,
    this.armLDeg = _restArmL,
    this.armLDx = 0,
    this.armLDy = 0,
    this.armRDeg = _restArmR,
    this.armRDx = 0,
    this.armRDy = 0,
  });

  final PuppetEyes eyes;

  /// How open the (open) eyes are, 0 to 1. Below about .35 the closed-eye
  /// picture takes over, see [puppetEyeOpenness].
  final double eyeOpen;
  final PuppetMouth mouth;

  /// The breath, 0 (out) to 1 (in): the chest swells and the head rises with it.
  final double breath;
  final double headDy, headDeg, antennaDeg;
  final double armLDeg, armLDx, armLDy, armRDeg, armRDx, armRDy;

  /// [a] turning into [b] ([f] 0 to 1): every moving value blends; the face
  /// pictures switch halfway.
  factory PuppetFrame.lerp(PuppetFrame a, PuppetFrame b, double f) {
    if (f <= 0) return a;
    if (f >= 1) return b;
    final face = f < .5 ? a : b;
    double m(double x, double y) => x + (y - x) * f;
    return PuppetFrame(
      eyes: face.eyes,
      eyeOpen: face.eyeOpen,
      mouth: face.mouth,
      breath: m(a.breath, b.breath),
      headDy: m(a.headDy, b.headDy),
      headDeg: m(a.headDeg, b.headDeg),
      antennaDeg: m(a.antennaDeg, b.antennaDeg),
      armLDeg: m(a.armLDeg, b.armLDeg),
      armLDx: m(a.armLDx, b.armLDx),
      armLDy: m(a.armLDy, b.armLDy),
      armRDeg: m(a.armRDeg, b.armRDeg),
      armRDx: m(a.armRDx, b.armRDx),
      armRDy: m(a.armRDy, b.armRDy),
    );
  }
}

const _restArmL = 3.0, _restArmR = -3.0;

// --- blinks ---------------------------------------------------------------

/// A blink is the eyes shut and open again in this long.
const puppetBlinkLength = Duration(milliseconds: 120);

/// The i-th wait between blinks, 2500 to 5000 ms (an integer hash, so a seed
/// always gives the same sequence).
int _gap(int seed, int i) {
  var h = (seed * 73856093) ^ (i * 19349663) ^ 0x5bd1e995;
  h = (h ^ (h >> 15)) * 0x2c1b3c6d & 0x7fffffff;
  h = (h ^ (h >> 12)) * 0x297a2d39 & 0x7fffffff;
  h ^= h >> 15;
  return 2500 + h % 2501;
}

/// How open the eyes are [elapsed] after OJO appears: 1, dipping smoothly to 0
/// for [puppetBlinkLength] every 2.5 to 5 s. Deterministic for a [seed].
double puppetEyeOpenness(Duration elapsed, {int seed = 0}) {
  final t = elapsed.inMicroseconds / 1000;
  if (t < 0) return 1;
  final len = puppetBlinkLength.inMilliseconds;
  var cursor = 0;
  for (var i = 0; ; i++) {
    cursor += _gap(seed, i);
    if (t < cursor) return 1;
    if (t < cursor + len) return 1 - math.sin((t - cursor) / len * math.pi);
    cursor += len;
  }
}

// --- talking --------------------------------------------------------------

const _talkBeats = <(PuppetMouth, int)>[
  (PuppetMouth.talk, 140),
  (PuppetMouth.w, 90),
  (PuppetMouth.o, 110),
  (PuppetMouth.talk, 150),
  (PuppetMouth.w, 80),
  (PuppetMouth.talk, 120),
  (PuppetMouth.o, 100),
  (PuppetMouth.w, 160),
  (PuppetMouth.talk, 140),
  (PuppetMouth.w, 90),
  (PuppetMouth.talk, 130),
  (PuppetMouth.o, 90),
  (PuppetMouth.w, 420), // a breath between phrases
];

/// One phrase of speech; the mouth repeats it while OJO talks.
final puppetTalkLoop = Duration(
  milliseconds: _talkBeats.fold(0, (sum, b) => sum + b.$2),
);

PuppetMouth _talkMouthAt(double ms) {
  var t = ms % puppetTalkLoop.inMilliseconds;
  for (final (mouth, len) in _talkBeats) {
    if (t < len) return mouth;
    t -= len;
  }
  return PuppetMouth.w;
}

// --- helpers --------------------------------------------------------------

double _s(double t, double period, [double phase = 0]) =>
    math.sin(2 * math.pi * t / period + phase);

/// 0 to 1 and back, smoothly, once per [period].
double _breath(double t, double period) =>
    .5 - .5 * math.cos(2 * math.pi * t / period);

double _ease(double x) {
  final c = x.clamp(0.0, 1.0);
  return c * c * (3 - 2 * c);
}

double _lerp(double a, double b, double f) => a + (b - a) * f;

// --- the wave -------------------------------------------------------------

/// The right arm waves out, then rests, once per loop.
const puppetWaveLoop = Duration(milliseconds: 4600);

/// 0 (arm at rest) to 1 (arm held out), over one wave loop: a short pause, the
/// lift, three swings, the lowering, a long rest.
double _waveLift(double ms) {
  final t = (ms % puppetWaveLoop.inMilliseconds) / 1000;
  return _ease((t - .2) / .5) - _ease((t - 2.6) / .55);
}

/// The swing that rides on the lift: three round trips in 1.8 s.
double _waveSwing(double ms) {
  final t = (ms % puppetWaveLoop.inMilliseconds) / 1000 - .7;
  return t < 0 || t > 1.8 ? 0 : math.sin(t / .6 * 2 * math.pi);
}

// --- one frame ------------------------------------------------------------

double _headDeg(OjoPose pose, double t) => switch (pose) {
  OjoPose.neutral => 1.8 * _s(t, 5.3),
  OjoPose.curious => -4.5 + 2.5 * _s(t, 4.1),
  OjoPose.wave => 2.4 * _s(t, 4.6, 1.2),
  OjoPose.talk => 1.6 * _s(t, 1.82, 0.4),
  OjoPose.sleep => -3.5 + 2.5 * _s(t, 5.6),
  OjoPose.shh => -3 + 1.6 * _s(t, 3.4),
};

PuppetEyes _eyesOf(OjoPose pose) => switch (pose) {
  OjoPose.wave => PuppetEyes.happy,
  OjoPose.sleep => PuppetEyes.sleepy,
  _ => PuppetEyes.open,
};

PuppetMouth _staticMouth(OjoPose pose) => switch (pose) {
  OjoPose.wave => PuppetMouth.happy,
  OjoPose.shh => PuppetMouth.o,
  _ => PuppetMouth.w,
};

/// The puppet [elapsed] after it appears in [pose]. Pure: the same [seed] gives
/// the same blinks. All eight values loop on their own periods (breath 3 s,
/// head 4 to 6 s, antenna 2.7 s), so the figure never visibly repeats as one.
PuppetFrame puppetFrameAt(OjoPose pose, Duration elapsed, {int seed = 0}) {
  final ms = elapsed.inMicroseconds / 1000;
  final t = ms / 1000;
  final asleep = pose == OjoPose.sleep;
  final breath = _breath(t, asleep ? 4.2 : 3.0);
  final headDeg = _headDeg(pose, t);
  // The antenna sways on its own beat and trails the head a moment behind.
  final antenna = 4.5 * _s(t, 2.7, -.9) - .7 * _headDeg(pose, t - .18);

  var eyes = _eyesOf(pose);
  var eyeOpen = 1.0;
  if (eyes == PuppetEyes.open) {
    final o = puppetEyeOpenness(elapsed, seed: seed);
    if (o < .35) {
      eyes = PuppetEyes.closed;
    } else {
      eyeOpen = o;
    }
  }

  var headDy = -(asleep ? 6.0 : 9.0) * breath;
  var mouth = _staticMouth(pose);
  var armLDeg = _restArmL, armLDx = 0.0, armLDy = 0.0;
  var armRDeg = _restArmR, armRDx = 0.0, armRDy = 0.0;

  switch (pose) {
    case OjoPose.wave:
      final lift = _waveLift(ms);
      armRDeg = _lerp(_restArmR, -46, lift) + 16 * lift * _waveSwing(ms);
      armRDx = 46 * lift;
      armRDy = 6 * lift;
    case OjoPose.talk:
      mouth = _talkMouthAt(ms);
      // A small nod on the rhythm of the phrase.
      headDy -= 5 * _breath(t, puppetTalkLoop.inMilliseconds / 2000);
    // shh is a hush, not a gesture: the rig's arm can't reach the mouth
    // without crossing the face, so OJO just leans in with a small round mouth.
    case OjoPose.neutral || OjoPose.curious || OjoPose.sleep || OjoPose.shh:
      break;
  }

  return PuppetFrame(
    eyes: eyes,
    eyeOpen: eyeOpen,
    mouth: mouth,
    breath: breath,
    headDy: headDy,
    headDeg: headDeg,
    antennaDeg: antenna,
    armLDeg: armLDeg,
    armLDx: armLDx,
    armLDy: armLDy,
    armRDeg: armRDeg,
    armRDx: armRDx,
    armRDy: armRDy,
  );
}

/// The still picture for "remove animations": the mood's face on a body at
/// rest, nothing swaying, no gesture.
PuppetFrame puppetRestFrame(OjoPose pose) =>
    PuppetFrame(eyes: _eyesOf(pose), mouth: _staticMouth(pose));

// --- holding a prop --------------------------------------------------------

/// The right arm of [f] [amount] (0 to 1) of the way up in front of the chest,
/// holding something. The arm turns in around the shoulder and slides in; the
/// held thing bobs a little with the breath, so it never sits dead still.
/// Everything else (face, head, left arm) is [f] untouched.
PuppetFrame puppetHolding(PuppetFrame f, double amount) {
  if (amount <= 0) return f;
  final a = amount.clamp(0.0, 1.0);
  return PuppetFrame(
    eyes: f.eyes,
    eyeOpen: f.eyeOpen,
    mouth: f.mouth,
    breath: f.breath,
    headDy: f.headDy,
    headDeg: f.headDeg,
    antennaDeg: f.antennaDeg,
    armLDeg: f.armLDeg,
    armLDx: f.armLDx,
    armLDy: f.armLDy,
    armRDeg: _lerp(f.armRDeg, puppetHoldDeg, a),
    armRDx: _lerp(f.armRDx, puppetHoldDx, a),
    armRDy: _lerp(f.armRDy, puppetHoldDy - 7 * f.breath, a),
  );
}

/// Where the right arm rests while holding: turned in 88 degrees and slid in
/// towards the chest (drawing units).
const puppetHoldDeg = 85.0, puppetHoldDx = -45.0, puppetHoldDy = 0.0;

// --- the tap hop ----------------------------------------------------------

/// The little hop when OJO is tapped: squash, jump, land (`dy` in dp at a 160
/// dp OJO, `sx`/`sy` the squash and stretch), over `t` 0 to 1.
({double dy, double sx, double sy}) puppetHopAt(double t) {
  if (t >= 1 || t <= 0) return (dy: 0.0, sx: 1.0, sy: 1.0);
  if (t < .22) {
    final f = t / .22;
    return (dy: 0.0, sx: _lerp(1, 1.05, f), sy: _lerp(1, .95, f));
  }
  if (t < .5) {
    final f = (t - .22) / .28;
    return (
      dy: _lerp(0, -14, f),
      sx: _lerp(1.05, .98, f),
      sy: _lerp(.95, 1.03, f),
    );
  }
  if (t < .76) {
    final f = (t - .5) / .26;
    return (
      dy: _lerp(-14, 0, f),
      sx: _lerp(.98, 1.02, f),
      sy: _lerp(1.03, .98, f),
    );
  }
  final f = (t - .76) / .24;
  return (dy: 0.0, sx: _lerp(1.02, 1, f), sy: _lerp(.98, 1, f));
}
