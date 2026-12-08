import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/ojo_puppet_motion.dart';
import 'package:wijit/ui/widgets/ojo_puppet_parts.dart';

Widget host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: Center(child: child)),
  ),
);

/// The part pictures on screen whose file name contains [name].
Finder part(String name) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName.contains(name),
);

/// Every transform in the puppet, as numbers, to tell if anything moved.
List<List<double>> pose(WidgetTester tester) => [
  for (final t in tester.widgetList<Transform>(
    find.descendant(
      of: find.byType(OjoPuppet),
      matching: find.byType(Transform),
    ),
  ))
    t.transform.storage.toList(),
];

void main() {
  group('assets', () {
    test('the folder is bundled in pubspec.yaml', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('assets/ojo/puppet/'),
      );
    });

    test('every part of the rig is a real file', () {
      expect(puppetParts.length, 19);
      for (final p in puppetParts) {
        expect(File(p.asset).existsSync(), isTrue, reason: p.asset);
      }
    });

    testWidgets('every part loads from the app bundle', (tester) async {
      for (final p in puppetParts) {
        final data = await rootBundle.load(p.asset);
        expect(data.lengthInBytes, greaterThan(100), reason: p.asset);
      }
    });
  });

  group('drawing', () {
    testWidgets('every mood builds with its own face and no errors', (
      tester,
    ) async {
      for (final p in OjoPose.values) {
        await tester.pumpWidget(
          host(OjoPuppet(key: ValueKey(p), pose: p, size: 150)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: p.name);
        expect(find.byType(OjoPuppet), findsOneWidget);
        expect(
          part(switch (p) {
            OjoPose.wave => 'eye_happy_l',
            OjoPose.sleep => 'eye_sleepy_l',
            _ => 'eye_open_l',
          }),
          findsOneWidget,
          reason: p.name,
        );
      }
    });

    testWidgets('is a square box of the asked size with a label', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const OjoPuppet(pose: OjoPose.talk, size: 150)),
      );
      expect(tester.getSize(find.byType(OjoPuppet)), const Size(150, 150));
      expect(find.bySemanticsLabel('OJO, talking pose'), findsOneWidget);
    });

    testWidgets('the body is drawn behind the head, the face on top', (
      tester,
    ) async {
      await tester.pumpWidget(host(const OjoPuppet(size: 150)));
      final all = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => (i.image as AssetImage).assetName.split('/').last)
          .toList();
      int at(String n) => all.indexWhere((a) => a.startsWith(n));
      expect(at('leg_left'), lessThan(at('torso')));
      expect(at('torso'), lessThan(at('arm_left')));
      expect(at('arm_right'), lessThan(at('head_blank')));
      expect(at('head_blank'), lessThan(at('eye_open_l')));
      expect(at('head_blank'), lessThan(at('mouth_w')));
    });

    testWidgets('sleep shows the little z\'s when asked', (tester) async {
      await tester.pumpWidget(
        host(const OjoPuppet(pose: OjoPose.sleep, zzz: true)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('z'), findsNWidgets(3));
      await tester.pumpWidget(host(const OjoPuppet(pose: OjoPose.sleep)));
      expect(find.text('z'), findsNothing);
    });
  });

  group('motion', () {
    testWidgets('it moves with time (breathing, antenna, head)', (
      tester,
    ) async {
      await tester.pumpWidget(host(const OjoPuppet(frameSeed: 1)));
      await tester.pump();
      final a = pose(tester);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(pose(tester), isNot(a));
    });

    testWidgets('blinks on the seeded schedule: eyes shut, then open again', (
      tester,
    ) async {
      // Find where seed 4's first blink is, then watch the widget do it.
      var blink = 0;
      for (var t = 0; t < 6000; t += 4) {
        if (puppetEyeOpenness(Duration(milliseconds: t), seed: 4) < .05) {
          blink = t;
          break;
        }
      }
      expect(blink, greaterThan(2400));
      await tester.pumpWidget(host(const OjoPuppet(frameSeed: 4)));
      await tester.pump();
      expect(part('eye_open_l'), findsOneWidget);
      expect(part('eye_closed_l'), findsNothing);
      await tester.pump(Duration(milliseconds: blink));
      expect(part('eye_closed_l'), findsOneWidget);
      expect(part('eye_closed_r'), findsOneWidget);
      expect(part('eye_open_l'), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      expect(part('eye_open_l'), findsOneWidget);
    });

    testWidgets('talk alternates the mouth pictures', (tester) async {
      await tester.pumpWidget(host(const OjoPuppet(pose: OjoPose.talk)));
      await tester.pump();
      final seen = <String>{};
      for (var i = 0; i < 40; i++) {
        for (final m in ['mouth_talk', 'mouth_w', 'mouth_o']) {
          if (part(m).evaluate().isNotEmpty) seen.add(m);
        }
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(seen, {'mouth_talk', 'mouth_w', 'mouth_o'});
    });

    testWidgets('a tap key plays a happy hop, then OJO calms down', (
      tester,
    ) async {
      await tester.pumpWidget(host(const OjoPuppet(bounceKey: 0)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(part('eye_open_l'), findsOneWidget, reason: 'no hop on mount');
      double hopDy() => tester
          .widget<Transform>(find.byKey(const Key('puppet-hop')))
          .transform
          .getTranslation()
          .y;
      expect(hopDy(), 0);

      await tester.pumpWidget(host(const OjoPuppet(bounceKey: 1)));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 280));
      expect(hopDy(), lessThan(-1), reason: 'in the air');
      expect(part('eye_happy_l'), findsOneWidget);
      expect(part('mouth_happy'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1600));
      expect(hopDy(), 0);
      expect(part('eye_happy_l'), findsNothing);
      expect(part('eye_open_l'), findsOneWidget);
    });

    testWidgets('a new mood fades in, it does not snap', (tester) async {
      await tester.pumpWidget(host(const OjoPuppet(pose: OjoPose.shh)));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpWidget(host(const OjoPuppet(pose: OjoPose.neutral)));
      await tester.pump(const Duration(milliseconds: 1));
      final a = pose(tester);
      await tester.pump(const Duration(milliseconds: 16));
      final b = pose(tester);
      var biggest = 0.0;
      for (var i = 0; i < a.length && i < b.length; i++) {
        for (var j = 0; j < 16; j++) {
          final d = (a[i][j] - b[i][j]).abs();
          biggest = d > biggest ? d : biggest;
        }
      }
      expect(biggest, lessThan(.2), reason: 'one frame moves a little');
    });
  });

  group('reduce motion', () {
    testWidgets('nothing ticks and the picture never changes', (tester) async {
      await tester.pumpWidget(
        host(
          const OjoPuppet(pose: OjoPose.wave, frameSeed: 4),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
      final a = pose(tester);
      await tester.pump(const Duration(seconds: 6));
      expect(pose(tester), a);
      expect(part('eye_happy_l'), findsOneWidget, reason: 'the mood\'s face');
      expect(part('eye_closed_l'), findsNothing, reason: 'no blinks');
    });

    testWidgets('a tap key does not hop', (tester) async {
      await tester.pumpWidget(
        host(const OjoPuppet(bounceKey: 0), reduceMotion: true),
      );
      await tester.pumpWidget(
        host(const OjoPuppet(bounceKey: 1), reduceMotion: true),
      );
      await tester.pump(const Duration(milliseconds: 280));
      expect(tester.hasRunningAnimations, isFalse);
      expect(part('eye_happy_l'), findsNothing);
    });
  });
}
