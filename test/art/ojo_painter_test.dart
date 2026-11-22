import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import '../../tool/art/ojo_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('there are six provisional poses with stable file keys', () {
    expect(OjoPose.values.map((p) => p.name),
        ['idle', 'peek', 'talk', 'happy', 'sleepy', 'shh']);
  });

  for (final pose in OjoPose.values) {
    test('${pose.name} paints without throwing at small and large sizes', () {
      for (final size in const [48.0, 512.0]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        OjoPainter(pose).paint(canvas, ui.Size(size, size));
        recorder.endRecording().dispose();
      }
    });
  }

  test('repaints only when the pose changes', () {
    expect(const OjoPainter(OjoPose.idle).shouldRepaint(const OjoPainter(OjoPose.idle)), isFalse);
    expect(const OjoPainter(OjoPose.idle).shouldRepaint(const OjoPainter(OjoPose.talk)), isTrue);
  });
}
