import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/emote_burst.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/ojo_puppet_motion.dart';
import 'package:wijit/ui/widgets/speech_bubble.dart';
import 'package:wijit/ui/widgets/walk_by_composition.dart';

Rect bounds(WidgetTester tester, Element e) {
  final box = e.renderObject! as RenderBox;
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

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host({
    double feetX = 180,
    String? text = 'Just passing by!',
    double bubbleOpen = 1,
    PuppetFrame Function(PuppetFrame)? adjust,
    double? dizzy,
    List<({double x, double age})> dust = const [],
    String? emote,
    double? emoteT,
    int dir = 1,
  }) => MaterialApp(
    theme: buildWjTheme(WjColors.light),
    home: Align(
      alignment: Alignment.bottomLeft,
      child: WalkByComposition(
        width: 360,
        feetX: feetX,
        pose: OjoPose.talk,
        adjust: adjust,
        text: text,
        bubbleOpen: bubbleOpen,
        dizzy: dizzy,
        dust: dust,
        dir: dir,
        emote: emote,
        emoteT: emoteT,
      ),
    ),
  );

  double floor(WidgetTester tester) =>
      tester.getRect(find.byType(WalkByComposition)).top +
      WalkByComposition.floor;

  testWidgets('fills the strip: the window width x 236 dp', (tester) async {
    phone(tester);
    await tester.pumpWidget(host());
    expect(
      tester.getSize(find.byType(WalkByComposition)),
      const Size(360, 236),
    );
  });

  testWidgets('standing, his feet are on the floor', (tester) async {
    phone(tester);
    await tester.pumpWidget(host());
    await tester.pump(const Duration(milliseconds: 50));
    final feet = [
      for (final e in part('leg_').evaluate()) bounds(tester, e).bottom,
    ];
    for (final y in feet) {
      expect(y, closeTo(floor(tester), 3));
    }
  });

  testWidgets('lying after a trip he rests on the floor, not through it', (
    tester,
  ) async {
    phone(tester);
    for (final dir in [1, -1]) {
      await tester.pumpWidget(
        host(
          dir: dir,
          adjust: (f) =>
              puppetTripAt(f, const Duration(milliseconds: 1200), dir: dir),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      final lowest = [
        for (final e
            in find
                .descendant(
                  of: find.byType(OjoPuppet),
                  matching: find.byType(Image),
                )
                .evaluate())
          bounds(tester, e).bottom,
      ].reduce(math.max);
      expect(lowest, lessThan(floor(tester) + 6), reason: 'through the floor');
      expect(lowest, greaterThan(floor(tester) - 6), reason: 'floating');
    }
  });

  testWidgets('a text-only bubble above his head, inside the window', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(host(feetX: 340));
    expect(find.byType(TextButton), findsNothing);
    expect(find.text('Just passing by!'), findsOneWidget);
    final window = tester.getRect(find.byType(WalkByComposition));
    final bubble = tester.getRect(find.byType(SpeechBubble));
    expect(bubble.right, lessThanOrEqualTo(window.right));
    expect(bubble.top, greaterThanOrEqualTo(window.top));
    final head = bounds(tester, part('head_blank').evaluate().first);
    expect(bubble.bottom, lessThan(head.top));
  });

  testWidgets('no text or a closed bubble: no bubble to see', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(text: null));
    expect(find.byType(SpeechBubble), findsNothing);
  });

  testWidgets('dizzy stars circle him while he lies there', (tester) async {
    phone(tester);
    await tester.pumpWidget(host());
    expect(find.byKey(const ValueKey('dizzy-stars')), findsNothing);
    await tester.pumpWidget(host(dizzy: .4));
    expect(find.byKey(const ValueKey('dizzy-stars')), findsOneWidget);
  });

  testWidgets('dust puffs where his feet were', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      host(dust: const [(x: 100, age: .1), (x: 140, age: .3)]),
    );
    expect(find.byKey(const ValueKey('dust-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('dust-1')), findsOneWidget);
    final puff = tester.getCenter(find.byKey(const ValueKey('dust-0')));
    expect(puff.dx, closeTo(100, 8));
    expect(puff.dy, closeTo(floor(tester), 8));
  });

  testWidgets('his emote pops beside him, off the bubble', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(emote: 'heart', emoteT: .4));
    final emote = tester.getRect(find.byType(EmoteBurst));
    final window = tester.getRect(find.byType(WalkByComposition));
    expect(window.contains(emote.topLeft), isTrue);
    expect(window.contains(emote.bottomRight), isTrue);
    expect(emote.overlaps(tester.getRect(find.byType(SpeechBubble))), isFalse);
  });
}
