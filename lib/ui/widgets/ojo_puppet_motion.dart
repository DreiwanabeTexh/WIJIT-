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
    this.legLDeg = 0,
    this.legLLift = 0,
    this.legRDeg = 0,
    this.legRLift = 0,
    this.bodyDeg = 0,
    this.bodyDy = 0,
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

  /// Each leg's turn around its hip (degrees) and how far its foot is lifted
  /// off the floor (drawing units, up is positive). Spec 015's walk.
  final double legLDeg, legLLift, legRDeg, legRLift;

  /// The whole figure turned around the middle of his feet (degrees, positive
  /// clockwise) and moved up or down (drawing units, negative is up): the
  /// walk's sway and bob, the run's lean, lying on the floor after a trip.
  final double bodyDeg, bodyDy;

  /// This frame with some values changed.
  PuppetFrame copyWith({
    PuppetEyes? eyes,
    double? eyeOpen,
    PuppetMouth? mouth,
    double? breath,
    double? headDy,
    double? headDeg,
    double? antennaDeg,
    double? armLDeg,
    double? armLDx,
    double? armLDy,
    double? armRDeg,
    double? armRDx,
    double? armRDy,
    double? legLDeg,
    double? legLLift,
    double? legRDeg,
    double? legRLift,
    double? bodyDeg,
    double? bodyDy,
  }) => PuppetFrame(
    eyes: eyes ?? this.eyes,
    eyeOpen: eyeOpen ?? this.eyeOpen,
    mouth: mouth ?? this.mouth,
    breath: breath ?? this.breath,
    headDy: headDy ?? this.headDy,
    headDeg: headDeg ?? this.headDeg,
    antennaDeg: antennaDeg ?? this.antennaDeg,
    armLDeg: armLDeg ?? this.armLDeg,
    armLDx: armLDx ?? this.armLDx,
    armLDy: armLDy ?? this.armLDy,
    armRDeg: armRDeg ?? this.armRDeg,
    armRDx: armRDx ?? this.armRDx,
    armRDy: armRDy ?? this.armRDy,
    legLDeg: legLDeg ?? this.legLDeg,
    legLLift: legLLift ?? this.legLLift,
    legRDeg: legRDeg ?? this.legRDeg,
    legRLift: legRLift ?? this.legRLift,
    bodyDeg: bodyDeg ?? this.bodyDeg,
    bodyDy: bodyDy ?? this.bodyDy,
  );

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
      legLDeg: m(a.legLDeg, b.legLDeg),
      legLLift: m(a.legLLift, b.legLLift),
      legRDeg: m(a.legRDeg, b.legRDeg),
      legRLift: m(a.legRLift, b.legRLift),
      bodyDeg: m(a.bodyDeg, b.bodyDeg),
      bodyDy: m(a.bodyDy, b.bodyDy),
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

// About 4 mouth shapes a second, a relaxed speaking pace (faster read as
// chatter on the phone).
const _talkBeats = <(PuppetMouth, int)>[
  (PuppetMouth.talk, 240),
  (PuppetMouth.w, 180),
  (PuppetMouth.o, 220),
  (PuppetMouth.talk, 260),
  (PuppetMouth.w, 200),
  (PuppetMouth.talk, 240),
  (PuppetMouth.o, 200),
  (PuppetMouth.w, 600), // a breath between phrases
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
  return f.copyWith(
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

// --- walking (spec 015) ---------------------------------------------------

/// One step cycle (both feet) of the waddle and of the run.
const puppetWalkPeriod = Duration(milliseconds: 550);
const puppetRunPeriod = Duration(milliseconds: 280);

/// [f] [amount] (0 to 1) of the way into his waddle (or run) [elapsed] into
/// it, heading [dir] (1 to the right, -1 to the left). He faces the camera:
/// the legs swing 8 degrees and lift in turn, the arms swing, and the whole
/// figure sways 4 degrees around his feet and bobs up with each step. Running
/// is twice as fast with bigger moves, a 10 degree lean into the way and a
/// happy face. His face is otherwise [f]'s (blinks, talking).
PuppetFrame puppetWalking(
  PuppetFrame f,
  Duration elapsed, {
  double amount = 1,
  bool run = false,
  int dir = 1,
}) {
  if (amount <= 0) return f;
  final a = amount.clamp(0.0, 1.0);
  final period = (run ? puppetRunPeriod : puppetWalkPeriod).inMicroseconds;
  final s = math.sin(2 * math.pi * elapsed.inMicroseconds / period);
  final amp = run ? 1.6 : 1.0, arms = run ? 38.0 : 14.0;
  final bob = run ? 63.0 : 27.0, lean = run ? 10.0 * dir : 0.0;
  double to(double from, double walking) => _lerp(from, walking, a);
  final happy = run && a >= .5;
  return f.copyWith(
    eyes: happy ? PuppetEyes.happy : null,
    mouth: happy ? PuppetMouth.happy : null,
    legLDeg: to(f.legLDeg, 8 * s * amp),
    legRDeg: to(f.legRDeg, 8 * s * amp),
    legLLift: to(f.legLLift, 14 * math.max(0, s) * amp),
    legRLift: to(f.legRLift, 14 * math.max(0, -s) * amp),
    armLDeg: to(f.armLDeg, _restArmL + arms * s),
    armRDeg: to(f.armRDeg, _restArmR + arms * s),
    bodyDeg: to(f.bodyDeg, 4 * s * amp + lean),
    bodyDy: to(f.bodyDy, -bob * s.abs()),
  );
}

// --- tripping (spec 015) --------------------------------------------------

/// The trip: he stumbles and tips over (0.5 s), lies on the floor seeing stars
/// (1.4 s), and gets back up (0.6 s).
const puppetTripLength = Duration(milliseconds: 2500);
const _stumbleEnd = .5, _floorEnd = 1.9, _tripEnd = 2.5;

/// How far (drawing units) the figure turned [deg] around his feet must be
/// raised to rest ON the floor: by the outer foot's toe while he tips, by his
/// round head (wider than tall, with the headphones) once he lies down.
double puppetFloorRise(double deg) {
  final r = deg.abs() * math.pi / 180;
  final sin = math.sin(r), cos = math.cos(r);
  // The head: an ellipse 811 wide and 608 tall, its centre 617 above his
  // soles; the outer foot ends 187 from the middle of his feet.
  final head =
      -617 * cos + math.sqrt(math.pow(405.6 * sin, 2) + math.pow(304 * cos, 2));
  return math.max(0, math.max(187 * sin, head));
}

/// True while he lies on the floor after the trip (dizzy stars circle him).
bool puppetTripDizzy(Duration elapsed) {
  final t = elapsed.inMicroseconds / 1e6;
  return t >= _stumbleEnd && t < _floorEnd;
}

/// [f] during the trip, [elapsed] after his foot catches, heading [dir]: he
/// tips 85 degrees toward the way he walks with arms flung out and an "o",
/// lies there eyes shut, then gets back up sad, with a pout. Always resting
/// on the floor (see [puppetFloorRise]). After [puppetTripLength], [f].
PuppetFrame puppetTripAt(PuppetFrame f, Duration elapsed, {int dir = 1}) {
  final t = elapsed.inMicroseconds / 1e6;
  if (t < 0 || t >= _tripEnd) return f;
  final double tilt, fling, legs;
  final PuppetEyes eyes;
  final PuppetMouth mouth;
  if (t < _stumbleEnd) {
    final u = _ease(t / _stumbleEnd);
    tilt = 85 * u;
    fling = u;
    legs = u;
    eyes = PuppetEyes.open;
    mouth = PuppetMouth.o;
  } else if (t < _floorEnd) {
    // He lands with a little bounce, then lies still.
    final u = (t - _stumbleEnd) / .3;
    tilt = 85 - (u < 1 ? 5 * math.sin(u * math.pi) : 0);
    fling = 1;
    legs = 1 - _ease((t - _stumbleEnd) / .4);
    eyes = PuppetEyes.closed;
    mouth = PuppetMouth.o;
  } else {
    final u = _ease((t - _floorEnd) / (_tripEnd - _floorEnd));
    tilt = 85 * (1 - u);
    fling = 1 - u;
    legs = 0;
    eyes = PuppetEyes.sad;
    mouth = PuppetMouth.pout;
  }
  return f.copyWith(
    eyes: eyes,
    eyeOpen: 1,
    mouth: mouth,
    legLDeg: -20 * legs * dir,
    legRDeg: 25 * legs * dir,
    legLLift: 0,
    legRLift: 14 * legs,
    armLDeg: _lerp(f.armLDeg, _restArmL - 60, fling),
    armRDeg: _lerp(f.armRDeg, _restArmR + 60, fling),
    bodyDeg: tilt * dir,
    bodyDy: -puppetFloorRise(tilt),
  );
}
