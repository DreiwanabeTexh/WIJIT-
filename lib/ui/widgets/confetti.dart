import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 18 little squares bursting out from the centre (`wj-confetti`).
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..forward();

  static const _colors = [
    Color(0xFF655497),
    Color(0xFFB9A4EA),
    Color(0xFFD9C9F7),
    Color(0xFF8F7CFF),
    Color(0xFFECE6FB),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduce motion: jump to the end, where every bit is invisible.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          clipBehavior: Clip.none,
          children: [for (var i = 0; i < 18; i++) _bit(i)],
        ),
      ),
    );
  }

  Widget _bit(int i) {
    final a = i / 18 * math.pi * 2;
    final r = 110.0 + i % 3 * 30;
    final dx = math.cos(a) * r, dy = math.sin(a) * r - 30;
    final delay = (i % 4) * 80 / 1900;
    final t = ((_c.value - delay) / (1 - delay)).clamp(0.0, 1.0);
    final e = const Cubic(.2, .7, .3, 1).transform(t);
    final s = 8.0 + i % 3 * 3;
    return Positioned(
      left: dx * e - s / 2,
      top: dy * e + 40 * t * t - s / 2,
      child: Opacity(
        opacity: t == 0 ? 0 : (1 - t * t).clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: t * 4 * (i.isEven ? 1 : -1),
          child: Container(
            width: s,
            height: s * (i.isOdd ? 1 : .5),
            decoration: BoxDecoration(
              color: _colors[i % 5],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}
