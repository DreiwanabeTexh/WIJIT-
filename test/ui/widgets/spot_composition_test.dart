import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/stage_geometry.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/emote_burst.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/speech_bubble.dart';
import 'package:wijit/ui/widgets/spot_composition.dart';

/// The real on-screen box of [f]'s first match, with every transform (turned
/// upside down, lying sideways) taken into account.
Rect bounds(WidgetTester tester, Finder f) {
  final box = tester.renderObject<RenderBox>(f.first);
  final s = box.size;
  final pts = [
    Offset.zero,
    s.topRight(Offset.zero),
    s.bottomLeft(Offset.zero),
    s.bottomRight(Offset.zero),
  ].map(box.localToGlobal).toList();
  return Rect.fromLTRB(
    pts.map((p) => p.dx).reduce(math.min),
    pts.map((p) => p.dy).reduce(math.min),
    pts.map((p) => p.dx).reduce(math.max),
    pts.map((p) => p.dy).reduce(math.max),
  );
}

Finder part(String name) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName.contains(name),
);

/// OJO's eyes and mouth, together.
Rect face(WidgetTester tester) {
  final rects = [
    for (final n in ['eye_', 'mouth_'])
      for (final e in part(n).evaluate())
        bounds(tester, find.byWidget(e.widget)),
  ];
  return rects.reduce((a, b) => a.expandToInclude(b));
}

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host(
    OjoStage spot, {
    bool left = false,
    double ojoIn = 1,
    double bubbleIn = 1,
    double? hop,
    String text = 'Psst! Over here!',
    String? emote,
    double? emoteT,
    VoidCallback? onAction,
    Duration time = const Duration(seconds: 2),
  }) => MaterialApp(
    theme: buildWjTheme(WjColors.light),
    home: Align(
      alignment: Alignment.topLeft,
      child: SpotComposition(
        spot: spot,
        pose: OjoPose.talk,
        left: left,
        text: text,
        actionLabel: 'OK',
        onAction: onAction,
        ojoIn: ojoIn,
        bubbleIn: bubbleIn,
        hop: hop,
        emote: emote,
        emoteT: emoteT,
        time: time,
      ),
    ),
  );

  for (final spot in [OjoStage.edge, OjoStage.top, OjoStage.bottom]) {
    for (final left in [false, true]) {
      final side = left ? 'left' : 'right';
      group('${spot.name} ($side)', () {
        testWidgets('fills exactly its native window', (tester) async {
          phone(tester);
          await tester.pumpWidget(host(spot, left: left));
          expect(
            tester.getSize(find.byType(SpotComposition)),
            StageGeometry.windowFor(spot, 400),
          );
        });

        testWidgets('OJO is cropped by the screen edge, his face in sight', (
          tester,
        ) async {
          phone(tester);
          await tester.pumpWidget(host(spot, left: left));
          await tester.pump(const Duration(milliseconds: 50));
          final window = tester.getRect(find.byType(SpotComposition));
          final ojo = bounds(tester, find.byType(OjoPuppet));
          // Past the screen edge he comes from (the window is flush to it).
          switch (spot) {
            case OjoStage.edge:
              expect(
                left ? ojo.left < window.left : ojo.right > window.right,
                isTrue,
                reason: '$ojo',
              );
            case OjoStage.top:
              expect(ojo.top, lessThan(window.top));
            default:
              expect(ojo.bottom, greaterThan(window.bottom));
          }
          final f = face(tester);
          expect(window.contains(f.topLeft), isTrue, reason: '$f');
          expect(window.contains(f.bottomRight), isTrue, reason: '$f');
        });

        testWidgets('the bubble is inside the window and off his face', (
          tester,
        ) async {
          phone(tester);
          await tester.pumpWidget(
            host(
              spot,
              left: left,
              text:
                  'A long line that wraps over a few lines, to be sure it '
                  'still fits the window nicely.',
            ),
          );
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull);
          final window = tester.getRect(find.byType(SpotComposition));
          final bubble = tester.getRect(find.byType(SpeechBubble));
          expect(window.inflate(.5).contains(bubble.topLeft), isTrue);
          expect(window.inflate(.5).contains(bubble.bottomRight), isTrue);
          expect(bubble.overlaps(face(tester)), isFalse);
          final head = bounds(tester, part('head_blank'));
          switch (spot) {
            case OjoStage.edge || OjoStage.bottom:
              expect(bubble.bottom, lessThan(head.center.dy), reason: 'above');
            default:
              // Beside him toward the centre, lower in the window.
              expect(bubble.center.dy, greaterThan(head.center.dy));
              expect(
                left
                    ? bubble.center.dx > head.center.dx
                    : bubble.center.dx < head.center.dx,
                isTrue,
              );
          }
        });

        testWidgets('the button works', (tester) async {
          phone(tester);
          var taps = 0;
          await tester.pumpWidget(
            host(spot, left: left, onAction: () => taps++),
          );
          await tester.tap(find.text('OK'));
          expect(taps, 1);
        });

        testWidgets('out of sight before he comes in, no bubble', (
          tester,
        ) async {
          phone(tester);
          await tester.pumpWidget(
            host(spot, left: left, ojoIn: 0, bubbleIn: 0),
          );
          await tester.pump(const Duration(milliseconds: 50));
          final window = tester.getRect(find.byType(SpotComposition));
          expect(bounds(tester, part('head_blank')).overlaps(window), isFalse);
          final o = tester.widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(SpeechBubble),
                  matching: find.byType(Opacity),
                )
                .first,
          );
          expect(o.opacity, 0);
        });

        testWidgets('the emote shows in the window, off the bubble', (
          tester,
        ) async {
          phone(tester);
          await tester.pumpWidget(
            host(spot, left: left, emote: 'heart', emoteT: .5),
          );
          final window = tester.getRect(find.byType(SpotComposition));
          final emote = tester.getRect(find.byType(EmoteBurst));
          expect(window.inflate(.5).contains(emote.topLeft), isTrue);
          expect(window.inflate(.5).contains(emote.bottomRight), isTrue);
          expect(
            emote.overlaps(tester.getRect(find.byType(SpeechBubble))),
            isFalse,
          );
          expect(emote.overlaps(face(tester)), isFalse);
        });

        testWidgets('a tap hop moves him', (tester) async {
          phone(tester);
          await tester.pumpWidget(host(spot, left: left));
          final before = bounds(tester, part('head_blank'));
          await tester.pumpWidget(host(spot, left: left, hop: .45));
          final during = bounds(tester, part('head_blank'));
          expect(during.center, isNot(before.center));
        });
      });
    }
  }

  testWidgets('top: he sways gently, hanging from his feet', (tester) async {
    phone(tester);
    final heads = <double>[];
    for (final ms in [0, 400, 800, 1200]) {
      await tester.pumpWidget(
        host(OjoStage.top, time: Duration(milliseconds: ms)),
      );
      heads.add(bounds(tester, part('head_blank')).center.dx);
    }
    final spread = heads.reduce(math.max) - heads.reduce(math.min);
    expect(spread, inInclusiveRange(1, 20));
  });

  testWidgets('bottom: he squashes as he lands', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      host(OjoStage.bottom, time: const Duration(milliseconds: 3000)),
    );
    final rest = bounds(tester, part('head_blank'));
    await tester.pumpWidget(
      host(OjoStage.bottom, time: const Duration(milliseconds: 600)),
    );
    final landing = bounds(tester, part('head_blank'));
    expect(landing.height, lessThan(rest.height));
  });
}
