import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/posture.dart';
import 'package:wijit/platform/context_snapshot.dart';

ContextSnapshot phone(double x, double y, double z, {int? rotation = 0}) =>
    ContextSnapshot.fromMap({
      'gravity': [x, y, z],
      'displayRotation': rotation,
    });

void main() {
  group('is the user lying down? (spec 016)', () {
    test('no reading: unknown, so OJO behaves as before', () {
      expect(postureOf(const ContextSnapshot.unavailable()), Posture.unknown);
    });

    test('sitting, phone tilted toward the face: upright', () {
      expect(postureOf(phone(0.3, 7.5, 6.2)), Posture.upright);
    });

    test('looking down at the phone in the lap: upright', () {
      expect(postureOf(phone(0.2, 3.0, 9.2)), Posture.upright);
    });

    test('on the back, screen held above the face: lying', () {
      expect(postureOf(phone(0.4, 2.5, -9.3)), Posture.lyingDown);
      expect(postureOf(phone(0.1, 6.0, -7.5)), Posture.lyingDown);
    });

    test('on the side, phone sideways but the app still portrait: lying', () {
      expect(postureOf(phone(9.2, 1.0, 2.5)), Posture.lyingDown);
      expect(postureOf(phone(-9.0, 0.8, 3.0)), Posture.lyingDown);
    });

    test('phone sideways with the app in landscape: upright (a video)', () {
      expect(postureOf(phone(9.2, 1.0, 2.5, rotation: 1)), Posture.upright);
      expect(postureOf(phone(-9.0, 0.8, 3.0, rotation: 3)), Posture.upright);
    });

    test('sideways with an unknown rotation: unknown', () {
      expect(postureOf(phone(9.2, 1.0, 2.5, rotation: null)), Posture.unknown);
    });

    test('a shaky reading far from 1 g (walking, a bump): unknown', () {
      expect(postureOf(phone(0.5, 2.0, -3.0)), Posture.unknown);
      expect(postureOf(phone(4.0, 12.0, -8.0)), Posture.unknown);
    });
  });
}
