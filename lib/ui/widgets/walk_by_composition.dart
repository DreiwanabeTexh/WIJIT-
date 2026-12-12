import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../overlay/stage_geometry.dart';
import 'emote_burst.dart';
import 'ojo.dart';
import 'ojo_puppet.dart';
import 'ojo_puppet_motion.dart';
import 'ojo_puppet_parts.dart';
import 'stage_bubble.dart';

/// One instant of a walk-by (spec 015): OJO on the floor of the full-width
/// strip at the bottom of the screen ([width] x [height] dp, the native
/// window), his feet at [feetX], his body as [adjust] makes it (walking,
/// running, tripping; see `WalkByTimeline`), with a text-only bubble over his
/// head (the window takes no taps), dizzy stars, dust puffs and his emote.
/// Everything is passed in, so the overlay's clock and tests drive it alike.
class WalkByComposition extends StatelessWidget {
  const WalkByComposition({
    super.key,
    required this.width,
    required this.feetX,
    required this.pose,
    this.adjust,
    this.prop,
    this.face,
    this.text,
    this.bubbleOpen = 0,
    this.bubbleX,
    this.dizzy,
    this.dust = const [],
    this.dir = 1,
    this.emote,
    this.emoteT,
  });

  final double width, feetX;
  final OjoPose pose;
  final PuppetFrame Function(PuppetFrame)? adjust;
  final PuppetProp? prop;
  final PuppetFace? face;

  /// What the bubble says (null: no bubble) and how open it is, 0 to 1.
  final String? text;
  final double bubbleOpen;

  /// Where the bubble's tail points (default: over his feet).
  final double? bubbleX;

  /// Seconds the dizzy stars have been spinning; null: no stars.
  final double? dizzy;

  /// The run's dust puffs: where each rose and how old it is (s).
  final List<({double x, double age})> dust;

  /// The way he goes (1 to the right): where his head lies after a trip.
  final int dir;

  final String? emote;
  final double? emoteT;

  static const height = StageGeometry.stripHeight;

  /// His soles rest this far from the top of the strip.
  static const floor = height - 8;

  static const ojoSize = 150.0;
  static const _figure = ojoSize * 408 / 512, _feetY = ojoSize * 478 / 512;

  @override
  Widget build(BuildContext context) {
    final words = text;
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, d) in dust.indexed)
              Positioned(
                key: ValueKey('dust-$i'),
                left: d.x - 20,
                top: floor - 20,
                width: 40,
                height: 24,
                child: _Puff(age: d.age),
              ),
            Positioned(
              left: feetX - ojoSize / 2,
              top: floor - _feetY,
              width: ojoSize,
              height: ojoSize,
              child: OjoPuppet(
                pose: pose,
                size: ojoSize,
                prop: prop,
                face: face,
                adjust: adjust,
              ),
            ),
            if (dizzy != null)
              Positioned(
                key: const ValueKey('dizzy-stars'),
                // Over his head, which lies about 70 dp the way he went.
                left: feetX + dir * 68 - 32,
                top: floor - 96,
                width: 64,
                height: 32,
                child: CustomPaint(painter: _Stars(dizzy!)),
              ),
            if (emote != null && emoteT != null)
              Positioned(
                left: feetX + 46,
                top: floor - 110,
                child: EmoteBurst(emote: emote!, t: emoteT!),
              ),
            if (words != null && bubbleOpen > 0)
              StageBubble(
                anchorX: bubbleX ?? feetX,
                y: floor - _figure - 6,
                text: words,
                open: bubbleOpen,
                maxWidth: 260,
              ),
          ],
        ),
      ),
    );
  }
}

/// A little dust cloud from a running step: two puffs that grow and fade over
/// 0.35 s ([age] in seconds).
class _Puff extends StatelessWidget {
  const _Puff({required this.age});
  final double age;

  @override
  Widget build(BuildContext context) {
    final f = (age / .35).clamp(0.0, 1.0);
    final r = 3 + age * 22;
    return Opacity(
      opacity: .6 * (1 - f),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final dx in [-6.0, 4.0])
            Positioned(
              left: 20 + dx - r,
              top: 20 - r,
              width: 2 * r,
              height: 1.6 * r,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFB4AAC8),
                  borderRadius: BorderRadius.all(Radius.elliptical(40, 30)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Three yellow stars circling on a flat ellipse, [t] seconds in.
class _Stars extends CustomPainter {
  _Stars(this.t);
  final double t;

  static final _fill = Paint()..color = const Color(0xFFFFD66B);
  static final _edge = Paint()
    ..color = const Color(0xFFE0A82E)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final a = t * 6 + i * 2.09;
      final p = c + Offset(24 * math.cos(a), 7 * math.sin(a));
      // The ones in front are a little bigger.
      final r = 6.5 + 1.5 * math.sin(a);
      final path = Path();
      for (var k = 0; k < 10; k++) {
        final ang = -math.pi / 2 + k * math.pi / 5;
        final rad = k.isEven ? r : r * .45;
        final q = p + Offset(rad * math.cos(ang), rad * math.sin(ang));
        k == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      path.close();
      canvas
        ..drawPath(path, _fill)
        ..drawPath(path, _edge);
    }
  }

  @override
  bool shouldRepaint(_Stars old) => old.t != t;
}
