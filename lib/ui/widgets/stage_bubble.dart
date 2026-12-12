import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'speech_bubble.dart';

/// OJO's [SpeechBubble] placed in a stage's window (spec 015): over (or, with
/// [up], under) the point ([anchorX], [y]) its tail points at, centred on
/// [anchorX] but kept [margin] inside the window; the tail always points at
/// [anchorX] (as near as the bubble's rounded corners allow). Put it straight
/// into the window's [Stack]; it fills the window.
///
/// [open] runs 0 to 1 like the corner peek's bubble: it grows from, and
/// shrinks into, the tail's point, and cannot be tapped until it is mostly
/// open. Without an [actionLabel] the bubble is text only.
class StageBubble extends StatelessWidget {
  const StageBubble({
    super.key,
    required this.anchorX,
    required this.y,
    required this.text,
    this.actionLabel,
    this.onAction,
    this.up = false,
    this.open = 1,
    this.maxWidth = 224,
    this.margin = 8,
    this.maxLines = 3,
  });

  final double anchorX, y;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool up;
  final double open, maxWidth, margin;
  final int maxLines;

  /// The tail's point is this far past the bubble's edge.
  static const tailReach = 10.0;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: open < .6, // a closed or closing bubble is not a button
        child: Opacity(
          opacity: (open * 2).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: .4 + .6 * open,
            alignment: Alignment.topLeft,
            origin: Offset(anchorX, y),
            child: CustomMultiChildLayout(
              delegate: _BubbleLayout(
                anchorX: anchorX,
                y: y,
                up: up,
                maxWidth: maxWidth,
                margin: margin,
              ),
              children: [
                LayoutId(
                  id: _Slot.tail,
                  child: BubbleTail(
                    color: SpeechBubble.fillOf(context, hug: true),
                  ),
                ),
                LayoutId(
                  id: _Slot.bubble,
                  child: SpeechBubble(
                    text: text,
                    actionLabel: actionLabel,
                    onAction: onAction,
                    hug: true,
                    width: maxWidth,
                    maxLines: maxLines,
                    showTail: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _Slot { bubble, tail }

class _BubbleLayout extends MultiChildLayoutDelegate {
  _BubbleLayout({
    required this.anchorX,
    required this.y,
    required this.up,
    required this.maxWidth,
    required this.margin,
  });

  final double anchorX, y, maxWidth, margin;
  final bool up;

  /// The tail stays this far in from the bubble's sides (its round corners).
  static const _corner = 24.0;

  @override
  void performLayout(Size size) {
    final b = layoutChild(
      _Slot.bubble,
      BoxConstraints(
        maxWidth: math.max(0.0, math.min(maxWidth, size.width - 2 * margin)),
      ),
    );
    final double left = (anchorX - b.width / 2).clamp(
      margin,
      math.max(margin, size.width - margin - b.width),
    );
    final top = up
        ? y + StageBubble.tailReach
        : y - StageBubble.tailReach - b.height;
    positionChild(_Slot.bubble, Offset(left, top));
    final t = layoutChild(_Slot.tail, BoxConstraints.loose(size));
    final tx = b.width < 2 * _corner
        ? left + b.width / 2
        : anchorX.clamp(left + _corner, left + b.width - _corner).toDouble();
    final cy = up ? top : top + b.height;
    positionChild(_Slot.tail, Offset(tx - t.width / 2, cy - t.height / 2));
  }

  @override
  bool shouldRelayout(_BubbleLayout old) =>
      old.anchorX != anchorX ||
      old.y != y ||
      old.up != up ||
      old.maxWidth != maxWidth ||
      old.margin != margin;
}
