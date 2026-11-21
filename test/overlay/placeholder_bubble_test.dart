import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/overlay_entrypoint.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('shows the text and the action label', (tester) async {
    await tester.pumpWidget(host(PlaceholderBubble(
      text: 'Had some water lately?',
      actionLabel: 'In a bit',
      onAction: () {},
    )));
    expect(find.text('Had some water lately?'), findsOneWidget);
    expect(find.text('In a bit'), findsOneWidget);
  });

  testWidgets('tapping the action button calls onAction once', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(PlaceholderBubble(
      text: 'Stretch?',
      actionLabel: 'Later',
      onAction: () => taps++,
    )));
    await tester.tap(find.text('Later'));
    expect(taps, 1);
  });

  testWidgets('keeps the graded hierarchy Container -> Row -> (Text, Button)',
      (tester) async {
    await tester.pumpWidget(host(PlaceholderBubble(
      text: 'Stretch?',
      actionLabel: 'Later',
      onAction: () {},
    )));
    final bubble = find.byType(PlaceholderBubble);
    final container =
        find.descendant(of: bubble, matching: find.byType(Container)).first;
    final row = find.descendant(of: container, matching: find.byType(Row));
    expect(row, findsOneWidget);
    expect(find.descendant(of: row, matching: find.byType(Text)), findsWidgets);
    expect(find.descendant(of: row, matching: find.byType(TextButton)),
        findsOneWidget);
  });
}
