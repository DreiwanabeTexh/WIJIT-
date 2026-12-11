import 'dart:math';

import '../platform/context_snapshot.dart';

/// How the user is holding the phone, as far as one gravity reading can tell
/// (spec 016). Unknown means OJO behaves as before.
enum Posture { upright, lyingDown, unknown }

/// Reads the posture from the gate's gravity fact and screen rotation. The
/// gate only reports the numbers; this decides (constitution: facts in
/// Kotlin, decisions in Dart).
Posture postureOf(ContextSnapshot snapshot) {
  final g = snapshot.gravity;
  if (g == null) return Posture.unknown;
  final size = sqrt(g.x * g.x + g.y * g.y + g.z * g.z);
  // Far from 1 g (9.8 m/s²) the phone is moving: no answer.
  if (size < 7 || size > 12.5) return Posture.unknown;
  // Screen facing the floor: held up above the face, lying on the back.
  if (g.z < -0.35 * size) return Posture.lyingDown;
  // Phone on its side. With the app still in portrait, the user is on their
  // side; in landscape they are just watching something.
  if (g.x.abs() > 0.75 * size) {
    return switch (snapshot.displayRotation) {
      0 || 2 => Posture.lyingDown,
      1 || 3 => Posture.upright,
      _ => Posture.unknown,
    };
  }
  return Posture.upright;
}
