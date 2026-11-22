// PROVISIONAL OJO ART (placeholder by Dev 1). Draws OJO's poses as vectors so the team can
// SEE the app before the real art exists. Assets 2 replaces the exported PNGs in assets/ojo/
// (same file names, no code change). Regenerate with:
//   flutter test tool/art/export_ojo_art_test.dart
//
// Provisional pose list (Dev 2 confirms it from the OJO state machine):
//   idle   : resting / default
//   peek   : peeking in with a nudge (looking toward the screen)
//   talk   : speaking, waiting for an answer (open mouth)
//   happy  : the user acted (^ ^ eyes, big smile)
//   sleepy : snoozed (closed eyes, "z z")
//   shh    : suppressed while the user is busy / gaming (finger on the mouth)
import 'dart:math' as math;

import 'package:flutter/material.dart';

enum OjoPose { idle, peek, talk, happy, sleepy, shh }

class OjoPainter extends CustomPainter {
  const OjoPainter(this.pose);

  final OjoPose pose;

  static const _body = Color(0xFF9575CD);
  static const _edge = Color(0xFF6A4FB3);
  static const _ink = Color(0xFF3B2A63);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    Offset p(double x, double y) => Offset(x * s, y * s);

    final stroke = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025 * s
      ..strokeCap = StrokeCap.round;

    // Body, outline, highlight, cheeks.
    canvas.drawCircle(p(.5, .52), .38 * s, Paint()..color = _body);
    canvas.drawCircle(
      p(.5, .52),
      .38 * s,
      Paint()
        ..color = _edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.02 * s,
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(.36, .30), width: .16 * s, height: .09 * s),
      Paint()..color = Colors.white.withValues(alpha: .28),
    );
    final cheek = Paint()..color = const Color(0xFFF8BBD0).withValues(alpha: .85);
    canvas.drawCircle(p(.27, .61), .05 * s, cheek);
    canvas.drawCircle(p(.73, .61), .05 * s, cheek);

    // Open eye: white oval with a pupil.
    void eye(Offset c, {Offset look = Offset.zero, double open = 1}) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: .15 * s, height: .19 * s * open),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(c + look * s, .037 * s, Paint()..color = _ink);
    }

    final left = p(.38, .46);
    final right = p(.62, .46);

    void arcEye(Offset c, {required bool up}) {
      canvas.drawArc(
        Rect.fromCenter(center: c, width: .14 * s, height: .12 * s),
        up ? math.pi : 0,
        math.pi,
        false,
        stroke,
      );
    }

    void smile(double width, double height) {
      canvas.drawArc(
        Rect.fromCenter(center: p(.5, .62), width: width * s, height: height * s),
        0,
        math.pi,
        false,
        stroke,
      );
    }

    switch (pose) {
      case OjoPose.idle:
        eye(left, look: const Offset(0, .008));
        eye(right, look: const Offset(0, .008));
        smile(.12, .08);
      case OjoPose.peek:
        eye(left, look: const Offset(.028, -.02));
        eye(right, look: const Offset(.028, -.02));
        smile(.10, .07);
      case OjoPose.talk:
        eye(left);
        eye(right);
        final mouth = Rect.fromCenter(center: p(.5, .66), width: .12 * s, height: .11 * s);
        canvas.drawOval(mouth, Paint()..color = _ink);
        canvas.drawOval(
          Rect.fromCenter(center: p(.5, .695), width: .07 * s, height: .045 * s),
          Paint()..color = const Color(0xFFF48FB1),
        );
      case OjoPose.happy:
        arcEye(left, up: true);
        arcEye(right, up: true);
        canvas.drawArc(
          Rect.fromCenter(center: p(.5, .62), width: .20 * s, height: .15 * s),
          0,
          math.pi,
          true,
          Paint()..color = _ink,
        );
      case OjoPose.sleepy:
        arcEye(left, up: false);
        arcEye(right, up: false);
        canvas.drawLine(p(.46, .64), p(.54, .64), stroke);
        // "z z" drawn as shapes (text would need a font, which tests do not have).
        for (final z in const [(.70, .14, .13), (.81, .05, .09)]) {
          final x = z.$1 * s, y = z.$2 * s, w = z.$3 * s;
          canvas.drawPath(
            Path()
              ..moveTo(x, y)
              ..lineTo(x + w, y)
              ..lineTo(x, y + w)
              ..lineTo(x + w, y + w),
            stroke,
          );
        }
      case OjoPose.shh:
        eye(left, open: .6);
        eye(right, open: .6);
        final finger = RRect.fromRectAndRadius(
          Rect.fromCenter(center: p(.5, .69), width: .07 * s, height: .22 * s),
          Radius.circular(.035 * s),
        );
        canvas.drawRRect(finger, Paint()..color = const Color(0xFFFFCC80));
        canvas.drawRRect(
          finger,
          Paint()
            ..color = const Color(0xFFE0A050)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .012 * s,
        );
    }
  }

  @override
  bool shouldRepaint(OjoPainter oldDelegate) => oldDelegate.pose != pose;
}
