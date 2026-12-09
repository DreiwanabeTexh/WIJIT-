import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/widgets/emote_burst.dart';

void main() {
  Widget host(Widget child, {bool reduce = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Material(child: Center(child: child)),
    ),
  );

  double opacityOf(WidgetTester tester) => tester
      .widgetList<Opacity>(
        find.descendant(
          of: find.byType(EmoteBurst),
          matching: find.byType(Opacity),
        ),
      )
      .first
      .opacity;

  testWidgets('known names show their emoji, unknown shows nothing', (
    tester,
  ) async {
    const emoji = {'heart': '❤️', 'sparkles': '✨', 'star': '⭐', 'laugh': '😂'};
    for (final e in emoji.entries) {
      await tester.pumpWidget(host(EmoteBurst(emote: e.key, t: .5)));
      expect(find.text(e.value), findsOneWidget, reason: e.key);
    }
    await tester.pumpWidget(host(const EmoteBurst(emote: 'nope', t: .5)));
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('pops in with an overshoot, then floats up and fades out', (
    tester,
  ) async {
    Future<double> scaleAt(double t) async {
      await tester.pumpWidget(host(EmoteBurst(emote: 'heart', t: t)));
      final s = tester.widget<Transform>(
        find.byKey(const ValueKey('emote-pop')),
      );
      return s.transform.storage[0];
    }

    expect(await scaleAt(0), closeTo(0, 1e-6));
    expect(await scaleAt(.15), greaterThan(1.05), reason: 'overshoots');
    expect(await scaleAt(.5), closeTo(1, 1e-6));

    Future<double> dyAt(double t) async {
      await tester.pumpWidget(host(EmoteBurst(emote: 'heart', t: t)));
      return tester.getCenter(find.text('❤️')).dy;
    }

    final early = await dyAt(.3);
    final late = await dyAt(.9);
    expect(early - late, greaterThan(20), reason: 'floats up');

    await tester.pumpWidget(host(const EmoteBurst(emote: 'heart', t: 1)));
    expect(opacityOf(tester), 0);
    await tester.pumpWidget(host(const EmoteBurst(emote: 'heart', t: .5)));
    expect(opacityOf(tester), 1);
  });

  testWidgets('a puff of sparkle dots shows early and is gone later', (
    tester,
  ) async {
    int dots() => find
        .byWidgetPredicate((w) => w.key.toString().contains('emote-dot'))
        .evaluate()
        .length;
    await tester.pumpWidget(host(const EmoteBurst(emote: 'star', t: .15)));
    expect(dots(), inInclusiveRange(3, 4));
    await tester.pumpWidget(host(const EmoteBurst(emote: 'star', t: .8)));
    expect(dots(), 0);
  });

  testWidgets('reduce motion: it only fades, in place', (tester) async {
    Future<Offset> at(double t) async {
      await tester.pumpWidget(
        host(EmoteBurst(emote: 'heart', t: t), reduce: true),
      );
      return tester.getCenter(find.text('❤️'));
    }

    expect(await at(.3), await at(.9));
    expect(
      find.byWidgetPredicate((w) => w.key.toString().contains('emote-dot')),
      findsNothing,
    );
    await tester.pumpWidget(
      host(const EmoteBurst(emote: 'heart', t: 1), reduce: true),
    );
    expect(opacityOf(tester), 0);
  });

  testWidgets('the player runs once and a new key replays it', (tester) async {
    await tester.pumpWidget(
      host(const EmoteBurstPlayer(emote: 'heart', playKey: 1)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacityOf(tester), greaterThan(0));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(opacityOf(tester), 0);
    await tester.pumpWidget(
      host(const EmoteBurstPlayer(emote: 'heart', playKey: 2)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacityOf(tester), greaterThan(0));
    await tester.pump(const Duration(seconds: 2));
  });
}
