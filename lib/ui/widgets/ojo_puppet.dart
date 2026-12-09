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
/// With a [prop] his right arm comes up and holds it in front of his chest (he
/// still blinks and talks); if the prop's picture is not bundled, nothing is
/// held and the arm stays down. Like any ticker he sleeps while his screen is
/// off stage (a covered route, a hidden tab inside a `TickerMode`).
/// A [face] (sad, grumpy) replaces the eyes and mouth, even during a tap hop.
/// [frameSeed] fixes the blink timing (tests).
class OjoPuppet extends StatefulWidget {
  const OjoPuppet({
    super.key,
    this.pose = OjoPose.neutral,
    this.size = 150,
    this.bounceKey,
    this.zzz = false,
    this.prop,
    this.face,
    this.frameSeed,
    this.adjust,
  });

  final OjoPose pose;
  final double size;
  final Object? bounceKey;
  final bool zzz;

  /// What he holds up, or null for nothing.
  final PuppetProp? prop;

  /// A face over the mood's own, or null for the mood's face.
  final PuppetFace? face;

  /// Seeds the random blink gaps; null picks a random one per OJO.
  final int? frameSeed;

  /// Changes every frame last, after the mood, prop and face (spec 015: the
  /// overlay's own clock makes him walk, run or trip, see [puppetWalking] and
  /// [puppetTripAt]). Null: the frame as is.
  final PuppetFrame Function(PuppetFrame frame)? adjust;

  @override
  State<OjoPuppet> createState() => _OjoPuppetState();
}

/// How long the mood takes to blend into the next one.
const _blend = Duration(milliseconds: 380);

/// The tap reaction lasts this long: the hop is its first half, the happy face
/// stays the whole time.
const _reaction = Duration(milliseconds: 1300);
const _hopShare = .55;

/// The right arm takes this long to come up with a prop (and to go down).
const _holdTime = Duration(milliseconds: 360);

class _OjoPuppetState extends State<OjoPuppet> with TickerProviderStateMixin {
  late final Ticker _clock = createTicker((d) => _elapsed.value = d);
  late final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);
  late final AnimationController _react = AnimationController(
    vsync: this,
    duration: _reaction,
  );
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: _holdTime,
  );
  late final int _seed = widget.frameSeed ?? math.Random().nextInt(1 << 20);

  /// The props whose pictures loaded; a prop that failed is never drawn.
  final _propsLoaded = <PuppetProp>{};

  /// Each mood runs on its own clock, from the moment it starts.
  OjoPose _from = OjoPose.neutral;
  Duration _fromStart = Duration.zero, _poseStart = Duration.zero;
  bool _reduce = false, _ready = false, _started = false;

  @override
  void initState() {
    super.initState();
    _from = widget.pose;
  }

  /// OJO has his prop in hand: one is asked for and its picture is there.
  bool get _holding =>
      widget.prop != null && _propsLoaded.contains(widget.prop);

  /// Brings the arm up or down to match [_holding] (at once with "remove
  /// animations").
  void _syncHold() {
    final to = _holding ? 1.0 : 0.0;
    if (_reduce) {
      _hold.value = to;
    } else if (_hold.value != to) {
      _hold.animateTo(to, curve: Curves.easeInOut);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_reduce) {
      _clock.stop();
      _react.stop();
      _syncHold();
    } else if (!_clock.isActive) {
      _clock.start();
    }
    if (!_started) {
      _started = true;
      _preload();
    }
  }

  /// Decodes [prop]'s picture (a no-op when it already is) and learns whether
  /// it exists at all.
  Future<void> _loadProp(PuppetProp? prop) async {
    if (prop == null || _propsLoaded.contains(prop)) return;
    var found = true;
    await precacheImage(
      AssetImage(puppetPropArt[prop]!.asset),
      context,
      onError: (_, _) => found = false,
    );
    if (!mounted || !found) return;
    setState(() => _propsLoaded.add(prop));
    _syncHold();
  }

  /// Decodes every part before OJO shows, so no part pops in a frame after the
  /// others, and a blink or a new mouth never waits for a decode.
  Future<void> _preload() async {
    await Future.wait([
      for (final p in puppetParts)
        precacheImage(AssetImage(p.asset), context, onError: (_, _) {}),
    ]);
    if (mounted) setState(() => _ready = true);
    await _loadProp(widget.prop);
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
    if (widget.prop != old.prop) {
      _syncHold();
      if (_started) _loadProp(widget.prop);
    }
    if (widget.bounceKey != old.bounceKey && widget.bounceKey != null) {
      if (!_reduce) _react.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _react.dispose();
    _hold.dispose();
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
                    animation: Listenable.merge([_elapsed, _react, _hold]),
                    builder: (context, _) {
                      var frame = puppetHolding(_frame(), _hold.value);
                      final happy = _react.isAnimating;
                      if (widget.face != null) {
                        frame = _withFace(frame, widget.face!);
                      } else if (happy) {
                        frame = _withFace(frame, null);
                      }
                      frame = widget.adjust?.call(frame) ?? frame;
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
                        child: _Body(
                          size: s,
                          frame: frame,
                          child: _Figure(
                            size: s,
                            frame: frame,
                            prop: _holding ? widget.prop : null,
                            propShown: _hold.value,
                          ),
                        ),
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

  /// [face] (or the tap's happy face, for null) over whatever OJO was doing.
  PuppetFrame _withFace(PuppetFrame f, PuppetFace? face) => f.copyWith(
    eyes: switch (face) {
      PuppetFace.sad => PuppetEyes.sad,
      PuppetFace.grumpy => PuppetEyes.grumpy,
      null => PuppetEyes.happy,
    },
    eyeOpen: 1,
    mouth: face == null ? PuppetMouth.happy : PuppetMouth.pout,
  );
}

/// The whole figure turned [PuppetFrame.bodyDeg] around the middle of his
/// feet and moved [PuppetFrame.bodyDy] (spec 015's walk, run and trip).
class _Body extends StatelessWidget {
  const _Body({required this.size, required this.frame, required this.child});
  final double size;
  final PuppetFrame frame;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Drawing units to dp, as in [_Figure].
    final k = size * (408 / 512) / (puppetFigureBottom - puppetFigureTop);
    return Transform(
      key: const Key('puppet-body'),
      origin: Offset(size / 2, size * (478 / 512)),
      transform: Matrix4.translationValues(0, frame.bodyDy * puppetScale * k, 0)
        ..rotateZ(frame.bodyDeg * math.pi / 180),
      child: child,
    );
  }
}

/// The parts, in draw order, placed for one [PuppetFrame].
class _Figure extends StatelessWidget {
  const _Figure({
    required this.size,
    required this.frame,
    this.prop,
    this.propShown = 1,
  });
  final double size;
  final PuppetFrame frame;

  /// The prop in his hand, drawn [propShown] (0 to 1) opaque.
  final PuppetProp? prop;
  final double propShown;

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
    PuppetEyes.sad => left ? puppetEyeSadL : puppetEyeSadR,
    PuppetEyes.grumpy => left ? puppetEyeGrumpyL : puppetEyeGrumpyR,
  };

  PuppetPart get _mouth => switch (frame.mouth) {
    PuppetMouth.w => puppetMouthW,
    PuppetMouth.happy => puppetMouthHappy,
    PuppetMouth.talk => puppetMouthTalk,
    PuppetMouth.o => puppetMouthO,
    PuppetMouth.pout => puppetMouthPout,
  };

  // The arms ride up a little with the head as OJO breathes in.
  double get _lift => frame.headDy * .8;

  /// The arms sit this far (drawing units) in from the rig's shoulders, so
  /// they read as attached rather than floating off his sides.
  static const _tuck = 14.0;

  Widget _arm(bool left) {
    final p = left ? puppetArmLeft : puppetArmRight;
    return _part(
      p,
      dx: left ? frame.armLDx + _tuck : frame.armRDx - _tuck,
      dy: (left ? frame.armLDy : frame.armRDy) + _lift,
      deg: left ? frame.armLDeg : frame.armRDeg,
    );
  }

  /// [art] upright in his right paw: its grip point on the paw's middle, wherever
  /// the arm has turned to.
  Widget _prop(PuppetPropArt art) {
    final p = puppetArmRight;
    final pivotX = (p.anchorX + frame.armRDx - _tuck) * puppetScale;
    final pivotY = (p.anchorY + frame.armRDy + _lift) * puppetScale;
    final vx = puppetPawRight.x - p.pivotX, vy = puppetPawRight.y - p.pivotY;
    final rad = frame.armRDeg * math.pi / 180;
    final pawX = pivotX + vx * math.cos(rad) - vy * math.sin(rad);
    final pawY = pivotY + vx * math.sin(rad) + vy * math.cos(rad);
    final w = art.width * _k, h = art.height * _k;
    return Positioned(
      left: _x(pawX - art.gripX),
      top: _y(pawY - art.gripY),
      width: w,
      height: h,
      child: Opacity(
        opacity: propShown.clamp(0.0, 1.0),
        child: Image.asset(
          art.asset,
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
        _part(puppetLegLeft, dy: -f.legLLift, deg: f.legLDeg),
        _part(puppetLegRight, dy: -f.legRLift, deg: f.legRDeg),
        // The arms come out from behind the body, so their cut shoulder edges
        // hide under it. A held prop needs the right arm in front of the chest.
        _arm(true),
        if (prop == null) _arm(false),
        // The chest swells with the breath, its feet planted.
        _part(
          puppetTorso,
          scaleX: 1 + .008 * f.breath,
          scaleY: 1 + .03 * f.breath,
          around: Alignment.bottomCenter,
        ),
        if (prop != null) ...[_arm(false), _prop(puppetPropArt[prop]!)],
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
