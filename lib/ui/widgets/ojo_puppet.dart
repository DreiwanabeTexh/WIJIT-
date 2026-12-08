import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/wj_theme.dart';
import 'ojo.dart';
import 'ojo_puppet_motion.dart';
import 'ojo_puppet_parts.dart';

/// OJO built from his puppet parts (`assets/ojo/puppet/`), facing the front.
///
/// Instead of swapping whole drawings (which looked like a glitch), the head,
/// body, arms, antenna and face are separate pictures that turn around their
/// own pivots: he breathes, blinks, sways his antenna, tilts his head and waves
/// smoothly, and only the small face pictures ever change. [pose] picks the
/// mood and the gesture (see [puppetFrameAt]); a new [bounceKey] plays one happy
/// hop; [zzz] floats little z's (sleep mood). With the system's "remove
/// animations" setting on, nothing ticks: the mood's face on a body at rest.
/// [frameSeed] fixes the blink timing (tests).
class OjoPuppet extends StatefulWidget {
  const OjoPuppet({
    super.key,
    this.pose = OjoPose.neutral,
    this.size = 150,
    this.bounceKey,
    this.zzz = false,
    this.frameSeed,
  });

  final OjoPose pose;
  final double size;
  final Object? bounceKey;
  final bool zzz;

  /// Seeds the random blink gaps; null picks a random one per OJO.
  final int? frameSeed;

  @override
  State<OjoPuppet> createState() => _OjoPuppetState();
}

/// How long the mood takes to blend into the next one.
const _blend = Duration(milliseconds: 380);

/// The tap reaction lasts this long: the hop is its first half, the happy face
/// stays the whole time.
const _reaction = Duration(milliseconds: 1300);
const _hopShare = .55;

class _OjoPuppetState extends State<OjoPuppet> with TickerProviderStateMixin {
  late final Ticker _clock = createTicker((d) => _elapsed.value = d);
  late final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);
  late final AnimationController _react = AnimationController(
    vsync: this,
    duration: _reaction,
  );
  late final int _seed = widget.frameSeed ?? math.Random().nextInt(1 << 20);

  /// Each mood runs on its own clock, from the moment it starts.
  OjoPose _from = OjoPose.neutral;
  Duration _fromStart = Duration.zero, _poseStart = Duration.zero;
  bool _reduce = false, _ready = false, _started = false;

  @override
  void initState() {
    super.initState();
    _from = widget.pose;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_reduce) {
      _clock.stop();
      _react.stop();
    } else if (!_clock.isActive) {
      _clock.start();
    }
    if (!_started) {
      _started = true;
      _preload();
    }
  }

  /// Decodes every part before OJO shows, so no part pops in a frame after the
  /// others, and a blink or a new mouth never waits for a decode.
  Future<void> _preload() async {
    await Future.wait([
      for (final p in puppetParts)
        precacheImage(AssetImage(p.asset), context, onError: (_, _) {}),
    ]);
    if (mounted) setState(() => _ready = true);
  }

  @override
  void didUpdateWidget(OjoPuppet old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose) {
      final now = _elapsed.value;
      _from = old.pose;
      _fromStart = _poseStart;
      _poseStart = now;
    }
    if (widget.bounceKey != old.bounceKey && widget.bounceKey != null) {
      if (!_reduce) _react.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _react.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  PuppetFrame _frame() {
    if (_reduce) return puppetRestFrame(widget.pose);
    final now = _elapsed.value;
    final into = now - _poseStart;
    final f = puppetFrameAt(widget.pose, into, seed: _seed);
    if (into >= _blend) return f;
    final from = puppetFrameAt(_from, now - _fromStart, seed: _seed);
    return PuppetFrame.lerp(
      from,
      f,
      Curves.easeInOut.transform(into.inMicroseconds / _blend.inMicroseconds),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return Semantics(
      label: 'OJO, ${widget.pose.label.toLowerCase()} pose',
      image: true,
      child: SizedBox(
        width: s,
        height: s,
        child: Opacity(
          opacity: _ready ? 1 : 0,
          child: RepaintBoundary(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_elapsed, _react]),
                    builder: (context, _) {
                      var frame = _frame();
                      final happy = _react.isAnimating;
                      if (happy) {
                        frame = _happy(frame);
                      }
                      final hop = puppetHopAt(
                        (_react.value / _hopShare).clamp(0.0, 1.0),
                      );
                      return Transform(
                        key: const Key('puppet-hop'),
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.translationValues(
                          0,
                          hop.dy * s / 160,
                          0,
                        )..scaleByDouble(hop.sx, hop.sy, 1, 1),
                        child: _Figure(size: s, frame: frame),
                      );
                    },
                  ),
                ),
                if (widget.zzz)
                  Positioned(
                    right: s * .08,
                    top: s * .12,
                    child: ValueListenableBuilder<Duration>(
                      valueListenable: _elapsed,
                      builder: (context, d, _) => _Zzz(
                        size: s,
                        // Reduced motion holds a mid-float frame.
                        t: _reduce ? .35 * 2.6 : d.inMicroseconds / 1e6,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The tap reaction's face: happy eyes and mouth over whatever OJO was doing.
  PuppetFrame _happy(PuppetFrame f) => PuppetFrame(
    eyes: PuppetEyes.happy,
    mouth: PuppetMouth.happy,
    breath: f.breath,
    headDy: f.headDy,
    headDeg: f.headDeg,
    antennaDeg: f.antennaDeg,
    armLDeg: f.armLDeg,
    armLDx: f.armLDx,
    armLDy: f.armLDy,
    armRDeg: f.armRDeg,
    armRDx: f.armRDx,
    armRDy: f.armRDy,
    shhArmFront: f.shhArmFront,
  );
}

/// The parts, in draw order, placed for one [PuppetFrame].
class _Figure extends StatelessWidget {
  const _Figure({required this.size, required this.frame});
  final double size;
  final PuppetFrame frame;

  // The figure fills the same box as OJO's flat pictures: 408 of 512 high, its
  // feet 34 of 512 above the bottom, centred.
  double get _k => size * (408 / 512) / (puppetFigureBottom - puppetFigureTop);
  double _x(double sx) =>
      size / 2 + (sx - (puppetFigureLeft + puppetFigureRight) / 2) * _k;
  double _y(double sy) => size * (478 / 512) - (puppetFigureBottom - sy) * _k;

  /// [p] placed with its pivot on its anchor (+ [dx], [dy] in drawing units),
  /// turned [deg] degrees around that pivot.
  Widget _part(
    PuppetPart p, {
    double dx = 0,
    double dy = 0,
    double deg = 0,
    double scaleX = 1,
    double scaleY = 1,
    Alignment? around,
  }) {
    final ax = (p.anchorX + dx) * puppetScale,
        ay = (p.anchorY + dy) * puppetScale;
    final w = p.width * _k, h = p.height * _k;
    return Positioned(
      left: _x(ax - p.pivotX),
      top: _y(ay - p.pivotY),
      width: w,
      height: h,
      child: Transform(
        alignment:
            around ?? FractionalOffset(p.pivotX / p.width, p.pivotY / p.height),
        transform: Matrix4.rotationZ(deg * math.pi / 180)
          ..scaleByDouble(scaleX, scaleY, 1, 1),
        child: Image.asset(
          p.asset,
          width: w,
          height: h,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => SizedBox(width: w, height: h),
        ),
      ),
    );
  }

  PuppetPart _eye(bool left) => switch (frame.eyes) {
    PuppetEyes.open => left ? puppetEyeOpenL : puppetEyeOpenR,
    PuppetEyes.closed => left ? puppetEyeClosedL : puppetEyeClosedR,
    PuppetEyes.happy => left ? puppetEyeHappyL : puppetEyeHappyR,
    PuppetEyes.sleepy => left ? puppetEyeSleepyL : puppetEyeSleepyR,
  };

  PuppetPart get _mouth => switch (frame.mouth) {
    PuppetMouth.w => puppetMouthW,
    PuppetMouth.happy => puppetMouthHappy,
    PuppetMouth.talk => puppetMouthTalk,
    PuppetMouth.o => puppetMouthO,
  };

  Widget _arm(bool left) {
    final p = left ? puppetArmLeft : puppetArmRight;
    final lift = frame.headDy * .8;
    return _part(
      p,
      dx: left ? frame.armLDx : frame.armRDx,
      dy: (left ? frame.armLDy : frame.armRDy) + lift,
      deg: left ? frame.armLDeg : frame.armRDeg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = frame;
    // The head turns around its neck, where it meets the body.
    final neck = Offset(
      _x(puppetHeadBlank.anchorX * puppetScale),
      _y(puppetHeadBlank.anchorY * puppetScale),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _part(puppetLegLeft),
        _part(puppetLegRight),
        // The chest swells with the breath, its feet planted.
        _part(
          puppetTorso,
          scaleX: 1 + .008 * f.breath,
          scaleY: 1 + .03 * f.breath,
          around: Alignment.bottomCenter,
        ),
        if (!f.shhArmFront) _arm(true),
        _arm(false),
        Positioned.fill(
          child: Transform(
            origin: neck,
            transform: Matrix4.translationValues(
              0,
              f.headDy * puppetScale * _k,
              0,
            )..rotateZ(f.headDeg * math.pi / 180),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _part(puppetAntenna, deg: f.antennaDeg),
                _part(puppetHeadBlank),
                if (f.eyes == PuppetEyes.open) ...[
                  _part(_eye(true), scaleY: f.eyeOpen),
                  _part(_eye(false), scaleY: f.eyeOpen),
                ] else ...[
                  _part(_eye(true)),
                  _part(_eye(false)),
                ],
                _part(_mouth),
              ],
            ),
          ),
        ),
        // The shh arm passes in front of the face.
        if (f.shhArmFront) _arm(true),
      ],
    );
  }
}

/// Little z's rising and fading, one every 0.7 s ([t] in seconds).
class _Zzz extends StatelessWidget {
  const _Zzz({required this.size, required this.t});
  final double size;
  final double t;

  @override
  Widget build(BuildContext context) {
    final s = size;
    return SizedBox(
      width: s * .3,
      height: s * .3,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < 3; i++)
            () {
              final p = ((t - i * .7) % 2.6) / 2.6;
              final opacity = p < .2 ? p / .2 : (1 - p).clamp(0.0, 1.0);
              return Positioned(
                left: i * s * .06 + p * s * .05,
                top: -i * s * .07 - p * s * .12,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Text(
                    'z',
                    style: TextStyle(
                      fontFamily: WjFonts.display,
                      fontSize: s * (.1 + i * .03),
                      color: context.wj.primary,
                    ),
                  ),
                ),
              );
            }(),
        ],
      ),
    );
  }
}
