import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/wj_theme.dart';
import 'ojo.dart';
import 'ojo_puppet.dart';
import 'ojo_puppet_motion.dart';
import 'ojo_puppet_parts.dart';
import 'wj_widgets.dart';

/// OJO's speech bubble (the design's `OjoBubble/Overlay`).
///
/// Graded hierarchy kept recognisable: `Container -> Row -> (Text, Button)`.
/// [prominent] is the purple variant for firm reminders (meds). After [tapped]
/// it shows a check and OJO's [reply]. Without an [actionLabel] it is text
/// only (a walk-by window takes no taps); [showTail] false leaves the tail to
/// the caller (see `StageBubble`).
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.text,
    this.actionLabel,
    this.onAction,
    this.prominent = false,
    this.tapped = false,
    this.reply = '',
    this.header,
    this.headerIcon,
    this.tailLeft = true,
    this.countdown,
    this.width,
    this.maxLines,
    this.hug = false,
    this.tailInset = 32,
    this.showTail = true,
  });

  /// Over other apps there is nothing to blur, so the bubble is solid and
  /// only as wide as its words ([width] is then the maximum).
  final bool hug;

  /// Distance of the tail from the bubble's corner side.
  final double tailInset;

  /// Draws the tail under the bubble; false: no tail.
  final bool showTail;

  final String text, reply;

  /// The button's label; null: no button.
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool prominent, tapped, tailLeft;
  final String? header;
  final IconData? headerIcon;

  /// 1 -> 0 while the bubble waits before retracting; null hides the bar.
  final Animation<double>? countdown;
  final double? width;

  /// Cuts a longer message with an ellipsis (the real overlay window is small).
  final int? maxLines;

  /// The bubble's fill (and its tail's).
  static Color fillOf(
    BuildContext context, {
    bool prominent = false,
    bool hug = false,
  }) {
    final c = context.wj;
    return prominent
        ? WjColors.purple.withValues(alpha: .92)
        : (hug ? c.surface : c.glass);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    final bg = fillOf(context, prominent: prominent, hug: hug);
    final fg = prominent ? Colors.white : c.ink;
    final ring = prominent
        ? Colors.white.withValues(alpha: .25)
        : (c.isDark
              ? Colors.white.withValues(alpha: .1)
              : Colors.white.withValues(alpha: .7));
    final body = tapped
        ? Appear(
            pop: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: prominent ? Colors.white : c.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.check,
                      size: 19,
                      color: prominent ? WjColors.purple : c.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(reply, style: WjText.label.copyWith(color: fg)),
                  ),
                ],
              ),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (prominent && header != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      if (headerIcon != null) ...[
                        Icon(headerIcon, size: 14, color: WjColors.lilac),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          header!.toUpperCase(),
                          style: WjText.overline.copyWith(
                            color: WjColors.lilac,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              // Graded: Container -> Row -> (Text, Button).
              Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  prominent && header != null ? 6 : 10,
                  actionLabel == null ? 16 : 8,
                  10,
                ),
                child: Row(
                  mainAxisSize: hug ? MainAxisSize.min : MainAxisSize.max,
                  children: [
                    Flexible(
                      fit: hug ? FlexFit.loose : FlexFit.tight,
                      child: Text(
                        text,
                        maxLines: maxLines,
                        overflow: maxLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: WjText.label.copyWith(color: fg),
                      ),
                    ),
                    if (actionLabel case final label?) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: onAction,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          backgroundColor: prominent ? Colors.white : c.tint2,
                          foregroundColor: prominent
                              ? WjColors.purple
                              : c.onTint,
                          shape: const StadiumBorder(),
                          textStyle: WjText.label.copyWith(fontSize: 14.5),
                          tapTargetSize: MaterialTapTargetSize.padded,
                        ),
                        child: Text(label, maxLines: 1),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );

    final box = hug
        ? BoxConstraints(maxWidth: width ?? 252)
        : BoxConstraints.tightFor(width: width ?? (prominent ? 268 : 252));
    return ConstrainedBox(
      constraints: box,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showTail)
            Positioned(
              bottom: -7,
              left: tailLeft ? tailInset : null,
              right: tailLeft ? null : tailInset,
              child: BubbleTail(color: bg),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: ring),
                ),
                child: Stack(
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: body,
                    ),
                    if (countdown != null && !tapped)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 5,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: AnimatedBuilder(
                            animation: countdown!,
                            builder: (context, _) => LinearProgressIndicator(
                              value: countdown!.value,
                              minHeight: 3,
                              backgroundColor: prominent
                                  ? Colors.white.withValues(alpha: .2)
                                  : c.primary.withValues(alpha: .12),
                              valueColor: AlwaysStoppedAnimation(
                                prominent
                                    ? Colors.white.withValues(alpha: .8)
                                    : c.primary.withValues(alpha: .7),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bubble's tail: a rotated rounded square drawn under the bubble, so only
/// its point shows. Its tip is about 10 dp past the edge it straddles.
class BubbleTail extends StatelessWidget {
  const BubbleTail({super.key, required this.color});
  final Color color;

  /// Its box's size (the point is about 10 dp past the box's centre).
  static const size = 16.0;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: .785,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

/// OJO's puppet peeking in from the bottom corner of its parent, facing the
/// screen: waist-up, the floor cropping him at the chest, leaning a little
/// towards the middle of the screen (place inside a clipped Stack). Being the
/// puppet, he blinks, breathes and sways his antenna; the pose picks his mood
/// (talking moves his mouth, waving his arm). [scale] 1 is a 150 dp puppet, of
/// which the top 78% shows: about 96 dp tall and 92 wide at the corner.
class PeekingOjo extends StatelessWidget {
  const PeekingOjo({
    super.key,
    required this.pose,
    this.left = true,
    this.scale = 1,
    this.bounceKey,
    this.prop,
    this.face,
  });
  final OjoPose pose;
  final bool left;
  final double scale;
  final Object? bounceKey;

  /// A face over the mood's own (sad while he can't peek), if any.
  final PuppetFace? face;

  /// What he holds up (a cup of water, a phone), if anything.
  final PuppetProp? prop;

  /// His picture is [designSize] dp at scale 1, [shown] of it above the floor.
  static const designSize = 150.0, shown = .78;

  /// Holding a prop he shows more of his chest, so the prop is in sight; he is
  /// drawn smaller then, so his antenna stays as high as without a prop.
  static const shownWithProp = .90;
  static const _propShrink = (shown - .137) / (shownWithProp - .137);

  /// His figure's centre sits this share of his picture from the corner's side
  /// (so his shoulder is nearly at the edge), and he leans this many degrees
  /// in.
  static const centre = .36, lean = 7.0;

  @override
  Widget build(BuildContext context) {
    final showing = prop == null ? shown : shownWithProp;
    final size = designSize * scale * (prop == null ? 1 : _propShrink);
    final side = (centre - .5) * size; // negative: past the corner's side
    return Positioned(
      bottom: -(1 - showing) * size,
      left: left ? side : null,
      right: left ? null : side,
      child: Transform.rotate(
        angle: (left ? lean : -lean) * math.pi / 180,
        alignment: Alignment.bottomCenter,
        child: OjoPuppet(
          pose: pose,
          size: size,
          bounceKey: bounceKey,
          prop: prop,
          face: face,
        ),
      ),
    );
  }
}

/// Slides a corner-peeking child in from below-left/right (`wj-peek-in-*`).
class PeekIn extends StatefulWidget {
  const PeekIn({
    super.key,
    required this.child,
    this.left = true,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 700),
  });
  final Widget child;
  final bool left;
  final Duration delay, duration;

  @override
  State<PeekIn> createState() => _PeekInState();
}

class _PeekInState extends State<PeekIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: WjCurves.peekIn);
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) =>
          PeekSlide(progress: a.value, left: widget.left, child: child!),
      child: widget.child,
    );
  }
}

/// Where a corner-peeking child is while it slides in from below-left/right:
/// [progress] 0 is out of the corner (shifted, tilted), 1 is in place. A curve
/// that overshoots 1 springs a little past home. Used by [PeekIn] and by the
/// real overlay, which drives it from its own clock.
class PeekSlide extends StatelessWidget {
  const PeekSlide({
    super.key,
    required this.progress,
    required this.child,
    this.left = true,
  });
  final double progress;
  final bool left;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rest = 1 - progress;
    return Transform.translate(
      offset: Offset((left ? -1 : 1) * 60 * rest, 90 * rest),
      child: Transform.rotate(
        angle: (left ? -1 : 1) * .35 * rest,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    );
  }
}
