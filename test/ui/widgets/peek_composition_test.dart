import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/peek_composition.dart';
import 'package:wijit/ui/widgets/speech_bubble.dart';

void main() {
  _playerTests();
  Widget host({
    bool left = true,
    double ojoIn = 1,
    double bubbleIn = 1,
    double? hop,
    VoidCallback? onAction,
    String text = 'Had some water lately?',
    OjoPose pose = OjoPose.curious,
  }) => MaterialApp(
    theme: buildWjTheme(WjColors.light),
    home: Align(
      alignment: left ? Alignment.bottomLeft : Alignment.bottomRight,
      child: PeekComposition(
        pose: pose,
        left: left,
        text: text,
        actionLabel: 'In a bit',
        onAction: onAction,
        ojoIn: ojoIn,
        bubbleIn: bubbleIn,
        hop: hop,
      ),
    ),
  );

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Rect box(WidgetTester tester, Finder f) => tester.getRect(f.first);

  testWidgets('is 272 x 204 dp, the size the native window is', (tester) async {
    phone(tester);
    await tester.pumpWidget(host());
    expect(
      tester.getSize(find.byType(PeekComposition)),
      const Size(PeekComposition.width, PeekComposition.height),
    );
    expect(PeekComposition.width, 272);
    expect(PeekComposition.height, 204);
  });

  testWidgets('shows OJO and the bubble with the graded hierarchy', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(host());
    expect(find.byType(PeekingOjo), findsOneWidget);
    expect(find.byType(SpeechBubble), findsOneWidget);
    expect(find.text('Had some water lately?'), findsOneWidget);
    final container = find
        .descendant(
          of: find.byType(SpeechBubble),
          matching: find.byType(Container),
        )
        .evaluate()
        .map((e) => e.widget)
        .whereType<Container>()
        .where((c) => c.child is Row);
    expect(container, isNotEmpty, reason: 'Container -> Row is there');
    final row = find.descendant(
      of: find.byType(SpeechBubble),
      matching: find.byType(Row),
    );
    expect(
      find.descendant(of: row.first, matching: find.byType(TextButton)),
      findsOneWidget,
    );
  });

  testWidgets('left corner: OJO is cropped by the left and bottom edges', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(host());
    final comp = box(tester, find.byType(PeekComposition));
    // His box is tilted, so look at its bottom corners (the tilt pivots on them).
    final corner = tester.getBottomLeft(find.byType(Ojo));
    expect(corner.dx, lessThan(comp.left), reason: 'cropped by the side');
    expect(corner.dy, greaterThan(comp.bottom), reason: 'cropped by the floor');
  });

  testWidgets('right corner mirrors it', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(left: false));
    final comp = box(tester, find.byType(PeekComposition));
    final corner = tester.getBottomRight(find.byType(Ojo));
    expect(corner.dx, greaterThan(comp.right));
    expect(corner.dy, greaterThan(comp.bottom));
    final bubble = box(tester, find.byType(SpeechBubble));
    expect(bubble.center.dx, lessThan(comp.center.dx + 30));
    expect(comp.right - bubble.right, 40, reason: 'inward from the corner');
  });

  testWidgets('the bubble floats above and inward from OJO', (tester) async {
    phone(tester);
    await tester.pumpWidget(host());
    final comp = box(tester, find.byType(PeekComposition));
    final bubble = box(tester, find.byType(SpeechBubble));
    expect(bubble.left - comp.left, 40);
    expect(bubble.width, 224);
    expect(comp.bottom - bubble.bottom, 112);
    expect(bubble.top, greaterThanOrEqualTo(comp.top));
  });

  testWidgets('a three line message still fits inside the window', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(
      host(
        text:
            'Your pills are due now. Take them with a glass of water, please, then rest a while.',
      ),
    );
    await tester.pump();
    final comp = box(tester, find.byType(PeekComposition));
    final bubble = box(tester, find.byType(SpeechBubble));
    expect(bubble.top, greaterThanOrEqualTo(comp.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ojoIn 0 puts OJO out of the corner, 1 puts him in place', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(host());
    final home = tester.getBottomLeft(find.byType(Ojo));
    await tester.pumpWidget(host(ojoIn: 0));
    final away = tester.getBottomLeft(find.byType(Ojo));
    expect(away.dy, greaterThan(home.dy + 60), reason: 'slid down');
    expect(away.dx, lessThan(home.dx), reason: 'and out sideways');
  });

  testWidgets('the bubble shrinks into its tail and cannot be tapped shut', (
    tester,
  ) async {
    phone(tester);
    var taps = 0;
    await tester.pumpWidget(host(onAction: () => taps++));
    final open = box(tester, find.byType(SpeechBubble));
    await tester.pumpWidget(host(bubbleIn: .3, onAction: () => taps++));
    final small = box(tester, find.byType(SpeechBubble));
    expect(small.width, lessThan(open.width * .7));
    expect(small.bottom, closeTo(open.bottom, 1), reason: 'pivot on the tail');
    await tester.tap(find.text('In a bit'), warnIfMissed: false);
    expect(taps, 0);
    await tester.pumpWidget(host(bubbleIn: 1, onAction: () => taps++));
    await tester.tap(find.text('In a bit'));
    expect(taps, 1);
  });

  testWidgets('a hop lifts OJO', (tester) async {
    phone(tester);
    await tester.pumpWidget(host());
    final still = tester.getBottomLeft(find.byType(Ojo));
    await tester.pumpWidget(host(hop: .5));
    final up = tester.getBottomLeft(find.byType(Ojo));
    expect(up.dy, lessThan(still.dy - 5));
  });
}

void _playerTests() {
  group('PeekPlayer (the Settings preview)', () {
    Widget host({bool left = true}) => MaterialApp(
      theme: buildWjTheme(WjColors.light),
      home: Align(
        alignment: Alignment.bottomLeft,
        child: PeekPlayer(
          pose: OjoPose.curious,
          left: left,
          text: 'Water time.',
          actionLabel: 'On it!',
        ),
      ),
    );

    PeekComposition comp(WidgetTester tester) =>
        tester.widget<PeekComposition>(find.byType(PeekComposition));

    testWidgets('plays the same enter as the real peek, once', (tester) async {
      await tester.pumpWidget(host());
      expect(comp(tester).ojoIn, 0);
      expect(comp(tester).bubbleIn, 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(comp(tester).ojoIn, greaterThan(.3));
      await tester.pump(const Duration(milliseconds: 600));
      expect(comp(tester).ojoIn, closeTo(1, 1e-6));
      expect(comp(tester).bubbleIn, closeTo(1, 1e-6));
      expect(tester.hasRunningAnimations, isFalse, reason: 'it settles');
    });

    testWidgets('reduce motion shows it in place at once', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(host());
      expect(comp(tester).ojoIn, 1);
      expect(comp(tester).bubbleIn, 1);
    });
  });
}
