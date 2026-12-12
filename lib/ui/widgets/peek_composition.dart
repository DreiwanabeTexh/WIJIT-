import 'package:flutter/material.dart';

import '../../overlay/peek_timeline.dart';
import 'emote_burst.dart';
import 'ojo.dart';
import 'ojo_puppet_motion.dart';
import 'ojo_puppet_parts.dart';
import 'speech_bubble.dart';

/// One peek, drawn once: OJO coming in from the very screen corner (his puppet
/// facing the screen, leaning in and cropped at the chest by the bottom edge,
/// as [PeekingOjo]) with his [SpeechBubble] floating above and inward from him,
/// the tail pointing down at his head. The real overlay window and the Settings preview both draw this, so
/// they cannot drift apart; the preview just scales it down.
///
/// It is [width] x [height] dp and clips at its own edges, so put it flush in
/// the corner it peeks from. The native overlay window has the same size (keep
/// `OverlayGeometry` in `OverlayGeometry.kt` in sync).
///
/// Motion is passed in, so the real overlay's clock (`PeekTimeline`) and the
/// preview drive it alike: [ojoIn] and [bubbleIn] run 0 to 1 (OJO may overshoot
/// 1), [hop] is the tap hop, 0 to 1, or null.
class PeekComposition extends StatelessWidget {
  const PeekComposition({
    super.key,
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
  });

  /// The window size in dp: OJO's visible part (about 101 x 106) plus the
  /// bubble above him (224 wide, up to three lines), as small as it can be.
  static const width = 272.0, height = 204.0;

  static const _bubbleWidth = 224.0;

  /// [PeekingOjo]'s design size is 150 dp; at this scale his visible part is
  /// about 101 dp wide and 106 dp tall.
  static const _ojoScale = 1.1;

  /// The bubble's inset from the corner's side and its bottom edge's distance
  /// from the floor (OJO's head ends just under the tail).
  static const _bubbleInset = 40.0, _bubbleBottom = 112.0;

  /// The tail sits over OJO's inner ear (pointing at his head, not at his
  /// antenna); the bubble grows from, and shrinks into, the tail's tip
  /// [_tailTip] dp in.
  static const _tailInset = 52.0, _tailTip = _tailInset + 8;

  /// The emote's box (twice its glyph size) sits just past OJO's inner side
  /// ([_emoteInset] from the corner's side), above his shoulder, its bottom
  /// [_emoteBottom] above the floor: it ends under the bubble's bottom edge
  /// ([_bubbleBottom]), so it never covers the bubble's button.
  static const _emoteInset = 100.0, _emoteBottom = 36.0;

  final OjoPose pose;
  final bool left;
  final String text, actionLabel;
  final VoidCallback? onAction;
  final double ojoIn, bubbleIn;
  final double? hop;

  /// What OJO holds up while he peeks, if anything.
  final PuppetProp? prop;

  /// A face over the mood's own (sad while he can't peek), if any.
  final PuppetFace? face;

  /// An [EmoteBurst] name OJO pops out beside him and how far it has played
  /// (0 to 1); nothing is drawn unless both are set.
  final String? emote;
  final double? emoteT;

  @override
  Widget build(BuildContext context) {
    final hopping = hop;
    final (hopDy, sx, sy) = hopping == null ? (0.0, 1.0, 1.0) : _hop(hopping);
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: PeekSlide(
                progress: ojoIn,
                left: left,
                child: Transform(
                  alignment: left
                      ? Alignment.bottomLeft
                      : Alignment.bottomRight,
                  transform: Matrix4.translationValues(0, hopDy, 0)
                    ..scaleByDouble(sx, sy, 1, 1),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PeekingOjo(
                        pose: pose,
                        left: left,
                        scale: _ojoScale,
                        prop: prop,
                        face: face,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (emote != null && emoteT != null)
              Positioned(
                bottom: _emoteBottom,
                left: left ? _emoteInset : null,
                right: left ? null : _emoteInset,
                child: EmoteBurst(emote: emote!, t: emoteT!),
              ),
            Positioned(
              bottom: _bubbleBottom,
              left: left ? _bubbleInset : null,
              right: left ? null : _bubbleInset,
              child: IgnorePointer(
                ignoring:
                    bubbleIn < .6, // a closed or closing bubble is not a button
                child: Opacity(
                  opacity: (bubbleIn * 2).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: .4 + .6 * bubbleIn,
                    // Grows from, and shrinks into, the tail's tip.
                    alignment: left
                        ? Alignment.bottomLeft
                        : Alignment.bottomRight,
                    origin: Offset(left ? _tailTip : -_tailTip, 0),
                    child: SpeechBubble(
                      width: _bubbleWidth,
                      hug: true,
                      tailInset: _tailInset,
                      text: text,
                      actionLabel: actionLabel,
                      tailLeft: left,
                      maxLines: 3,
                      onAction: onAction,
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

  /// A quick hop: squash, jump, land. Returns dy (dp), scale x, scale y.
  static (double, double, double) _hop(double t) {
    double lerp(double a, double b, double f) => a + (b - a) * f;
    if (t < .25) {
      final f = t / .25;
      return (0, lerp(1, 1.04, f), lerp(1, .95, f));
    }
    if (t < .6) {
      final f = (t - .25) / .35;
      return (lerp(0, -16, f), lerp(1.04, .98, f), lerp(.95, 1.03, f));
    }
    final f = (t - .6) / .4;
    return (
      lerp(-16, 0, Curves.easeIn.transform(f)),
      lerp(.98, 1, f),
      lerp(1.03, 1, f),
    );
  }
}

/// A [PeekComposition] that plays the real peek's enter once (OJO slides in,
/// the bubble pops in) and then stays. The Settings preview uses it, scaled
/// down; it runs the same [PeekTimeline] the overlay does. With the system's
/// "remove animations" setting on it shows in place at once.
class PeekPlayer extends StatefulWidget {
  const PeekPlayer({
    super.key,
    required this.pose,
    required this.left,
    required this.text,
    required this.actionLabel,
    this.face,
  });

  final OjoPose pose;
  final bool left;
  final String text, actionLabel;
  final PuppetFace? face;

  @override
  State<PeekPlayer> createState() => _PeekPlayerState();
}

class _PeekPlayerState extends State<PeekPlayer>
    with SingleTickerProviderStateMixin {
  final _timeline = PeekTimeline();
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: PeekTimeline.enterEnd,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = PeekTimeline.enterEnd * _c.value;
        return PeekComposition(
          pose: widget.pose,
          left: widget.left,
          text: widget.text,
          actionLabel: widget.actionLabel,
          face: widget.face,
          ojoIn: _timeline.ojoIn(t),
          bubbleIn: _timeline.bubbleIn(t),
        );
      },
    );
  }
}
