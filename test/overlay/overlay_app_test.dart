import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/ojo_frames.dart';
import 'package:wijit/overlay/overlay_choreography.dart';
import 'package:wijit/overlay/overlay_entrypoint.dart';

void main() {
  Widget app(String pose, {Alignment alignment = Alignment.bottomLeft}) =>
      OverlayApp(
        text: 'Had some water lately?',
        actionLabel: 'In a bit',
        alignment: alignment,
        pose: pose,
        onAction: () {},
      );

  Finder ojoImage(String pose) => find.byWidgetPredicate((w) {
    if (w is! Image) return false;
    // The overlay decodes OJO at his on-screen size (a ResizeImage).
    final image = w.image is ResizeImage
        ? (w.image as ResizeImage).imageProvider
        : w.image;
    return image is AssetImage && image.assetName == 'assets/ojo/ojo_$pose.png';
  });

  testWidgets('shows OJO in the requested pose next to the bubble', (
    tester,
  ) async {
    await tester.pumpWidget(app('peek'));
    await tester.pump();
    expect(ojoImage('peek'), findsOneWidget);
    expect(find.text('Had some water lately?'), findsOneWidget);
    expect(find.text('In a bit'), findsOneWidget);
  });

  testWidgets('an unknown pose does not crash: the bubble still shows', (
    tester,
  ) async {
    await tester.pumpWidget(app('does_not_exist'));
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Had some water lately?'), findsOneWidget);
  });

  testWidgets('a pose key that is not a plain name is not loaded as a path', (
    tester,
  ) async {
    await tester.pumpWidget(app('../secret'));
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.text('Had some water lately?'), findsOneWidget);
  });

  testWidgets('the graded bubble hierarchy is untouched by the avatar', (
    tester,
  ) async {
    await tester.pumpWidget(app('idle'));
    await tester.pump();
    final bubble = find.byType(PlaceholderBubble);
    final container = find
        .descendant(of: bubble, matching: find.byType(Container))
        .first;
    final row = find.descendant(of: container, matching: find.byType(Row));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byType(TextButton)),
      findsOneWidget,
    );
  });

  testWidgets('OJO sits on the screen-edge side of the bubble', (tester) async {
    await tester.pumpWidget(app('idle', alignment: Alignment.bottomRight));
    await tester.pump();
    final avatar = tester.getCenter(find.byKey(const ValueKey('overlay-ojo')));
    final bubble = tester.getCenter(find.byType(PlaceholderBubble));
    expect(avatar.dx, greaterThan(bubble.dx));
  });

  testWidgets('a long line still fits the 340 x 132 dp overlay window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(340, 132);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OverlayApp(
        text:
            'Your pills are due now. Take them with a glass of water, please, then rest.',
        actionLabel: 'Taken',
        alignment: Alignment.bottomLeft,
        pose: 'idle',
        onAction: () {},
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('Taken'), findsOneWidget);
  });

  group('choreography', () {
    Widget stage(
      String pose, {
      Alignment alignment = Alignment.bottomLeft,
      Duration retract = const Duration(seconds: 10),
      VoidCallback? onAction,
    }) => OverlayApp(
      text: 'Had some water lately?',
      actionLabel: 'In a bit',
      alignment: alignment,
      pose: pose,
      retract: retract,
      frameSeed: 1,
      onAction: onAction ?? () {},
    );

    String frame(WidgetTester tester) {
      final img = tester.widget<Image>(
        find.byKey(const ValueKey('overlay-ojo')),
      );
      final provider = (img.image as ResizeImage).imageProvider as AssetImage;
      return provider.assetName
          .split('/')
          .last
          .replaceFirst('ojo_', '')
          .replaceAll('.png', '');
    }

    double bubbleOpacity(WidgetTester tester) => tester
        .widget<Opacity>(find.byKey(const ValueKey('overlay-bubble')))
        .opacity;
    double ojoOpacity(WidgetTester tester) => tester
        .widget<Opacity>(find.byKey(const ValueKey('overlay-ojo-fade')))
        .opacity;

    Future<void> to(WidgetTester tester, int ms, [int from = 0]) async {
      await tester.pump(Duration(milliseconds: ms - from));
    }

    testWidgets('a walker starts on walk_1 with the bubble still closed', (
      tester,
    ) async {
      await tester.pumpWidget(stage('idle'));
      await tester.pump();
      expect(frame(tester), 'walk_1');
      expect(bubbleOpacity(tester), 0);
      await to(tester, 1200);
      expect(bubbleOpacity(tester), 1);
      await to(tester, 1500, 1200);
      expect(frame(tester), anyOf('wave_1', 'wave_2'));
    });

    testWidgets('the left corner mirrors the walk, the right does not', (
      tester,
    ) async {
      bool flipped() =>
          tester
              .widget<Transform>(find.byKey(const ValueKey('overlay-ojo-flip')))
              .transform
              .entry(0, 0) <
          0;
      await tester.pumpWidget(stage('idle'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(frame(tester), startsWith('walk'));
      expect(flipped(), isTrue);
      await to(tester, 2500, 100);
      expect(frame(tester), isNot(startsWith('walk')));
      expect(flipped(), isFalse);
      await tester.pumpWidget(const SizedBox()); // a fresh peek
      await tester.pumpWidget(stage('idle', alignment: Alignment.bottomRight));
      await tester.pump(const Duration(milliseconds: 100));
      expect(frame(tester), startsWith('walk'));
      expect(flipped(), isFalse);
    });

    testWidgets('a riser keeps its own frames and opens the bubble at once', (
      tester,
    ) async {
      await tester.pumpWidget(stage('shh'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(frame(tester), 'shh');
      expect(bubbleOpacity(tester), 1);
    });

    testWidgets('tap: OJO hops, leaves, and only then is the action reported', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(stage('idle', onAction: () => taps++));
      await tester.pump(const Duration(milliseconds: 2000));
      await tester.tap(find.text('In a bit'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(frame(tester), 'happy');
      expect(taps, 0);
      await tester.tap(find.text('In a bit'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 600));
      expect(taps, 0, reason: 'still leaving');
      await tester.pump(const Duration(milliseconds: 600));
      expect(taps, 1, reason: 'reported once, after the exit');
      await tester.pump(const Duration(seconds: 3));
      expect(taps, 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('timeout: everything has left before the deadline', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(stage('idle', onAction: () => taps++));
      await tester.pump(const Duration(milliseconds: 8000));
      expect(bubbleOpacity(tester), 1, reason: 'still engaged at 8 s');
      expect(ojoOpacity(tester), 1);
      await tester.pump(const Duration(milliseconds: 1200)); // 9.2 s: leaving
      expect(bubbleOpacity(tester), lessThan(1));
      await tester.pump(const Duration(milliseconds: 400)); // 9.6 s: gone
      expect(bubbleOpacity(tester), 0);
      expect(ojoOpacity(tester), 0);
      expect(taps, 0);
      expect(tester.hasRunningAnimations, isFalse, reason: 'clock stopped');
    });

    testWidgets('the exit follows the retract time from the request', (
      tester,
    ) async {
      await tester.pumpWidget(
        stage('peek', retract: const Duration(seconds: 8)),
      );
      await tester.pump(const Duration(milliseconds: 6700));
      expect(bubbleOpacity(tester), 1);
      await tester.pump(const Duration(milliseconds: 900)); // 7.6 s
      expect(bubbleOpacity(tester), 0);
    });

    testWidgets('a tap during the timeout exit is reported at once', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(stage('peek', onAction: () => taps++));
      await tester.pump(const Duration(milliseconds: 8900));
      await tester.tap(find.text('In a bit'));
      expect(taps, 1);
    });

    testWidgets('the closed bubble cannot be tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(stage('idle', onAction: () => taps++));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('In a bit'), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('reduce motion: key frame, bubble shown, tap reports at once', (
      tester,
    ) async {
      var taps = 0;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(stage('idle', onAction: () => taps++));
      await tester.pump();
      expect(frame(tester), 'idle');
      expect(find.text('In a bit'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.tap(find.text('In a bit'));
      expect(taps, 1);
    });

    testWidgets('the walk frames are precached for the overlay', (
      tester,
    ) async {
      await tester.pumpWidget(stage('idle'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      final context = tester.element(find.byType(PlaceholderBubble));
      final config = createLocalImageConfiguration(context);
      final width = (80 * MediaQuery.devicePixelRatioOf(context)).round();
      for (final f in ['walk_1', 'walk_2', 'idle2', 'blink', 'wave_1']) {
        final key = await ResizeImage.resizeIfNeeded(
          width,
          null,
          AssetImage(assetForFrame(f)),
        ).obtainKey(config);
        expect(
          PaintingBinding.instance.imageCache.containsKey(key),
          isTrue,
          reason: f,
        );
      }
    });

    test('timings used by the app match the choreography constants', () {
      final c = OverlayChoreography(pose: 'idle');
      expect(c.exitEnd, const Duration(milliseconds: 9550));
    });
  });
}
