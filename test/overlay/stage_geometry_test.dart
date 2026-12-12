import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/stage_geometry.dart';
import 'package:wijit/ui/widgets/peek_composition.dart';

void main() {
  test('a request stage name picks the stage; unknown or null is corner', () {
    expect(OjoStage.fromName(null), OjoStage.corner);
    expect(OjoStage.fromName('nope'), OjoStage.corner);
    for (final s in OjoStage.values) {
      expect(OjoStage.fromName(s.name), s);
    }
  });

  test('only walk-bys are walk-bys (and take no taps)', () {
    expect(OjoStage.values.where((s) => s.walkBy), [
      OjoStage.walk,
      OjoStage.run,
      OjoStage.trip,
    ]);
  });

  test('window sizes per stage, in dp', () {
    expect(StageGeometry.windowFor(OjoStage.corner, 400), const Size(272, 204));
    expect(StageGeometry.windowFor(OjoStage.sneak, 400), const Size(272, 204));
    expect(StageGeometry.windowFor(OjoStage.edge, 400), const Size(240, 236));
    expect(StageGeometry.windowFor(OjoStage.top, 400), const Size(272, 232));
    expect(StageGeometry.windowFor(OjoStage.bottom, 400), const Size(272, 204));
    for (final s in [OjoStage.walk, OjoStage.run, OjoStage.trip]) {
      expect(StageGeometry.windowFor(s, 411), const Size(411, 236));
    }
    // A display narrower than the window: native caps the width.
    expect(StageGeometry.windowFor(OjoStage.corner, 250), const Size(250, 204));
  });

  test('the corner is the peek composition\'s own size', () {
    expect(
      StageGeometry.corner,
      const Size(PeekComposition.width, PeekComposition.height),
    );
  });

  test('the numbers match native OverlayGeometry.kt', () {
    final kt = File(
      'android/app/src/main/kotlin/com/wijit/wijit/overlay/OverlayGeometry.kt',
    ).readAsStringSync();
    double dp(String name) => double.parse(
      RegExp('const val $name = (-?\\d+)').firstMatch(kt)!.group(1)!,
    );
    expect(StageGeometry.corner, Size(dp('WIDTH_DP'), dp('HEIGHT_DP')));
    expect(StageGeometry.edge, Size(dp('EDGE_W_DP'), dp('EDGE_H_DP')));
    expect(StageGeometry.edgeOffsetY, dp('EDGE_Y_DP'));
    expect(StageGeometry.top, Size(dp('WIDTH_DP'), dp('TOP_H_DP')));
    expect(StageGeometry.stripHeight, dp('STRIP_H_DP'));
  });
}
