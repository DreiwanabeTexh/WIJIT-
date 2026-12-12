import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/speech_bubble.dart';
import 'package:wijit/ui/widgets/stage_bubble.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    theme: buildWjTheme(WjColors.light),
    home: Align(alignment: Alignment.topLeft, child: child),
  );

  group('SpeechBubble options (spec 015)', () {
    testWidgets('with a label: the graded Container -> Row -> (Text, Button)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const SpeechBubble(text: 'Hi', actionLabel: 'OK', hug: true)),
      );
      final row = find.descendant(
        of: find.byType(SpeechBubble),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(of: row.first, matching: find.byType(TextButton)),
        findsOneWidget,
      );
      expect(find.byType(BubbleTail), findsOneWidget);
    });

    testWidgets('no label: text only (a walk-by takes no taps)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const SpeechBubble(text: 'Just passing by!', hug: true)),
      );
      expect(find.byType(TextButton), findsNothing);
      expect(find.text('Just passing by!'), findsOneWidget);
      final containers = find
          .descendant(
            of: find.byType(SpeechBubble),
            matching: find.byType(Container),
          )
          .evaluate()
          .map((e) => e.widget as Container);
      expect(containers.any((c) => c.child is Row), isTrue);
    });

    testWidgets('showTail false draws no tail', (tester) async {
      await tester.pumpWidget(
        host(const SpeechBubble(text: 'Hi', showTail: false, hug: true)),
      );
      expect(find.byType(BubbleTail), findsNothing);
    });
  });

  group('StageBubble', () {
    Widget stage({
      required double anchorX,
      double y = 100,
      bool up = false,
      double open = 1,
      String text = 'Hello there',
      String? actionLabel,
      VoidCallback? onAction,
    }) => host(
      SizedBox(
        width: 360,
        height: 236,
        child: Stack(
          children: [
            StageBubble(
              anchorX: anchorX,
              y: y,
              up: up,
              open: open,
              text: text,
              actionLabel: actionLabel,
              onAction: onAction,
            ),
          ],
        ),
      ),
    );

    testWidgets('centred over the anchor, the tail tip at the point', (
      tester,
    ) async {
      await tester.pumpWidget(stage(anchorX: 180));
      final bubble = tester.getRect(find.byType(SpeechBubble));
      final tail = tester.getRect(find.byType(BubbleTail));
      expect(bubble.center.dx, closeTo(180, .5));
      expect(tail.center.dx, closeTo(180, .5));
      expect(bubble.bottom, lessThan(100));
      expect(bubble.bottom, greaterThan(85));
    });

    testWidgets('kept inside the window; the tail still points at OJO', (
      tester,
    ) async {
      await tester.pumpWidget(stage(anchorX: 340));
      final bubble = tester.getRect(find.byType(SpeechBubble));
      final tail = tester.getRect(find.byType(BubbleTail));
      expect(bubble.right, lessThanOrEqualTo(352));
      expect(tail.center.dx, greaterThan(bubble.center.dx));
      expect(tail.right, lessThanOrEqualTo(bubble.right));
      await tester.pumpWidget(stage(anchorX: 10));
      final b2 = tester.getRect(find.byType(SpeechBubble));
      expect(b2.left, greaterThanOrEqualTo(8));
    });

    testWidgets('up: the bubble hangs below the point, tail on top', (
      tester,
    ) async {
      await tester.pumpWidget(stage(anchorX: 200, y: 60, up: true));
      final bubble = tester.getRect(find.byType(SpeechBubble));
      final tail = tester.getRect(find.byType(BubbleTail));
      expect(bubble.top, greaterThan(60));
      expect(bubble.top, lessThan(75));
      expect(tail.center.dy, lessThan(bubble.top + 1));
    });

    testWidgets('closed: invisible and not tappable', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        stage(anchorX: 180, open: 0, actionLabel: 'OK', onAction: () => taps++),
      );
      await tester.tap(find.text('OK'), warnIfMissed: false);
      expect(taps, 0);
      await tester.pumpWidget(
        stage(anchorX: 180, open: 1, actionLabel: 'OK', onAction: () => taps++),
      );
      await tester.tap(find.text('OK'));
      expect(taps, 1);
    });
  });
}
