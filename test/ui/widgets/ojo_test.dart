import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/overlay/ojo_frames.dart';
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

  frameTests();
}

/// Name of the frame OJO's picture shows right now ("idle2", "blink", ...).
String _frame(WidgetTester tester) {
  final img = tester.widget<Image>(find.byType(Image).last);
  final path = (img.image as AssetImage).assetName;
  return path.split('/').last.replaceFirst('ojo_', '').replaceAll('.png', '');
}

/// The frames shown every [step] for [total], starting from a fresh widget.
Future<List<String>> _frames(
  WidgetTester tester,
  OjoPose pose, {
  Duration total = const Duration(seconds: 12),
  Duration step = const Duration(milliseconds: 20),
  int seed = 4,
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(const SizedBox()); // a fresh OJO every run
  await tester.pumpWidget(
    _host(
      Ojo(pose: pose, float: true, frameSeed: seed),
      reduceMotion: reduceMotion,
    ),
  );
  final out = <String>[];
  for (var t = Duration.zero; t < total; t += step) {
    out.add(_frame(tester));
    await tester.pump(step);
  }
  return out;
}

void frameTests() {
  group('Ojo frame animation', () {
    testWidgets('idle blinks: idle2 -> blink -> idle2, a blink lasts ~120 ms', (
      tester,
    ) async {
      final f = await _frames(tester, OjoPose.neutral);
      expect(f.first, 'idle2');
      expect(f.toSet(), {'idle2', 'blink'});
      final blink = f.where((n) => n == 'blink').length * 20;
      expect(
        blink,
        inInclusiveRange(240, 480),
        reason: '2 to 4 blinks of ~120',
      );
    });

    testWidgets('same seed, same blinks; another seed, other blinks', (
      tester,
    ) async {
      final a = await _frames(tester, OjoPose.neutral, seed: 1);
      final b = await _frames(tester, OjoPose.neutral, seed: 1);
      final c = await _frames(tester, OjoPose.neutral, seed: 2);
      expect(a, b);
      expect(a, isNot(c));
    });

    testWidgets('wave alternates wave_1 / wave_2, then rests on happy', (
      tester,
    ) async {
      final f = await _frames(
        tester,
        OjoPose.wave,
        total: const Duration(seconds: 3),
      );
      expect(f.toSet(), {'happy', 'wave_1', 'wave_2'});
      expect(f.last, 'happy');
    });

    testWidgets('curious peeks and blinks', (tester) async {
      final f = await _frames(tester, OjoPose.curious);
      expect(f.toSet(), {'peek', 'peek_blink'});
    });

    testWidgets('sleep cycles sleepy -> sleepy2 -> sleepy3', (tester) async {
      final f = await _frames(
        tester,
        OjoPose.sleep,
        total: const Duration(seconds: 10),
        step: const Duration(milliseconds: 100),
      );
      expect(f.toSet(), {'sleepy', 'sleepy2', 'sleepy3'});
    });

    testWidgets('talk speaks in bursts of talk / idle2', (tester) async {
      final f = await _frames(
        tester,
        OjoPose.talk,
        total: const Duration(seconds: 4),
      );
      expect(f.toSet(), {'talk', 'idle2'});
    });

    testWidgets('shh holds shh', (tester) async {
      final f = await _frames(tester, OjoPose.shh);
      expect(f.toSet(), {'shh'});
    });

    testWidgets('reduce motion shows the still key frame, nothing ticks', (
      tester,
    ) async {
      for (final pose in OjoPose.values) {
        final f = await _frames(
          tester,
          pose,
          total: const Duration(seconds: 6),
          step: const Duration(milliseconds: 100),
          reduceMotion: true,
        );
        expect(f.toSet(), {pose.assetPose}, reason: pose.name);
        expect(tester.hasRunningAnimations, isFalse, reason: pose.name);
      }
    });

    testWidgets('without float OJO shows his key frame and does not tick', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const Ojo(pose: OjoPose.neutral)));
      await tester.pump(const Duration(seconds: 8));
      expect(_frame(tester), 'idle');
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a new pose restarts the schedule on the new key frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const Ojo(pose: OjoPose.sleep, float: true, frameSeed: 1)),
      );
      await tester.pump(const Duration(milliseconds: 3500));
      expect(_frame(tester), 'sleepy2');
      await tester.pumpWidget(
        _host(const Ojo(pose: OjoPose.shh, float: true, frameSeed: 1)),
      );
      expect(_frame(tester), 'shh');
    });

    testWidgets('the frames of the current pose are precached', (tester) async {
      await tester.pumpWidget(
        _host(const Ojo(pose: OjoPose.neutral, float: true, frameSeed: 1)),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      final config = createLocalImageConfiguration(
        tester.element(find.byType(Ojo)),
      );
      for (final frame in ojoFramesOf('idle')) {
        final key = await AssetImage(assetForFrame(frame)).obtainKey(config);
        expect(
          PaintingBinding.instance.imageCache.containsKey(key),
          isTrue,
          reason: frame,
        );
      }
    });

    testWidgets('the picture is gapless so swaps never flicker', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const Ojo(pose: OjoPose.neutral, float: true, frameSeed: 1)),
      );
      expect(
        tester.widget<Image>(find.byType(Image).last).gaplessPlayback,
        isTrue,
      );
    });

    testWidgets('sleep keeps the zzz on its own frame, not over drawn ones', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Ojo(pose: OjoPose.sleep, float: true, zzz: true, frameSeed: 1),
        ),
      );
      expect(find.text('z'), findsWidgets);
      await tester.pump(
        const Duration(milliseconds: 3500),
      ); // sleepy2: z's baked in
      expect(find.text('z'), findsNothing);
    });
  });
}
