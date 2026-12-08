import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../overlay/ojo_frames.dart';
import '../../overlay/ojo_poses.dart';
import '../theme/wj_theme.dart';

/// The poses the design uses. Each maps onto one of the shared pose pictures
/// in `assets/ojo/` (Assets 2 replaces those files under the same names).
/// Stored by [name]: add new poses at the end and never rename old ones.
enum OjoPose {
  neutral('idle', 'Neutral'),
  wave('happy', 'Waving'),
  curious('peek', 'Curious'),
  sleep('sleepy', 'Sleeping'),
  talk('talk', 'Talking'),
  shh('shh', 'Shushing');

  const OjoPose(this.assetPose, this.label);

  /// The name in [ojoPoses] (and so the overlay request's `pose`).
  final String assetPose;
  final String label;

  String get asset => assetForPose(assetPose);

  /// The pose a request's `pose` (an [ojoPoses] name) stands for; anything
  /// unknown is the curious peek.
  static OjoPose fromAssetPose(String? pose) => OjoPose.values.firstWhere(
    (p) => p.assetPose == pose,
    orElse: () => OjoPose.curious,
  );

  static OjoPose fromName(String? name) => OjoPose.values.firstWhere(
    (p) => p.name == name,
    orElse: () => OjoPose.curious,
  );
}

/// OJO in a square box, bottom aligned. [float] plays a small motion that
/// matches the pose (see [_PoseMotion]) and swaps his picture through the
/// pose's animation frames (blinks, waves, ... see `ojoFrameAt`), a new
/// [bounceKey] plays one squash-and-stretch hop, [zzz] floats little z's (sleep
/// pose). With the system's "remove animations" setting on, all of it holds
/// still on the pose's key frame. [frameSeed] fixes the blink timing (tests).
class Ojo extends StatefulWidget {
  const Ojo({
    super.key,
    this.pose = OjoPose.neutral,
    this.size = 120,
    this.float = false,
    this.bounceKey,
    this.zzz = false,
    this.shadow = true,
    this.frameSeed,
  });

  final OjoPose pose;
  final double size;
  final bool float, zzz, shadow;
  final Object? bounceKey;

  /// Seeds the random blink gaps; null picks a random one per OJO.
  final int? frameSeed;

  @override
  State<Ojo> createState() => _OjoState();
}

class _OjoState extends State<Ojo> with TickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: _PoseMotion.of(widget.pose).period,
  );
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final AnimationController _zzz = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  /// The frame being shown. It only changes when the schedule moves on, so
  /// only the picture rebuilds, not the whole widget.
  late final ValueNotifier<String> _frame = ValueNotifier(
    widget.pose.assetPose,
  );
  late final Ticker _frameClock = createTicker(_onFrameTick);
  late int _seed = widget.frameSeed ?? math.Random().nextInt(1 << 20);

  /// Frames with the z's already drawn in, so the code-drawn z's step aside.
  static const _bakedZ = {'sleepy2', 'sleepy3'};

  bool _reduce = false, _started = false;

  void _onFrameTick(Duration elapsed) {
    final f = ojoFrameAt(widget.pose.assetPose, elapsed, seed: _seed);
    if (f != _frame.value) _frame.value = f;
  }

  /// Starts the frame schedule from its first frame (or holds the key frame).
  void _restartFrames({bool precache = true}) {
    _frameClock.stop();
    final animate = widget.float && !_reduce;
    if (!animate) {
      _frame.value = widget.pose.assetPose;
      return;
    }
    _frame.value = ojoFrameAt(
      widget.pose.assetPose,
      Duration.zero,
      seed: _seed,
    );
    if (precache) {
      for (final f in ojoFramesOf(widget.pose.assetPose)) {
        precacheImage(
          AssetImage(assetForFrame(f)),
          context,
          onError: (_, _) {},
        );
      }
    }
    _frameClock.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final changed = reduce != _reduce || !_started;
    _reduce = reduce;
    _sync();
    if (changed) _restartFrames();
    if (!_started) {
      _started = true;
      if (widget.bounceKey != null && !_reduce) _bounce.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(Ojo old) {
    super.didUpdateWidget(old);
    _sync();
    if (old.pose != widget.pose ||
        old.float != widget.float ||
        old.frameSeed != widget.frameSeed) {
      if (widget.frameSeed != null) _seed = widget.frameSeed!;
      _restartFrames();
    }
    if (widget.bounceKey != null &&
        widget.bounceKey != old.bounceKey &&
        !_reduce) {
      _bounce.forward(from: 0);
    }
  }

  void _sync() {
    if (_reduce) {
      // Reduce motion: nothing ticks. The z's hold a mid-float frame.
      _loop.stop();
      _bounce.stop();
      _zzz.stop();
      _zzz.value = .35;
      return;
    }
    // Tests pump frames with a fake clock; repeating animations are fine there.
    _loop.duration = _PoseMotion.of(widget.pose).period;
    widget.float ? _loop.repeat() : _loop.stop();
    widget.zzz ? _zzz.repeat() : _zzz.stop();
  }

  @override
  void dispose() {
    _loop.dispose();
    _bounce.dispose();
    _zzz.dispose();
    _frameClock.dispose();
    _frame.dispose();
    super.dispose();
  }

  /// `wj-bounce` keyframes: squash, hop, land.
  Matrix4 _bounceTransform(double t) {
    double ty = 0, sx = 1, sy = 1;
    double lerp(double a, double b, double f) => a + (b - a) * f;
    if (t < .22) {
      final f = t / .22;
      sx = lerp(1, 1.06, f);
      sy = lerp(1, .94, f);
    } else if (t < .5) {
      final f = (t - .22) / .28;
      ty = lerp(0, -16, f);
      sx = lerp(1.06, .97, f);
      sy = lerp(.94, 1.04, f);
    } else if (t < .76) {
      final f = (t - .5) / .26;
      ty = lerp(-16, 0, f);
      sx = lerp(.97, 1.03, f);
      sy = lerp(1.04, .97, f);
    } else if (t < 1) {
      final f = (t - .76) / .24;
      sx = lerp(1.03, 1, f);
      sy = lerp(.97, 1, f);
    }
    return Matrix4.translationValues(0, ty * widget.size / 160, 0)
      ..scaleByDouble(sx, sy, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    // gaplessPlayback keeps the old frame on screen until the new one is
    // decoded, so a swap never flashes empty.
    Widget image(String frame) => Image.asset(
      assetForFrame(frame),
      width: s,
      height: s,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => SizedBox(width: s, height: s),
    );
    return Semantics(
      label: 'OJO, ${widget.pose.label.toLowerCase()} pose',
      image: true,
      child: SizedBox(
        width: s,
        height: s,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([_loop, _bounce]),
                builder: (context, child) {
                  final moving = widget.float && !_reduce;
                  return Transform(
                    alignment: Alignment.bottomCenter,
                    transform: moving
                        ? _PoseMotion.of(
                            widget.pose,
                          ).transform(_loop.value, s / 160)
                        : Matrix4.identity(),
                    child: Transform(
                      alignment: Alignment.bottomCenter,
                      transform: _bounce.isAnimating
                          ? _bounceTransform(_bounce.value)
                          : Matrix4.identity(),
                      child: child,
                    ),
                  );
                },
                child: ValueListenableBuilder<String>(
                  valueListenable: _frame,
                  builder: (context, frame, _) => widget.shadow
                      ? _DropShadow(child: image(frame))
                      : image(frame),
                ),
              ),
            ),
            if (widget.zzz)
              Positioned(
                right: s * .08,
                top: s * .12,
                child: AnimatedBuilder(
                  animation: _zzz,
                  builder: (context, _) => ValueListenableBuilder<String>(
                    valueListenable: _frame,
                    builder: (context, frame, _) => _bakedZ.contains(frame)
                        ? const SizedBox.shrink()
                        : SizedBox(
                            width: s * .3,
                            height: s * .3,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [for (var i = 0; i < 3; i++) _z(i)],
                            ),
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// One "z" of `wj-zzz`: rises and fades, staggered by 0.7 s.
  Widget _z(int i) {
    final s = widget.size;
    final t = ((_zzz.value * 2.6 - i * .7) % 2.6) / 2.6;
    final opacity = t < .2 ? t / .2 : (1 - t).clamp(0.0, 1.0);
    return Positioned(
      left: i * s * .06 + t * s * .05,
      top: -i * s * .07 - t * s * .12,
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
  }
}

/// One small, looping motion per pose, played while [Ojo.float] is on. Low
/// amplitude and slow, so it reads as alive and never as busy. Everything pivots
/// on OJO's feet.
class _PoseMotion {
  const _PoseMotion(this.period, this._at);

  /// The motion at loop position `t` (0 to 1) as dx, dy (px at 160 dp), scale
  /// x, scale y and a lean in radians.
  final Duration period;
  final ({double dx, double dy, double sx, double sy, double rot}) Function(
    double t,
  )
  _at;

  static double _wave(double t) => .5 - .5 * math.cos(t * 2 * math.pi);

  /// Up over the first [rise] of the loop, held until [fall], then back down.
  static double _hold(double t, {double rise = .3, double fall = .7}) {
    final up = Curves.easeInOut.transform((t / rise).clamp(0.0, 1.0));
    final down = Curves.easeInOut.transform(
      ((t - fall) / (1 - fall)).clamp(0.0, 1.0),
    );
    return up - down;
  }

  static final _idle = _PoseMotion(
    const Duration(milliseconds: 3000),
    (t) => (dx: 0, dy: -5 * _wave(t), sx: 1, sy: 1, rot: 0),
  );

  /// Speaking: two quick little pulses per loop, a hint of sway.
  static final _talk = _PoseMotion(const Duration(milliseconds: 1600), (t) {
    final p = _wave(t * 2 % 1);
    return (
      dx: 0,
      dy: -2 * p,
      sx: 1 - .012 * p,
      sy: 1 + .03 * p,
      rot: .015 * math.sin(t * 2 * math.pi),
    );
  });

  /// Shh: leans in a touch, holds it, eases back.
  static final _shh = _PoseMotion(const Duration(milliseconds: 2800), (t) {
    final h = _hold(t);
    return (dx: 3 * h, dy: 0, sx: 1, sy: 1, rot: -.06 * h);
  });

  /// Sleepy: slow breathing, the picture swells and settles.
  static final _sleepy = _PoseMotion(
    const Duration(milliseconds: 3000),
    (t) => (
      dx: 0,
      dy: 0,
      sx: 1 + .008 * _wave(t),
      sy: 1 + .025 * _wave(t),
      rot: 0,
    ),
  );

  /// Happy: a little hop and a tilt, then a rest before the next one.
  static final _happy = _PoseMotion(const Duration(milliseconds: 2200), (t) {
    final hop = t < .45 ? math.sin(t / .45 * math.pi) : 0.0;
    return (
      dx: 0,
      dy: -9 * hop,
      sx: 1,
      sy: 1,
      rot: .05 * math.sin(t * 2 * math.pi),
    );
  });

  /// Peek: slides and leans in from the side, then settles back.
  static final _peek = _PoseMotion(const Duration(milliseconds: 2600), (t) {
    final w = _wave(t);
    return (dx: 6 * w, dy: 0, sx: 1, sy: 1, rot: .04 * w);
  });

  static _PoseMotion of(OjoPose pose) => switch (pose) {
    OjoPose.neutral => _idle,
    OjoPose.talk => _talk,
    OjoPose.shh => _shh,
    OjoPose.sleep => _sleepy,
    OjoPose.wave => _happy,
    OjoPose.curious => _peek,
  };

  /// [k] scales the pixel amplitudes to OJO's size (1 at 160 dp).
  Matrix4 transform(double t, double k) {
    final m = _at(t);
    return Matrix4.translationValues(m.dx * k, m.dy * k, 0)
      ..rotateZ(m.rot)
      ..scaleByDouble(m.sx, m.sy, 1, 1);
  }
}

/// `drop-shadow(0 10px 14px rgba(76,62,126,.18))` under OJO.
class _DropShadow extends StatelessWidget {
  const _DropShadow({required this.child});
  final Widget child;

  static final _blur = ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          top: 10,
          bottom: -10,
          child: ImageFiltered(
            imageFilter: _blur,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                const Color(0xFF4C3E7E).withValues(alpha: .18),
                BlendMode.srcIn,
              ),
              child: child,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
