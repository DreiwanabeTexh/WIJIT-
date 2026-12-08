import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/ojo_poses.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/ojo.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: buildWjTheme(WjColors.light),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

/// Where OJO's picture is, corner to corner, so scale, lean and bob all show.
List<double> _box(WidgetTester tester) {
  final img = find.byType(Image).last; // the drop shadow draws a copy first
  final a = tester.getTopLeft(img), b = tester.getBottomRight(img);
  return [a.dx, a.dy, b.dx, b.dy].map((v) => (v * 100).round() / 100).toList();
}

/// The picture's box sampled over one second, as a motion fingerprint.
Future<List<List<double>>> _trace(
  WidgetTester tester,
  OjoPose pose, {
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    _host(Ojo(pose: pose, float: true), reduceMotion: reduceMotion),
  );
  final out = <List<double>>[];
  for (var i = 0; i < 40; i++) {
    out.add(_box(tester));
    await tester.pump(const Duration(milliseconds: 100));
  }
  return out;
}

void main() {
  group('OjoPose', () {
    test('has one pose per picture in assets/ojo', () {
      expect(OjoPose.values.map((p) => p.assetPose).toSet(), ojoPoses.toSet());
    });

    test('shh and talk map to their pictures', () {
      expect(OjoPose.shh.assetPose, 'shh');
      expect(OjoPose.shh.asset, 'assets/ojo/ojo_shh.png');
      expect(OjoPose.talk.assetPose, 'talk');
      expect(OjoPose.talk.asset, 'assets/ojo/ojo_talk.png');
    });

    test('names stored before shh and talk existed still parse', () {
      expect(OjoPose.fromName('neutral'), OjoPose.neutral);
      expect(OjoPose.fromName('wave'), OjoPose.wave);
      expect(OjoPose.fromName('curious'), OjoPose.curious);
      expect(OjoPose.fromName('sleep'), OjoPose.sleep);
      expect(OjoPose.fromName('shh'), OjoPose.shh);
      expect(OjoPose.fromName('talk'), OjoPose.talk);
      expect(OjoPose.fromName('nonsense'), OjoPose.curious);
      expect(OjoPose.fromName(null), OjoPose.curious);
    });
  });

  group('Ojo motion', () {
    testWidgets('every pose moves, and moves back to where it began', (
      tester,
    ) async {
      for (final pose in OjoPose.values) {
        final t = await _trace(tester, pose);
        expect(
          t.map((b) => b.toString()).toSet().length,
          greaterThan(3),
          reason: '${pose.name} moves',
        );
        // The loop is at most 3 s, so a second lap passes the start again.
        final start = t.first;
        expect(
          t.skip(1).any((b) => b.toString() == start.toString()),
          isTrue,
          reason: '${pose.name} loops',
        );
      }
    });

    testWidgets('each pose has its own motion', (tester) async {
      final seen = <String, OjoPose>{};
      for (final pose in OjoPose.values) {
        final key = (await _trace(tester, pose)).toString();
        expect(seen[key], isNull, reason: '${pose.name} = ${seen[key]?.name}');
        seen[key] = pose;
      }
    });

    testWidgets('motion stays small (under a quarter of OJO)', (tester) async {
      for (final pose in OjoPose.values) {
        final t = await _trace(tester, pose);
        for (final b in t) {
          expect((b[0] - t.first[0]).abs(), lessThan(30), reason: pose.name);
          expect((b[1] - t.first[1]).abs(), lessThan(30), reason: pose.name);
        }
      }
    });

    testWidgets('without float OJO stays still', (tester) async {
      await tester.pumpWidget(_host(const Ojo(pose: OjoPose.talk)));
      final before = _box(tester);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_box(tester), before);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduce motion makes every pose static and stops tickers', (
      tester,
    ) async {
      for (final pose in OjoPose.values) {
        final t = await _trace(tester, pose, reduceMotion: true);
        expect(
          t.map((b) => b.toString()).toSet().length,
          1,
          reason: '${pose.name} is static',
        );
        expect(tester.hasRunningAnimations, isFalse, reason: pose.name);
      }
    });

    testWidgets('reduce motion also skips the bounce and the zzz loop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Ojo(pose: OjoPose.sleep, zzz: true, bounceKey: 1),
          reduceMotion: true,
        ),
      );
      final before = _box(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(_box(tester), before);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a new bounceKey still plays one hop', (tester) async {
      await tester.pumpWidget(_host(const Ojo(bounceKey: 0)));
      await tester.pump(const Duration(seconds: 1));
      final rest = _box(tester);
      await tester.pumpWidget(_host(const Ojo(bounceKey: 1)));
      await tester.pump(const Duration(milliseconds: 250));
      expect(_box(tester), isNot(rest));
      await tester.pump(const Duration(seconds: 1));
      expect(_box(tester), rest);
    });

    testWidgets('changing pose swaps the picture and the loop', (tester) async {
      await tester.pumpWidget(
        _host(const Ojo(pose: OjoPose.talk, float: true)),
      );
      await tester.pumpWidget(_host(const Ojo(pose: OjoPose.shh, float: true)));
      final img = tester.widget<Image>(find.byType(Image).last);
      expect((img.image as AssetImage).assetName, 'assets/ojo/ojo_shh.png');
    });
  });
}
