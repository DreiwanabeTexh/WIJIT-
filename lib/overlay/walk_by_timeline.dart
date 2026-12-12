/// The clock of one walk-by (spec 015, pure maths, no widgets): OJO waddles,
/// runs or trips across the bottom of the screen. Everything is a function of
/// the time since the overlay started, like [PeekTimeline].
///
/// * walk: in 2.0 s (to the middle), stops, waves and talks, out 2.0 s.
/// * run: dashes across in 2.6 s, his bubble riding along from 0.8 s; then the
///   window sits empty until native removes it.
/// * trip: walks in 1.4 s, trips (2.5 s: stumble, on the floor seeing stars,
///   back up), says [oops], then his own line, walks out 1.8 s.
///
/// A walk-by window takes no taps, so it ends at the retract time the request
/// carries (8-12 s): fixed enter and exit parts, the talking part gets the
/// rest, and he is gone [PeekTimeline.exitMargin] before native removes the
/// window. A joke's punchline shows by itself halfway through his line.
/// With reduce motion he just fades in and out in the middle, saying his line.
library;

import 'package:flutter/animation.dart';

import '../ui/theme/wj_theme.dart';
import '../ui/widgets/ojo.dart';
import '../ui/widgets/ojo_puppet_motion.dart';
import 'peek_timeline.dart';
import 'stage_geometry.dart';

/// What the bubble says.
enum WalkByLine { oops, line, reveal }

class WalkByTimeline {
  WalkByTimeline({
    required this.stage,
    required this.left,
    Duration retract = PeekTimeline.defaultRetract,
    this.reduce = false,
  }) : assert(stage.walkBy),
       retract = PeekTimeline(retract: retract).retract;

  final OjoStage stage;

  /// He comes from the user's side: left walks to the right.
  final bool left;

  /// When native removes the window (clamped to 8-12 s).
  final Duration retract;
  final bool reduce;

  /// The trip's line before his own.
  static const oops = "Oops! I'm okay! 😅";

  /// How far past the screen's sides he starts and ends (dp, at his feet).
  static const off = 80.0;

  static const _walkIn = 2.0, _walkOut = 2.0;
  static const _runCross = 2.6, _runTalk = .8, _dustLife = .35;
  static const _tripIn = 1.4, _tripOut = 1.8;
  static const _tripUp = _tripIn + 2.5;

  /// The trip's sad pout right after he is up, before he cheers up.
  static const _sadFor = .6;

  int get dir => left ? 1 : -1;

  double get _retract => retract.inMicroseconds / 1e6;
  double get _end => reduce || stage != OjoStage.run
      ? _retract - PeekTimeline.exitMargin.inMicroseconds / 1e6
      : _runCross + _dustLife;

  static Duration _d(double s) => Duration(microseconds: (s * 1e6).round());
  static double _s(Duration d) => d.inMicroseconds / 1e6;

  /// When everything is over (he is gone).
  Duration get end => _d(_end);

  double get _talkStart => reduce
      ? 0
      : switch (stage) {
          OjoStage.walk => _walkIn,
          OjoStage.run => _runTalk,
          _ => _tripUp,
        };

  double get _talkEnd => reduce
      ? _end
      : switch (stage) {
          OjoStage.walk => _end - _walkOut,
          OjoStage.run => _runCross,
          _ => _end - _tripOut,
        };

  /// The trip's [oops] gets up to 1.4 s, at most half of the talking part.
  double get _lineStart {
    if (reduce || stage != OjoStage.trip) return _talkStart;
    final talk = _talkEnd - _talkStart;
    return _talkStart + (talk / 2 < 1.4 ? talk / 2 : 1.4);
  }

  /// The talking part: the bubble is up (with [oops] first on a trip).
  Duration get talkStart => _d(_talkStart);
  Duration get talkEnd => _d(_talkEnd);

  /// When his own line shows.
  Duration get lineStart => _d(_lineStart);

  /// A joke's punchline shows halfway through his line.
  Duration get revealAt => _d((_lineStart + _talkEnd) / 2);

  /// When his line's emote pops (he has stopped, or his line just showed).
  Duration get emoteStart =>
      reduce ? const Duration(milliseconds: 750) : _d(_lineStart + .3);

  bool isOver(Duration t) => t >= end;

  /// 0 to 1 through [length] s from [from] (times are whole microseconds, so
  /// the ends snap to 0 and 1 despite rounding).
  static double _span(double t, double from, double length) {
    final f = (t - from) / length;
    if (f <= 1e-6) return 0;
    return f >= 1 - 1e-6 ? 1 : f;
  }

  static double _lerp(double a, double b, double f) => a + (b - a) * f;
  static double _ease(double x) => x * x * (3 - 2 * x);

  /// Where the middle of his feet is, in dp across a window [width] wide.
  double feetX(Duration time, double width) {
    final mid = width / 2;
    if (reduce) return mid;
    final t = _s(time);
    final start = mid - dir * (mid + off), far = mid + dir * (mid + off);
    switch (stage) {
      case OjoStage.run:
        return _lerp(start, far, _span(t, 0, _runCross));
      case OjoStage.walk:
        if (t < _talkEnd) return _lerp(start, mid, _ease(_span(t, 0, _walkIn)));
        return _lerp(mid, far, _ease(_span(t, _talkEnd, _walkOut)));
      default:
        final stop = mid - 20 * dir, from = mid - 50 * dir;
        if (t < _tripIn) return _lerp(start, from, t / _tripIn);
        if (t < _talkEnd) {
          final u = _span(t, _tripIn, .5);
          return _lerp(from, stop, 1 - (1 - u) * (1 - u));
        }
        return _lerp(stop, far, _ease(_span(t, _talkEnd, _tripOut)));
    }
  }

  /// His body at [time]: [f] (his mood's own frame) walking, running or
  /// tripping.
  PuppetFrame gait(PuppetFrame f, Duration time) {
    if (reduce) return f;
    final t = _s(time);
    PuppetFrame walking(double from, double amount) =>
        puppetWalking(f, _d(t - from), amount: amount, dir: dir);
    switch (stage) {
      case OjoStage.run:
        return t < _runCross ? puppetWalking(f, time, run: true, dir: dir) : f;
      case OjoStage.walk:
        if (t < _walkIn) return walking(0, (_walkIn - t) / .4);
        if (t < _talkEnd) return f;
        return walking(_talkEnd, (t - _talkEnd) / .3);
      default:
        if (t < _tripIn) return walking(0, 1);
        if (t < _tripUp) {
          final tripping = puppetTripAt(f, _d(t - _tripIn), dir: dir);
          final blend = _span(t, _tripIn, .15);
          return blend >= 1
              ? tripping
              : PuppetFrame.lerp(walking(0, 1), tripping, blend);
        }
        if (t < _tripUp + _sadFor) {
          return f.copyWith(eyes: PuppetEyes.sad, mouth: PuppetMouth.pout);
        }
        if (t < _talkEnd) return f;
        return walking(_talkEnd, (t - _talkEnd) / .3);
    }
  }

  /// His mood at [time]; [talking] is the request's own (while he says his
  /// line).
  OjoPose poseAt(Duration time, OjoPose talking) {
    if (reduce) return talking;
    final t = _s(time);
    switch (stage) {
      case OjoStage.run:
        return OjoPose.neutral;
      case OjoStage.walk:
        if (t < _talkStart || t >= _talkEnd) return OjoPose.neutral;
        return t < _talkStart + 2.4 ? OjoPose.wave : talking;
      default:
        if (t < _tripUp + _sadFor || t >= _talkEnd) return OjoPose.neutral;
        return t < _lineStart ? OjoPose.wave : talking;
    }
  }

  /// How open the bubble is, 0 to 1.
  double bubbleOpen(Duration time) {
    if (reduce) return isOver(time) ? 0 : 1;
    final t = _s(time);
    final from = stage == OjoStage.walk ? _talkStart + .15 : _talkStart;
    final opening = WjCurves.pop.transform(_span(t, from, .25));
    final closing = Curves.easeIn.transform(_span(t, _talkEnd - .22, .22));
    return opening * (1 - closing);
  }

  /// What the bubble says at [time] (a punchline only if the chat has one).
  WalkByLine lineAt(Duration time) {
    if (time < lineStart) return WalkByLine.oops;
    return time >= revealAt ? WalkByLine.reveal : WalkByLine.line;
  }

  /// He lies on the floor seeing stars.
  bool dizzy(Duration time) =>
      !reduce && stage == OjoStage.trip && puppetTripDizzy(time - _d(_tripIn));

  /// The run's dust puffs at [time]: where each one rose (dp, behind his
  /// feet) and how old it is (s, they last 0.35 s).
  List<({double x, double age})> dust(Duration time, double width) {
    if (reduce || stage != OjoStage.run) return const [];
    final t = _s(time);
    final step = puppetRunPeriod.inMicroseconds / 2e6;
    return [
      for (var k = 1; k * step <= _runCross; k++)
        if (t - k * step >= 0 && t - k * step < _dustLife)
          (x: feetX(_d(k * step), width) - dir * 14, age: t - k * step),
    ];
  }

  /// Reduce motion: the whole walk-by fades in and out in place.
  double fade(Duration time) {
    if (!reduce) return 1;
    final t = _s(time);
    return _span(t, 0, .2) * (1 - _span(t, _end - .2, .2));
  }
}
