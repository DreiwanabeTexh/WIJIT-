// Generator, not a real test: renders the provisional OJO art to disk.
//   flutter test tool/art/export_ojo_art_test.dart
// Writes assets/ojo/ojo_<pose>.png (512x512, transparent) and the Android launcher icons
// (android/app/src/main/res/mipmap-*/ic_launcher.png). Assets 2 replaces these files with
// the final art under the same names.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ojo_painter.dart';

Future<void> _render(
  WidgetTester tester,
  Widget child,
  double size,
  String path,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(width: size, height: size, child: child),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path)..createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('export OJO poses', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1200);
    addTearDown(tester.view.reset);

    for (final pose in OjoPose.values) {
      await _render(
        tester,
        CustomPaint(painter: OjoPainter(pose)),
        512,
        'assets/ojo/ojo_${pose.name}.png',
      );
    }
  });

  testWidgets('export launcher icons', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1200);
    addTearDown(tester.view.reset);

    const sizes = {'mdpi': 48.0, 'hdpi': 72.0, 'xhdpi': 96.0, 'xxhdpi': 144.0, 'xxxhdpi': 192.0};
    for (final e in sizes.entries) {
      await _render(
        tester,
        Container(
          color: const Color(0xFFEDE7F6),
          padding: EdgeInsets.all(e.value * 0.08),
          child: const CustomPaint(painter: OjoPainter(OjoPose.idle)),
        ),
        e.value,
        'android/app/src/main/res/mipmap-${e.key}/ic_launcher.png',
      );
    }
  });
}
