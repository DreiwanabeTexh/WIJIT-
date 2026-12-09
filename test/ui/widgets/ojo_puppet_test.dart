import 'dart:convert';
import 'dart:io';

import 'dart:math' as math;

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

/// A 1x1 picture, for props whose real art is not delivered yet.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// An asset bundle that has the prop pictures (as 1x1 dots) besides the app's
/// own assets.
class _WithProps extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => key.contains('/props/')
      ? ByteData.sublistView(_pixel)
      : rootBundle.load(key);
}

/// An asset bundle that does not have the prop pictures.
class _WithoutProps extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => key.contains('/props/')
      ? throw FlutterError('no such asset: $key')
      : rootBundle.load(key);
}

Widget hostWithArt(Widget child, {bool reduceMotion = false}) =>
    DefaultAssetBundle(
      bundle: _WithProps(),
      child: host(child, reduceMotion: reduceMotion),
    );

Future<void> settleArt(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The turn of the right arm picture (its transform's sine), degrees.
double rightArmTurn(WidgetTester tester) {
  final arm = find.ancestor(
    of: part('arm_right'),
    matching: find.byType(Transform),
  );
  final m = tester.widget<Transform>(arm.first).transform;
  return math.atan2(m.storage[1], m.storage[0]) * 180 / math.pi;
}

void main() {
  group('assets', () {
    test('the folder is bundled in pubspec.yaml', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('assets/ojo/puppet/'),
      );
    });

    test('every part of the rig is a real file', () {
      expect(puppetParts.length, 24); // 19 rig parts + 5 extra faces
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

    testWidgets('a face override shows sad or grumpy eyes with a pout', (
      tester,
    ) async {
      for (final (face, eye) in [
        (PuppetFace.sad, 'eye_sad_l'),
        (PuppetFace.grumpy, 'eye_grumpy_l'),
      ]) {
        await tester.pumpWidget(
          host(OjoPuppet(key: ValueKey(face), face: face, size: 150)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: face.name);
        expect(part(eye), findsOneWidget, reason: face.name);
        expect(part('mouth_pout'), findsOneWidget, reason: face.name);
        expect(part('eye_open_l'), findsNothing, reason: face.name);
      }
    });

    testWidgets('a grumpy face stays grumpy through a tap hop', (tester) async {
      await tester.pumpWidget(
        host(const OjoPuppet(face: PuppetFace.grumpy, bounceKey: 1)),
      );
      await tester.pumpWidget(
        host(const OjoPuppet(face: PuppetFace.grumpy, bounceKey: 2)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(part('eye_grumpy_l'), findsOneWidget);
      expect(part('eye_happy_l'), findsNothing);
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
      // The arms come out from behind the body, so their cut shoulder edges
      // hide under the torso instead of showing as a patch on his chest.
      expect(at('arm_left'), lessThan(at('torso')));
      expect(at('arm_right'), lessThan(at('torso')));
      expect(at('torso'), lessThan(at('head_blank')));
      expect(at('head_blank'), lessThan(at('eye_open_l')));
      expect(at('head_blank'), lessThan(at('mouth_w')));
    });

    testWidgets('adjust: legs turn and lift, the figure tips around his feet '
        '(spec 015)', (tester) async {
      await tester.pumpWidget(
        host(
          OjoPuppet(
            size: 150,
            adjust: (f) => f.copyWith(
              legLDeg: 20,
              legLLift: 30,
              bodyDeg: 90,
              bodyDy: -100,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      double turn(Finder of) {
        final m = tester
            .widget<Transform>(
              find.ancestor(of: of, matching: find.byType(Transform)).first,
            )
            .transform;
        return math.atan2(m.storage[1], m.storage[0]) * 180 / math.pi;
      }

      expect(turn(part('leg_left')), closeTo(20, .01));
      expect(turn(part('leg_right')), closeTo(0, .01));
      final body = tester.widget<Transform>(
        find.byKey(const Key('puppet-body')),
      );
      final m = body.transform;
      expect(
        math.atan2(m.storage[1], m.storage[0]) * 180 / math.pi,
        closeTo(90, .01),
      );
      // Turned a quarter around his feet, the head ends up to his right, near
      // the floor, raised by bodyDy.
      final box = tester.getRect(find.byType(OjoPuppet));
      final head = tester.getCenter(part('head_blank'));
      expect(head.dx, greaterThan(box.center.dx + 20));
      expect(head.dy, greaterThan(box.top + 150 * .5));
    });

    testWidgets('adjust: a lifted leg sits higher than the other', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(OjoPuppet(size: 150, adjust: (f) => f.copyWith(legRLift: 40))),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.getRect(part('leg_right')).top,
        lessThan(tester.getRect(part('leg_left')).top - 3),
      );
    });

    testWidgets('no adjust: no body turn (existing moods unchanged)', (
      tester,
    ) async {
      await tester.pumpWidget(host(const OjoPuppet(size: 150)));
      await tester.pump(const Duration(milliseconds: 50));
      final m = tester
          .widget<Transform>(find.byKey(const Key('puppet-body')))
          .transform;
      expect(m.storage[0], closeTo(1, 1e-9));
      expect(m.storage[13], closeTo(0, 1e-9));
    });

    testWidgets('holding a prop, the right arm comes in front of the body', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const OjoPuppet(size: 150, prop: PuppetProp.cup)),
      );
      await settleArt(tester);
      await tester.pump(const Duration(seconds: 1));
      final all = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => (i.image as AssetImage).assetName.split('/').last)
          .toList();
      int at(String n) => all.indexWhere((a) => a.startsWith(n));
      expect(at('arm_left'), lessThan(at('torso')));
      expect(at('torso'), lessThan(at('arm_right')));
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
      // A fixed blink schedule: a random one could blink inside the 16 ms
      // window and look like a snap.
      await tester.pumpWidget(
        host(const OjoPuppet(pose: OjoPose.shh, frameSeed: 1)),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpWidget(
        host(const OjoPuppet(pose: OjoPose.neutral, frameSeed: 1)),
      );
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

  group('props', () {
    testWidgets('the prop pictures are named under props/ and not parts', (
      tester,
    ) async {
      expect(puppetParts.length, 24); // 19 rig parts + 5 extra faces
      for (final p in PuppetProp.values) {
        expect(puppetPropArt[p]!.asset, startsWith('assets/ojo/puppet/props/'));
      }
      expect(puppetPropArt[PuppetProp.cup]!.file, 'cup.webp');
      expect(puppetPropArt[PuppetProp.phone]!.file, 'phone.webp');
    });

    test('the art is bundled and matches the manifest', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('assets/ojo/puppet/props/'),
      );
      final manifest =
          jsonDecode(
                File(
                  'assets/ojo/puppet/props/props_manifest.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      expect(manifest['scale'], puppetScale);
      final props = manifest['props']! as Map<String, Object?>;
      for (final p in PuppetProp.values) {
        final m = props[p.name]! as Map<String, Object?>;
        final art = puppetPropArt[p]!;
        expect(File(art.asset).existsSync(), isTrue, reason: art.asset);
        expect(m['file'], art.file);
        expect(m['w'], art.width);
        expect(m['h'], art.height);
        expect(m['gripLocal'], [art.gripX, art.gripY]);
      }
    });

    testWidgets('the real art is drawn from the app bundle', (tester) async {
      await tester.pumpWidget(
        host(const OjoPuppet(frameSeed: 1, prop: PuppetProp.cup)),
      );
      await settleArt(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(part('props/cup'), findsOneWidget);
      expect(rightArmTurn(tester), closeTo(puppetHoldDeg, 3));
    });

    testWidgets('a prop without bundled art is not drawn and the arm stays '
        'down', (tester) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _WithoutProps(),
          child: host(const OjoPuppet(frameSeed: 1, prop: PuppetProp.cup)),
        ),
      );
      await settleArt(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(part('props/cup'), findsNothing);
      expect(rightArmTurn(tester), closeTo(-3, 2), reason: 'rest');
    });

    testWidgets('with its art the arm comes up and the prop is drawn on top '
        'of the arm, under the head', (tester) async {
      await tester.pumpWidget(
        hostWithArt(const OjoPuppet(frameSeed: 1, prop: PuppetProp.cup)),
      );
      await settleArt(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(part('props/cup'), findsOneWidget);
      expect(rightArmTurn(tester), closeTo(puppetHoldDeg, 3));
      final all = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => (i.image as AssetImage).assetName)
          .toList();
      int at(String n) => all.indexWhere((a) => a.contains(n));
      expect(at('arm_right'), lessThan(at('props/cup')));
      expect(at('props/cup'), lessThan(at('head_blank')));
    });

    testWidgets('the grip point sits on the paw, inside the arm\'s reach', (
      tester,
    ) async {
      await tester.pumpWidget(
        hostWithArt(const OjoPuppet(frameSeed: 1, prop: PuppetProp.phone)),
      );
      await settleArt(tester);
      await tester.pump(const Duration(seconds: 1));
      final art = puppetPropArt[PuppetProp.phone]!;
      final prop = tester.getRect(part('props/phone'));
      final k = prop.width / art.width;
      final grip = prop.topLeft + Offset(art.gripX * k, art.gripY * k);
      final arm = tester.getRect(part('arm_right'));
      expect(arm.inflate(2).contains(grip), isTrue, reason: '$grip in $arm');
    });

    testWidgets('he blinks and talks while holding', (tester) async {
      await tester.pumpWidget(
        hostWithArt(const OjoPuppet(pose: OjoPose.talk, prop: PuppetProp.cup)),
      );
      await settleArt(tester);
      final seen = <String>{};
      for (var i = 0; i < 40; i++) {
        for (final m in ['mouth_talk', 'mouth_w', 'mouth_o']) {
          if (part(m).evaluate().isNotEmpty) seen.add(m);
        }
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(seen.length, greaterThan(1));
      expect(part('props/cup'), findsOneWidget);
    });

    testWidgets('taking the prop away lowers the arm', (tester) async {
      await tester.pumpWidget(
        hostWithArt(const OjoPuppet(frameSeed: 1, prop: PuppetProp.cup)),
      );
      await settleArt(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(part('props/cup'), findsOneWidget);
      await tester.pumpWidget(hostWithArt(const OjoPuppet(frameSeed: 1)));
      await tester.pump(const Duration(seconds: 1));
      expect(part('props/cup'), findsNothing);
      expect(rightArmTurn(tester), closeTo(-3, 2));
    });

    testWidgets('reduce motion: the arm is up at once and nothing ticks', (
      tester,
    ) async {
      await tester.pumpWidget(
        hostWithArt(const OjoPuppet(prop: PuppetProp.cup), reduceMotion: true),
      );
      await settleArt(tester);
      expect(part('props/cup'), findsOneWidget);
      expect(rightArmTurn(tester), closeTo(puppetHoldDeg, 1e-6));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('off stage', () {
    testWidgets('a puppet whose screen is off stage does not tick', (
      tester,
    ) async {
      Widget tree(bool on) =>
          host(TickerMode(enabled: on, child: const OjoPuppet(frameSeed: 1)));
      await tester.pumpWidget(tree(false));
      await tester.pump();
      final a = pose(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(pose(tester), a, reason: 'nothing moves while hidden');
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(tree(true));
      await tester.pump(const Duration(seconds: 2));
      expect(pose(tester), isNot(a), reason: 'he wakes up when shown again');
    });
  });
}
