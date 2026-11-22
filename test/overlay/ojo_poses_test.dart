import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/ojo_poses.dart';

void main() {
  test('the pose list matches the art files in assets/ojo/ exactly', () {
    final files = Directory('assets/ojo')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.startsWith('ojo_') && n.endsWith('.png'))
        .map((n) => n.substring(4, n.length - 4))
        .toSet();
    expect(files, ojoPoses.toSet(),
        reason: 'add a pose to lib/overlay/ojo_poses.dart when Assets 2 adds a file (and vice versa)');
  });

  test('pose keys are plain lowercase names (safe to build an asset path from)', () {
    final plain = RegExp(r'^[a-z][a-z0-9_]*$');
    for (final pose in ojoPoses) {
      expect(plain.hasMatch(pose), isTrue, reason: pose);
    }
  });

  test('the resting and the nudge poses are in the list', () {
    expect(ojoPoses, containsAll([restingPose, nudgePose]));
  });

  test('assetForPose builds the path used by the overlay', () {
    expect(assetForPose('talk'), 'assets/ojo/ojo_talk.png');
  });
}
