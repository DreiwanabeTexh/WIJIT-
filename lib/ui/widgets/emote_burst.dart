import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A little emoji OJO pops out (spec 014): it pops in with an overshoot, a
/// small puff of sparkle dots flies out, then it floats up and fades away.
///
/// It is a pure function of [t] (0 to 1, about [length] long), so the overlay's
/// clock, the Home player and tests all drive it alike. Fully invisible at 1.
/// With the system's "remove animations" setting it only fades, in place.
/// An unknown [emote] name draws nothing.
class EmoteBurst extends StatelessWidget {
  const EmoteBurst({
    super.key,
    required this.emote,
    required this.t,
    this.size = 28,
  });

  final String emote;

  /// Progress, 0 to 1.
  final double t;
  final double size;

  /// How long one burst plays.
  static const length = Duration(milliseconds: 1600);

  /// How far it floats up, in dp.
  static const rise = 40.0;

  static const emoji = {
    'heart': '❤️',
    'sparkles': '✨',
    'star': '⭐',
    'laugh': '😂',
  };

  static const _dots = 4;

  @override
  Widget build(BuildContext context) {
    final glyph = emoji[emote];
    if (glyph == null) return const SizedBox.shrink();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final p = t.clamp(0.0, 1.0);
    final double opacity;
    if (reduce) {
      opacity = (p / .15).clamp(0.0, 1.0) * (1 - (p - .6) / .4).clamp(0.0, 1.0);
    } else {
      opacity = (1 - (p - .6) / .4).clamp(0.0, 1.0);
    }
    final lift = reduce
        ? 0.0
        : Curves.easeOut.transform(((p - .3) / .7).clamp(0.0, 1.0)) * rise;
    final scale = reduce ? 1.0 : _pop(p);
    final box = size * 2;
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: box,
        height: box,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (!reduce && p < .4) ..._puff(p),
            Transform.translate(
              offset: Offset(0, -lift),
              child: Transform.scale(
                key: const ValueKey('emote-pop'),
                scale: scale,
                child: Text(glyph, style: TextStyle(fontSize: size, height: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 0 to 1.2 in the first 15 %, back to 1 by 25 %, then 1.
  static double _pop(double p) {
    if (p < .15) return Curves.easeOut.transform(p / .15) * 1.2;
    if (p < .25) return 1.2 - .2 * Curves.easeInOut.transform((p - .15) / .1);
    return 1;
  }

  List<Widget> _puff(double p) {
    final f = ((p - .05) / .35).clamp(0.0, 1.0);
    final reach = size * .9 * Curves.easeOut.transform(f);
    return [
      for (var i = 0; i < _dots; i++)
        Transform.translate(
          key: ValueKey('emote-dot-$i'),
          offset: Offset.fromDirection(
            -math.pi / 2 + (i - (_dots - 1) / 2) * .9,
            reach,
          ),
          child: Opacity(
            opacity: 1 - f,
            child: Container(
              width: size * .16,
              height: size * .16,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD66B),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
    ];
  }
}

/// An [EmoteBurst] that runs its own clock once (Home). A new [playKey]
/// replays it; it is invisible before and after.
class EmoteBurstPlayer extends StatefulWidget {
  const EmoteBurstPlayer({
    super.key,
    required this.emote,
    required this.playKey,
    this.size = 28,
  });

  final String emote;
  final Object playKey;
  final double size;

  @override
  State<EmoteBurstPlayer> createState() => _EmoteBurstPlayerState();
}

class _EmoteBurstPlayerState extends State<EmoteBurstPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: EmoteBurst.length,
  )..forward();

  @override
  void didUpdateWidget(EmoteBurstPlayer old) {
    super.didUpdateWidget(old);
    if (old.playKey != widget.playKey || old.emote != widget.emote) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          EmoteBurst(emote: widget.emote, t: _c.value, size: widget.size),
    ),
  );
}
