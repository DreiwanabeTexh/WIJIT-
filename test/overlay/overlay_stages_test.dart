import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/overlay_entrypoint.dart';
import 'package:wijit/overlay/stage_geometry.dart';
import 'package:wijit/overlay/walk_by_timeline.dart';
import 'package:wijit/ui/widgets/emote_burst.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/peek_composition.dart';
import 'package:wijit/ui/widgets/speech_bubble.dart';
import 'package:wijit/ui/widgets/spot_composition.dart';
import 'package:wijit/ui/widgets/walk_by_composition.dart';

void main() {
  void phone(WidgetTester tester, {double w = 360, double h = 640}) {
    tester.view.physicalSize = Size(w, h);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> after(WidgetTester tester, int ms) =>
      tester.pump(Duration(milliseconds: ms));

  Widget app(
    String? stage, {
    Alignment alignment = Alignment.bottomLeft,
    VoidCallback? onAction,
    String text = 'Had some water lately?',
    String? reveal,
    String? emote,
    String? revealEmote,
    int retract = 10,
    ValueChanged<Map<String, String>>? onMove,
  }) => OverlayApp.fromRequest(
    {
      'text': text,
      'actionLabel': 'In a bit',
      'pose': 'talk',
      'corner': alignment == Alignment.bottomRight
          ? 'bottomRight'
          : 'bottomLeft',
      'retractSeconds': retract,
      'stage': ?stage,
      'reveal': ?reveal,
      'emote': ?emote,
      'revealEmote': ?revealEmote,
    },
    headStart: Duration.zero,
    onAction: onAction ?? () {},
    onMove: onMove,
  );

  group('request', () {
    test('fromRequest reads the stage; none or unknown is the corner', () {
      OjoStage stageOf(Object? s) => OverlayApp.fromRequest(
        {'text': 'x', 'stage': s},
        headStart: Duration.zero,
        onAction: () {},
      ).stage;
      expect(stageOf(null), OjoStage.corner);
      expect(stageOf('bogus'), OjoStage.corner);
      expect(stageOf(42), OjoStage.corner);
      for (final s in OjoStage.values) {
        expect(stageOf(s.name), s);
      }
    });

    testWidgets('an old request (no stage) is today\'s corner peek', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app(null));
      await after(tester, 800);
      expect(find.byType(PeekComposition), findsOneWidget);
      expect(find.byType(SpotComposition), findsNothing);
      expect(find.byType(WalkByComposition), findsNothing);
    });
  });

  group('spots', () {
    for (final (stage, alignment, corner) in [
      ('edge', Alignment.bottomRight, Alignment.centerRight),
      ('edge', Alignment.bottomLeft, Alignment.centerLeft),
      ('top', Alignment.bottomRight, Alignment.topRight),
      ('top', Alignment.bottomLeft, Alignment.topLeft),
      ('bottom', Alignment.bottomLeft, Alignment.bottomCenter),
    ]) {
      testWidgets('$stage ($alignment): flush to its spot, slides in, the '
          'bubble pops in', (tester) async {
        phone(tester);
        await tester.pumpWidget(app(stage, alignment: alignment));
        await tester.pump();
        SpotComposition spot() =>
            tester.widget<SpotComposition>(find.byType(SpotComposition));
        expect(spot().spot, OjoStage.fromName(stage));
        expect(spot().left, alignment == Alignment.bottomLeft);
        expect(spot().ojoIn, 0);
        await after(tester, 800);
        expect(spot().ojoIn, closeTo(1, 1e-6));
        expect(spot().bubbleIn, closeTo(1, 1e-6));
        final rect = tester.getRect(find.byType(SpotComposition));
        final view = Offset.zero & const Size(360, 640);
        final want = corner.inscribe(rect.size, view);
        expect(rect.topLeft, want.topLeft);
      });
    }

    testWidgets('a spot\'s button hops him out and reports once', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(app('top', onAction: () => taps++));
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 100);
      final spot = tester.widget<SpotComposition>(find.byType(SpotComposition));
      expect(spot.hop, isNotNull);
      expect(spot.pose, OjoPose.wave);
      await after(tester, 700);
      expect(taps, 1);
    });

    testWidgets('a two-beat chat reveals on a spot too', (tester) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(
        app(
          'edge',
          text: 'Why did the phone nap?',
          reveal: 'Low battery!',
          revealEmote: 'laugh',
          onAction: () => taps++,
        ),
      );
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 100);
      expect(find.text('Low battery!'), findsOneWidget);
      expect(find.byType(EmoteBurst), findsOneWidget);
      expect(taps, 0);
      await tester.tap(find.text('Haha'));
      await after(tester, 800);
      expect(taps, 1);
    });

    testWidgets('the emote still pops on a spot', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('bottom', emote: 'heart'));
      await after(tester, 1000);
      expect(find.byType(EmoteBurst), findsOneWidget);
    });

    testWidgets('a spot leaves before the window goes', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('top'));
      await after(tester, 9800);
      final spot = tester.widget<SpotComposition>(find.byType(SpotComposition));
      expect(spot.ojoIn, closeTo(0, 1e-6));
    });

    testWidgets('reduce motion: a spot fades in place, no slide', (
      tester,
    ) async {
      reduceMotion(tester);
      phone(tester);
      await tester.pumpWidget(app('edge'));
      await tester.pump();
      final spot = tester.widget<SpotComposition>(find.byType(SpotComposition));
      expect(spot.ojoIn, 1);
      expect(spot.hop, isNull);
      double fade() => tester
          .widget<Opacity>(find.byKey(const ValueKey('overlay-fade')))
          .opacity;
      expect(fade(), 0);
      await after(tester, 300);
      expect(fade(), 1);
    });
  });

  group('walk-bys', () {
    WalkByComposition walkBy(WidgetTester tester) =>
        tester.widget<WalkByComposition>(find.byType(WalkByComposition));

    testWidgets('walk: fills the strip, no button, never reports a tap', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(app('walk', onAction: () => taps++));
      await tester.pump();
      expect(
        tester.getRect(find.byType(WalkByComposition)),
        const Rect.fromLTWH(0, 640 - 236, 360, 236),
      );
      expect(walkBy(tester).feetX, lessThan(0), reason: 'from the left side');
      await after(tester, 3000);
      expect(walkBy(tester).feetX, closeTo(180, .01));
      expect(find.text('Had some water lately?'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
      await after(tester, 6800); // 9.8 s
      expect(walkBy(tester).feetX, greaterThan(360));
      expect(taps, 0);
    });

    testWidgets('from the right corner he walks to the left', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('walk', alignment: Alignment.bottomRight));
      await tester.pump();
      expect(walkBy(tester).feetX, greaterThan(360));
      expect(walkBy(tester).dir, -1);
    });

    testWidgets('a joke shows its punchline by itself halfway', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        app('walk', text: 'Why?', reveal: 'Because!', revealEmote: 'laugh'),
      );
      await after(tester, 4700);
      expect(find.text('Why?'), findsOneWidget);
      await after(tester, 400); // 5.1 s
      expect(find.text('Because!'), findsOneWidget);
      expect(walkBy(tester).emote, 'laugh');
    });

    testWidgets('trip: "Oops! I\'m okay!" first, then his line', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('trip'));
      await after(tester, 2500);
      expect(walkBy(tester).dizzy, isNotNull);
      await after(tester, 1800); // 4.3 s
      expect(find.text(WalkByTimeline.oops), findsOneWidget);
      expect(find.text('Had some water lately?'), findsNothing);
      await after(tester, 1700); // 6 s
      expect(find.text('Had some water lately?'), findsOneWidget);
    });

    testWidgets('run: across in about 2.6 s, then the window sits empty', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('run'));
      await after(tester, 1500);
      expect(walkBy(tester).dust, isNotEmpty);
      expect(find.text('Had some water lately?'), findsOneWidget);
      await after(tester, 1300); // 2.8 s
      expect(walkBy(tester).feetX, greaterThan(360));
      expect(walkBy(tester).bubbleOpen, 0);
    });

    testWidgets('reduce motion: he stands in the middle and fades', (
      tester,
    ) async {
      reduceMotion(tester);
      phone(tester);
      await tester.pumpWidget(app('trip'));
      await tester.pump();
      expect(walkBy(tester).feetX, 180);
      await after(tester, 2500);
      expect(walkBy(tester).feetX, 180);
      expect(walkBy(tester).dizzy, isNull);
      expect(find.text('Had some water lately?'), findsOneWidget);
      double fade() => tester
          .widget<Opacity>(find.byKey(const ValueKey('overlay-fade')))
          .opacity;
      expect(fade(), 1);
      await after(tester, 7300); // 9.8 s
      expect(fade(), 0);
    });

    testWidgets('the bubble is the text-only kind', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('walk'));
      await after(tester, 3000);
      final bubble = tester.widget<SpeechBubble>(find.byType(SpeechBubble));
      expect(bubble.actionLabel, isNull);
    });
  });

  group('sneak', () {
    PeekComposition corner(WidgetTester tester) =>
        tester.widget<PeekComposition>(find.byType(PeekComposition));

    testWidgets('hides and seeks, moving the window, then peeks', (
      tester,
    ) async {
      phone(tester);
      final moves = <Map<String, String>>[];
      await tester.pumpWidget(app('sneak', onMove: moves.add));
      await tester.pump();
      // He starts at the opposite corner.
      expect(moves, [
        {'stage': 'corner', 'corner': 'bottomRight'},
      ]);
      await after(tester, 900);
      expect(corner(tester).left, isFalse);
      expect(corner(tester).ojoIn, inExclusiveRange(0, 1), reason: 'ears');
      expect(corner(tester).bubbleIn, 0);
      expect(
        tester.getBottomRight(find.byType(PeekComposition)).dx,
        360,
        reason: 'drawn in the opposite corner',
      );
      await after(tester, 800); // 1.7 s: the edge on the user's side
      expect(moves.last, {'stage': 'edge', 'corner': 'bottomLeft'});
      expect(find.byType(SpotComposition), findsOneWidget);
      await after(tester, 500); // 2.2 s
      final spot = tester.widget<SpotComposition>(find.byType(SpotComposition));
      expect(spot.spot, OjoStage.edge);
      expect(spot.left, isTrue);
      expect(spot.ojoIn, inExclusiveRange(0, 1), reason: 'eyes only');
      expect(spot.bubbleIn, 0);
      await after(tester, 900); // 3.1 s: the real peek in his own corner
      expect(moves.last, {'stage': 'corner', 'corner': 'bottomLeft'});
      expect(moves, hasLength(3));
      expect(corner(tester).left, isTrue);
      expect(corner(tester).bubbleIn, 0, reason: 'the bubble comes at 3.4 s');
      await after(tester, 700); // 3.8 s
      expect(corner(tester).ojoIn, closeTo(1, 1e-6));
      expect(corner(tester).bubbleIn, closeTo(1, 1e-6));
      expect(find.text('Had some water lately?'), findsOneWidget);
      await after(tester, 6000); // 9.8 s
      expect(corner(tester).ojoIn, closeTo(0, 1e-6));
      expect(moves, hasLength(3));
    });

    testWidgets('comes in with a cheeky face, then his own mood', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('sneak'));
      await after(tester, 3300);
      expect(corner(tester).pose, OjoPose.wave);
      await after(tester, 2000);
      expect(corner(tester).pose, OjoPose.talk);
    });

    testWidgets('a tap during the hide-and-seek jumps to the peek', (
      tester,
    ) async {
      phone(tester);
      final moves = <Map<String, String>>[];
      var taps = 0;
      await tester.pumpWidget(
        app('sneak', onMove: moves.add, onAction: () => taps++),
      );
      await after(tester, 800);
      await tester.tap(find.byType(PeekComposition));
      await tester.pump();
      expect(moves.last, {'stage': 'corner', 'corner': 'bottomLeft'});
      await after(tester, 800); // 1.6 s
      expect(corner(tester).left, isTrue);
      expect(corner(tester).bubbleIn, closeTo(1, 1e-6));
      expect(moves, hasLength(2), reason: 'no more hops');
      expect(taps, 0, reason: 'that tap only skipped the game');
      await tester.tap(find.text('In a bit'));
      await after(tester, 800);
      expect(taps, 1, reason: 'the final peek is a normal peek');
    });

    testWidgets('the right corner hides on the left first', (tester) async {
      phone(tester);
      final moves = <Map<String, String>>[];
      await tester.pumpWidget(
        app('sneak', alignment: Alignment.bottomRight, onMove: moves.add),
      );
      await tester.pump();
      await after(tester, 1700);
      expect(moves, [
        {'stage': 'corner', 'corner': 'bottomLeft'},
        {'stage': 'edge', 'corner': 'bottomRight'},
      ]);
    });

    testWidgets('reduce motion: no hops, a corner fade', (tester) async {
      reduceMotion(tester);
      phone(tester);
      final moves = <Map<String, String>>[];
      await tester.pumpWidget(app('sneak', onMove: moves.add));
      await after(tester, 4000);
      expect(moves, isEmpty);
      expect(corner(tester).left, isTrue);
      expect(corner(tester).ojoIn, 1);
      expect(find.byKey(const ValueKey('overlay-fade')), findsOneWidget);
    });
  });
}
