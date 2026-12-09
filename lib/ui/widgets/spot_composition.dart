import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../overlay/stage_geometry.dart';
import 'emote_burst.dart';
import 'ojo.dart';
import 'ojo_puppet.dart';
import 'ojo_puppet_motion.dart';
import 'ojo_puppet_parts.dart';
import 'stage_bubble.dart';

/// One peek from another spot than the corner (spec 015), drawn to fill the
/// stage's native window exactly (see [StageGeometry]) and cropped by it, so
/// the screen edge the window is flush to crops OJO:
///
/// * [OjoStage.edge]: he lies along the side edge, feet off screen, his head
///   and near arm come around it (about 80 degrees); the bubble sits above him.
/// * [OjoStage.top]: he hangs upside down from the top edge, swaying gently;
///   the bubble hangs beside him toward the centre, lower in the window.
/// * [OjoStage.bottom]: he pops up from the bottom middle like a gopher (three
///   quarters of him) and squashes as he lands; the bubble sits above.
///
/// [left] is the user's side (the window is on it, except for bottom). The
/// motion is passed in like [PeekComposition]'s: [ojoIn] and [bubbleIn] 0 to
/// 1 from the overlay's `PeekTimeline`, [hop] the tap hop, [time] since the
/// peek started (the sway and the landing).
class SpotComposition extends StatelessWidget {
  const SpotComposition({
    super.key,
    required this.spot,
    required this.pose,
    required this.left,
    required this.text,
    required this.actionLabel,
    this.onAction,
    this.ojoIn = 1,
    this.bubbleIn = 1,
    this.hop,
    this.prop,
    this.face,
    this.emote,
    this.emoteT,
    this.time = Duration.zero,
  }) : assert(
         spot == OjoStage.edge ||
             spot == OjoStage.top ||
             spot == OjoStage.bottom,
       );

  final OjoStage spot;
  final OjoPose pose;
  final bool left;
  final String text, actionLabel;
  final VoidCallback? onAction;
  final double ojoIn, bubbleIn;
  final double? hop;
  final PuppetProp? prop;
  final PuppetFace? face;
  final String? emote;
  final double? emoteT;
  final Duration time;

  /// OJO's puppet size here (his figure is about 120 dp tall).
  static const ojoSize = 150.0;

  /// His figure's height and where his feet are in the puppet's box.
  static const _figure = ojoSize * 408 / 512, _feetY = ojoSize * 478 / 512;

  /// From his soles to the middle of his head, and the head's half width.
  static const _headUp = 70.0, _headHalf = 46.0;

  /// How much of him shows hanging from the top and popping up from below.
  static const _hangs = .8, _pops = .75;

  @override
  Widget build(BuildContext context) {
    final size = StageGeometry.windowFor(spot, double.infinity);
    final w = size.width;
    // Everything is laid out for the right-hand side, then mirrored.
    double mx(double x) => left ? w - x : x;
    final sign = left ? -1.0 : 1.0;
    final rest = 1 - ojoIn;
    final t = time.inMicroseconds / 1e6;
    final hopDy = hop == null ? 0.0 : puppetHopAt(hop!).dy * ojoSize / 160;
    final hopS = hop == null
        ? (sx: 1.0, sy: 1.0)
        : (sx: puppetHopAt(hop!).sx, sy: puppetHopAt(hop!).sy);

    late final Offset feet;
    late final double deg;
    var sx = hopS.sx, sy = hopS.sy;
    PuppetFrame Function(PuppetFrame)? adjust;
    late final Rect emoteBox;
    late final Widget bubble;

    switch (spot) {
      case OjoStage.edge:
        // Lying along the edge, head inward and a little up.
        deg = -80 * sign;
        final up = Offset(
          math.sin(deg * math.pi / 180),
          -math.cos(deg * math.pi / 180),
        );
        feet =
            Offset(mx(w + 30 + 110 * rest), 188) +
            up * -hopDy; // the hop lifts him along his own up
        // His head tips up a little to look at the screen. (His arms stay
        // hidden behind his big head, as in the approved preview.)
        adjust = (f) => f.copyWith(headDeg: f.headDeg + 10 * sign);
        final headX = mx(w + 30 - _headUp * math.sin(80 * math.pi / 180));
        emoteBox = Rect.fromLTWH(mx(110) - 28, 150, 56, 56);
        bubble = StageBubble(
          anchorX: headX,
          y: 188 - _headUp * math.cos(80 * math.pi / 180) - _headHalf - 6,
          text: text,
          actionLabel: actionLabel,
          onAction: onAction,
          open: bubbleIn,
        );
      case OjoStage.top:
        // Upside down, hanging by his feet just above the window.
        final sway = 5 * math.sin(t * 2.4);
        deg = 180 + sway * sign;
        feet = Offset(
          mx(w - 64),
          -(1 - _hangs) * _figure - (_figure * _hangs + 20) * rest - hopDy,
        );
        emoteBox = Rect.fromLTWH(mx(118) - 28, 8, 56, 56);
        // Beside him toward the centre, lower in the window: its own area
        // stops short of his antenna.
        const area = 216.0;
        bubble = Positioned(
          left: left ? w - area : 0,
          width: area,
          top: 0,
          bottom: 0,
          child: Stack(
            children: [
              StageBubble(
                anchorX: left ? area - 190 : 190,
                y: 70,
                up: true,
                text: text,
                actionLabel: actionLabel,
                onAction: onAction,
                maxWidth: area - 16,
                open: bubbleIn,
              ),
            ],
          ),
        );
      default: // bottom
        deg = 0;
        final floor = size.height;
        feet = Offset(
          w / 2,
          floor + (1 - _pops) * _figure + (_figure * _pops + 10) * rest + hopDy,
        );
        // A squash as he lands, about half a second in.
        final land = ((t - .45) / .35).clamp(0.0, 1.0);
        final squash = math.sin(land * math.pi);
        sx *= 1 + .04 * squash;
        sy *= 1 - .08 * squash;
        emoteBox = Rect.fromLTWH(w / 2 + 54, 124, 56, 56);
        bubble = StageBubble(
          anchorX: w / 2,
          y: floor - _pops * _figure - 4,
          text: text,
          actionLabel: actionLabel,
          onAction: onAction,
          maxWidth: 256,
          open: bubbleIn,
        );
    }

    return SizedBox(
      width: size.width,
      height: size.height,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: feet.dx - ojoSize / 2,
              top: feet.dy - _feetY,
              width: ojoSize,
              height: ojoSize,
              child: Transform(
                // Around the middle of his feet.
                alignment: const Alignment(0, 2 * 478 / 512 - 1),
                transform: Matrix4.rotationZ(deg * math.pi / 180)
                  ..scaleByDouble(sx, sy, 1, 1),
                child: OjoPuppet(
                  pose: pose,
                  size: ojoSize,
                  prop: prop,
                  face: face,
                  adjust: adjust,
                ),
              ),
            ),
            if (emote != null && emoteT != null)
              Positioned.fromRect(
                rect: emoteBox,
                child: EmoteBurst(emote: emote!, t: emoteT!),
              ),
            bubble,
          ],
        ),
      ),
    );
  }
}
