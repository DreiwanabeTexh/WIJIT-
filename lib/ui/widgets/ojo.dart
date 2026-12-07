import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../overlay/ojo_poses.dart';
import '../theme/wj_theme.dart';

/// The four poses the design uses. Each maps onto one of the shared pose
/// pictures in `assets/ojo/` (Assets 2 replaces those files under the same names).
enum OjoPose {
  neutral('idle', 'Neutral'),
  wave('happy', 'Waving'),
  curious('peek', 'Curious'),
  sleep('sleepy', 'Sleeping');

  const OjoPose(this.assetPose, this.label);

  /// The name in [ojoPoses] (and so the overlay request's `pose`).
  final String assetPose;
  final String label;

  String get asset => assetForPose(assetPose);

  static OjoPose fromName(String? name) => OjoPose.values.firstWhere(
    (p) => p.name == name,
    orElse: () => OjoPose.curious,
  );
}

/// OJO in a square box, bottom aligned. [float] bobs gently, a new [bounceKey]
/// plays one squash-and-stretch hop, [zzz] floats little z's (sleep pose).
class Ojo extends StatefulWidget {
  const Ojo({
    super.key,
    this.pose = OjoPose.neutral,
    this.size = 120,
    this.float = false,
    this.bounceKey,
    this.zzz = false,
    this.shadow = true,
  });

  final OjoPose pose;
  final double size;
  final bool float, zzz, shadow;
  final Object? bounceKey;

  @override
  State<Ojo> createState() => _OjoState();
}

class _OjoState extends State<Ojo> with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final AnimationController _zzz = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    _sync();
    if (widget.bounceKey != null) _bounce.forward(from: 0);
  }

  @override
  void didUpdateWidget(Ojo old) {
    super.didUpdateWidget(old);
    _sync();
    if (widget.bounceKey != null && widget.bounceKey != old.bounceKey) {
      _bounce.forward(from: 0);
    }
  }

  void _sync() {
    // Tests pump frames with a fake clock; repeating animations are fine there.
    widget.float ? _float.repeat() : _float.stop();
    widget.zzz ? _zzz.repeat() : _zzz.stop();
  }

  @override
  void dispose() {
    _float.dispose();
    _bounce.dispose();
    _zzz.dispose();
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
    final image = Image.asset(
      widget.pose.asset,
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
                animation: Listenable.merge([_float, _bounce]),
                builder: (context, child) {
                  final dy = widget.float
                      ? -6 * (0.5 - 0.5 * math.cos(_float.value * 2 * math.pi))
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform(
                      alignment: Alignment.bottomCenter,
                      transform: _bounce.isAnimating
                          ? _bounceTransform(_bounce.value)
                          : Matrix4.identity(),
                      child: child,
                    ),
                  );
                },
                child: widget.shadow ? _DropShadow(child: image) : image,
              ),
            ),
            if (widget.zzz)
              Positioned(
                right: s * .08,
                top: s * .12,
                child: AnimatedBuilder(
                  animation: _zzz,
                  builder: (context, _) => SizedBox(
                    width: s * .3,
                    height: s * .3,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [for (var i = 0; i < 3; i++) _z(i)],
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
