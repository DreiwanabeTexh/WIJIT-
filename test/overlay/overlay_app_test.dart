import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/overlay_entrypoint.dart';
import 'package:wijit/ui/widgets/emote_burst.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/ojo_puppet_parts.dart';
import 'package:wijit/ui/widgets/peek_composition.dart';
import 'package:wijit/ui/widgets/speech_bubble.dart';

void main() {
  Widget app(
    String pose, {
    Alignment alignment = Alignment.bottomLeft,
    Duration retract = const Duration(seconds: 10),
    Duration headStart = Duration.zero,
    VoidCallback? onAction,
    String text = 'Had some water lately?',
    String? prop,
    String? emote,
    String? reveal,
    String? revealLabel,
    String? revealEmote,
  }) => OverlayApp(
    text: text,
    actionLabel: 'In a bit',
    alignment: alignment,
    pose: pose,
    retract: retract,
    headStart: headStart,
    onAction: onAction ?? () {},
    prop: prop,
    emote: emote,
    reveal: reveal,
    revealLabel: revealLabel,
    revealEmote: revealEmote,
  );

  PeekComposition composition(WidgetTester tester) =>
      tester.widget<PeekComposition>(find.byType(PeekComposition));

  /// A part picture of the puppet OJO, by file name.
  Finder part(String name) => find.byWidgetPredicate((w) {
    if (w is! Image) return false;
    final image = w.image;
    return image is AssetImage && image.assetName.contains(name);
  });

  void phone(WidgetTester tester, {double w = 360, double h = 640}) {
    tester.view.physicalSize = Size(w, h);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> after(WidgetTester tester, int ms) =>
      tester.pump(Duration(milliseconds: ms));

  group('what it shows', () {
    testWidgets('OJO in the requested pose, with the bubble text and button', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('peek'));
      await after(tester, 800);
      expect(composition(tester).pose, OjoPose.curious);
      // The front-facing puppet, not a side-on picture: both eyes, open.
      expect(find.byType(OjoPuppet), findsOneWidget);
      expect(find.byType(Ojo), findsNothing);
      expect(part('eye_open_l'), findsOneWidget);
      expect(part('eye_open_r'), findsOneWidget);
      expect(find.text('Had some water lately?'), findsOneWidget);
      expect(find.text('In a bit'), findsOneWidget);
    });

    testWidgets('a requested prop is held; unknown props are ignored', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('talk', prop: 'cup'));
      await after(tester, 1200);
      expect(composition(tester).prop, PuppetProp.cup);
      await tester.pumpWidget(app('talk', prop: 'umbrella'));
      await after(tester, 100);
      expect(composition(tester).prop, isNull);
    });

    testWidgets('every pose of the brain maps to its own OJO', (tester) async {
      phone(tester);
      const poses = {
        'idle': OjoPose.neutral,
        'happy': OjoPose.wave,
        'peek': OjoPose.curious,
        'sleepy': OjoPose.sleep,
        'talk': OjoPose.talk,
        'shh': OjoPose.shh,
      };
      for (final MapEntry(key: name, value: pose) in poses.entries) {
        await tester.pumpWidget(app(name));
        expect(composition(tester).pose, pose, reason: name);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('an unknown pose does not crash and the bubble still shows', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('does_not_exist'));
      await after(tester, 800);
      expect(tester.takeException(), isNull);
      expect(find.text('Had some water lately?'), findsOneWidget);
    });

    testWidgets('a pose key that is not a plain name is never used as a path', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('../secret'));
      await after(tester, 800);
      final paths = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => i.image)
          .whereType<AssetImage>()
          .map((a) => a.assetName);
      expect(paths, isNotEmpty);
      expect(paths.where((p) => p.contains('secret')), isEmpty);
    });

    testWidgets('the bubble keeps the graded Container -> Row -> button', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('idle'));
      await after(tester, 800);
      final bubble = find.byType(SpeechBubble);
      final row = find.descendant(of: bubble, matching: find.byType(Row));
      expect(row, findsWidgets);
      expect(
        find.descendant(of: row.first, matching: find.byType(TextButton)),
        findsOneWidget,
      );
      final containers = find
          .descendant(of: bubble, matching: find.byType(Container))
          .evaluate()
          .map((e) => e.widget as Container);
      expect(containers.any((c) => c.child is Row), isTrue);
      expect(
        find.descendant(of: row.first, matching: find.byType(Text)),
        findsWidgets,
      );
    });

    testWidgets('OJO faces the screen and blinks while the peek is up', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('idle'));
      await after(tester, 800);
      var blinks = 0;
      var wasOpen = true;
      // The first blink comes 2.5 to 5 s after he appears and the shut eyes
      // show for about 60 ms, so look every 20 ms for 5 s more.
      for (var i = 0; i < 250; i++) {
        await after(tester, 20);
        final open = part('eye_open_l').evaluate().isNotEmpty;
        if (wasOpen && !open) blinks++;
        wasOpen = open;
      }
      expect(blinks, greaterThanOrEqualTo(1), reason: 'he blinks');
    });

    testWidgets('a talking request makes OJO move his mouth', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('talk'));
      await after(tester, 800);
      final seen = <String>{};
      for (var i = 0; i < 40; i++) {
        for (final m in ['mouth_talk', 'mouth_w', 'mouth_o']) {
          if (part(m).evaluate().isNotEmpty) seen.add(m);
        }
        await after(tester, 50);
      }
      expect(seen.length, greaterThanOrEqualTo(2));
    });

    testWidgets('the bubble is above and inward from OJO, per corner', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('idle'));
      await after(tester, 800);
      var ojo = tester.getCenter(find.byType(OjoPuppet)).dx;
      var bubble = tester.getCenter(find.byType(SpeechBubble)).dx;
      expect(ojo, lessThan(bubble));
      expect(tester.getTopLeft(find.byType(PeekComposition)).dx, 0);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app('idle', alignment: Alignment.bottomRight));
      await after(tester, 800);
      ojo = tester.getCenter(find.byType(OjoPuppet)).dx;
      bubble = tester.getCenter(find.byType(SpeechBubble)).dx;
      expect(ojo, greaterThan(bubble));
      expect(tester.getBottomRight(find.byType(PeekComposition)).dx, 360);
    });

    testWidgets('a long line fits the 272 x 204 dp window', (tester) async {
      phone(tester, w: 272, h: 204);
      await tester.pumpWidget(
        app(
          'idle',
          text:
              'Your pills are due now. Take them with a glass of water, please, then rest.',
        ),
      );
      await after(tester, 1000);
      expect(tester.takeException(), isNull);
      expect(find.text('In a bit'), findsOneWidget);
      expect(
        tester.getRect(find.byType(SpeechBubble)).top,
        greaterThanOrEqualTo(0),
      );
    });
  });

  group('timeline', () {
    testWidgets('OJO slides in first, then the bubble pops in', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('idle'));
      await tester.pump();
      expect(composition(tester).ojoIn, 0);
      expect(composition(tester).bubbleIn, 0);
      await after(tester, 300);
      expect(composition(tester).ojoIn, greaterThan(.3));
      expect(composition(tester).bubbleIn, 0, reason: 'not before 400 ms');
      await after(tester, 500); // 800 ms
      expect(composition(tester).ojoIn, closeTo(1, 1e-6));
      expect(composition(tester).bubbleIn, closeTo(1, 1e-6));
    });

    testWidgets(
      'timeout: bubble shrinks, OJO leaves, all before the deadline',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(app('idle', onAction: () => taps++));
        phone(tester);
        await after(tester, 9000);
        expect(composition(tester).ojoIn, 1, reason: 'still there at 9 s');
        expect(composition(tester).bubbleIn, 1);
        await after(tester, 400); // 9.4 s: leaving
        expect(composition(tester).bubbleIn, 0);
        expect(composition(tester).ojoIn, inExclusiveRange(0, 1));
        await after(tester, 400); // 9.8 s = deadline - 200 ms
        expect(composition(tester).ojoIn, closeTo(0, 1e-6));
        expect(taps, 0, reason: 'a timeout is native\'s to report');
      },
    );

    testWidgets('the exit follows the retract time of the request', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('peek', retract: const Duration(seconds: 8)));
      await after(tester, 7000);
      expect(composition(tester).ojoIn, 1);
      await after(tester, 900); // 7.9 s
      expect(composition(tester).ojoIn, closeTo(0, 1e-6));
    });

    testWidgets('the time already spent starting up counts toward the exit', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        app('idle', headStart: const Duration(milliseconds: 9000)),
      );
      await tester.pump();
      expect(composition(tester).ojoIn, 1);
      expect(composition(tester).bubbleIn, 1);
      await after(tester, 300); // 9.3 s: the bubble is already closing
      expect(composition(tester).bubbleIn, lessThan(1));
    });

    testWidgets('tap: hop, bubble shrinks, OJO leaves, then the action goes', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(app('idle', onAction: () => taps++));
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 100);
      expect(composition(tester).hop, isNotNull);
      expect(composition(tester).pose, OjoPose.wave, reason: 'happy reaction');
      expect(composition(tester).bubbleIn, lessThan(1));
      expect(taps, 0);
      await tester.tap(find.text('In a bit'), warnIfMissed: false);
      await after(tester, 500); // 600 ms after the tap
      expect(taps, 0, reason: 'still leaving');
      expect(composition(tester).ojoIn, closeTo(0, .2));
      await after(tester, 100); // 700 ms
      expect(taps, 1, reason: 'reported once, after the exit');
      await after(tester, 3000);
      expect(taps, 1);
    });

    testWidgets('a tap during the timeout exit is reported at once', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(app('peek', onAction: () => taps++));
      await after(tester, 9200);
      expect(composition(tester).bubbleIn, greaterThan(.6));
      await tester.tap(find.text('In a bit'));
      expect(taps, 1);
      expect(composition(tester).hop, isNull);
    });

    testWidgets('the bubble cannot be tapped until it has opened', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(app('idle', onAction: () => taps++));
      await after(tester, 50);
      await tester.tap(find.text('In a bit'), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('a second tap does not report twice', (tester) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(app('idle', onAction: () => taps++));
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 20);
      await tester.tap(find.text('In a bit'), warnIfMissed: false);
      await after(tester, 1500);
      expect(taps, 1);
    });
  });

  group('emote and reveal (spec 014)', () {
    testWidgets('the emote starts once OJO is in and plays for 1.6 s', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('happy', emote: 'heart'));
      await after(tester, 300);
      expect(composition(tester).emoteT, isNull, reason: 'OJO is not in yet');
      await after(tester, 700); // 1.0 s
      expect(composition(tester).emote, 'heart');
      expect(composition(tester).emoteT, inExclusiveRange(0, .5));
      expect(find.byType(EmoteBurst), findsOneWidget);
      await after(tester, 800); // 1.8 s
      expect(composition(tester).emoteT, inExclusiveRange(.5, 1));
      await after(tester, 1500); // 3.3 s
      expect(find.byType(EmoteBurst), findsNothing);
      expect(composition(tester).emoteT, isNull);
    });

    testWidgets('no emote requested: nothing is drawn', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('idle'));
      await after(tester, 1500);
      expect(find.byType(EmoteBurst), findsNothing);
    });

    testWidgets('the first tap reveals, the second closes as usual', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(
        app(
          'peek',
          text: 'Why did the phone go to bed?',
          reveal: 'It ran out of battery!',
          revealLabel: 'Haha',
          revealEmote: 'laugh',
          onAction: () => taps++,
        ),
      );
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 100);
      expect(find.text('It ran out of battery!'), findsOneWidget);
      expect(find.text('Why did the phone go to bed?'), findsNothing);
      expect(find.text('Haha'), findsOneWidget);
      expect(composition(tester).pose, OjoPose.wave);
      expect(composition(tester).emote, 'laugh');
      expect(composition(tester).hop, isNull, reason: 'no hop on beat one');
      expect(composition(tester).ojoIn, closeTo(1, .01));
      expect(composition(tester).bubbleIn, 1);
      await after(tester, 2000);
      expect(taps, 0, reason: 'beat one never reports the action');
      expect(composition(tester).ojoIn, closeTo(1, .01), reason: 'stays in');

      await tester.tap(find.text('Haha'));
      await after(tester, 100);
      expect(composition(tester).hop, isNotNull);
      await after(tester, 700);
      expect(taps, 1);
    });

    testWidgets('the reveal button label defaults to Haha', (tester) async {
      phone(tester);
      await tester.pumpWidget(app('peek', reveal: 'Punchline'));
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 100);
      expect(find.text('Haha'), findsOneWidget);
    });

    testWidgets('a revealed chat still leaves at its normal time', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app('peek', reveal: 'Punchline'));
      await after(tester, 1000);
      await tester.tap(find.text('In a bit'));
      await after(tester, 8200); // 9.3 s, past the timeout exit start
      expect(composition(tester).bubbleIn, lessThan(1));
      await after(tester, 700);
      expect(composition(tester).ojoIn, closeTo(0, .01));
    });

    testWidgets('reduce motion: the first tap still reveals', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      phone(tester);
      var taps = 0;
      await tester.pumpWidget(
        app('peek', reveal: 'Punchline', onAction: () => taps++),
      );
      await after(tester, 400);
      await tester.tap(find.text('In a bit'));
      await after(tester, 50);
      expect(taps, 0);
      expect(find.text('Punchline'), findsOneWidget);
      await tester.tap(find.text('Haha'));
      expect(taps, 1);
    });

    testWidgets('fromRequest reads emote, reveal, revealLabel, revealEmote', (
      tester,
    ) async {
      final overlay = OverlayApp.fromRequest(
        const {
          'text': 'Q',
          'actionLabel': 'Why?',
          'corner': 'bottomRight',
          'emote': 'star',
          'reveal': 'A',
          'revealLabel': 'Ha',
          'revealEmote': 'laugh',
        },
        headStart: Duration.zero,
        onAction: () {},
      );
      expect(overlay.emote, 'star');
      expect(overlay.reveal, 'A');
      expect(overlay.revealLabel, 'Ha');
      expect(overlay.revealEmote, 'laugh');
      expect(overlay.alignment, Alignment.bottomRight);
    });
  });

  group('reduce motion', () {
    setUp(() {});

    testWidgets('no slide or hop: resting puppet, simple fade, tap at once', (
      tester,
    ) async {
      phone(tester);
      var taps = 0;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(app('idle', onAction: () => taps++));
      await tester.pump();
      expect(composition(tester).ojoIn, 1);
      expect(composition(tester).bubbleIn, 1);
      double fade() => tester
          .widget<Opacity>(find.byKey(const ValueKey('overlay-fade')))
          .opacity;
      expect(fade(), 0);
      await after(tester, 100);
      expect(fade(), closeTo(.5, 1e-6));
      await after(tester, 200);
      expect(fade(), 1);
      expect(part('eye_open_l'), findsOneWidget, reason: 'resting, no blinks');
      await tester.tap(find.text('In a bit'));
      expect(taps, 1);
      await after(tester, 9500);
      expect(fade(), 0, reason: 'faded out before the deadline');
      expect(composition(tester).ojoIn, 1, reason: 'never slides');
    });
  });

  testWidgets('all of OJO\'s parts are decoded before the tap', (tester) async {
    phone(tester);
    await tester.pumpWidget(app('idle'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    final context = tester.element(find.byType(PeekComposition));
    final config = createLocalImageConfiguration(context);
    // The happy eyes and mouth of the tap's reaction among them.
    for (final p in puppetParts) {
      final key = await AssetImage(p.asset).obtainKey(config);
      expect(
        PaintingBinding.instance.imageCache.containsKey(key),
        isTrue,
        reason: p.file,
      );
    }
  });
}
