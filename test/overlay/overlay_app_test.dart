import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  Finder ojoImage(String pose) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == 'assets/ojo/ojo_$pose.png',
  );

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
    final avatar = tester.getCenter(ojoImage('idle'));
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
}
