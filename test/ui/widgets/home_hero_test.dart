import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/widgets/emote_burst.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/ojo_puppet_motion.dart';

class _MemStore implements PrefsStore {
  _MemStore(this.data);
  Map<String, Object?> data;
  @override
  Future<Map<String, Object?>> read() async => Map.of(data);
  @override
  Future<void> write(Map<String, Object?> json) async => data = Map.of(json);
}

class _FixedClock implements Clock {
  _FixedClock(this.t);
  final DateTime t;
  @override
  DateTime now() => t;
}

/// Without the app's own fonts every glyph is the wide "Ahem" test font, which
/// would make the 360 dp fit checks meaningless.
Future<void> _loadAppFonts() async {
  const families = {
    'Concert One': ['ConcertOne-Regular.ttf'],
    'Sinar Grotesk': [
      'SinarGroteskCondensed-Light.otf',
      'SinarGroteskCondensed-Regular.otf',
      'SinarGroteskCondensed-Medium.otf',
      'SinarGroteskCondensed-MediumItalic.otf',
      'SinarGroteskCondensed-SemiBold.otf',
      'SinarGroteskCondensed-SemiBoldItalic.otf',
    ],
    'Barlow Semi Condensed': [
      'BarlowSemiCondensed-Light.ttf',
      'BarlowSemiCondensed-Regular.ttf',
      'BarlowSemiCondensed-Medium.ttf',
      'BarlowSemiCondensed-SemiBold.ttf',
    ],
  };
  for (final MapEntry(key: family, value: files) in families.entries) {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('assets/fonts/$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

Future<void> _settle(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late WijitData data;

  setUpAll(_loadAppFonts);
  setUp(() => data = WijitData.inMemory());

  Future<void> pumpHome(
    WidgetTester tester,
    DateTime now, {
    double width = 360,
    String? name,
    bool queued = false,
    bool dark = false,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 802);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await data.seedDefaultsIfFirstRun(now);
    if (queued) {
      await data.deferredQueue.enqueue(
        DeferredNudgeDraft(
          reminderId: 1,
          title: 'Drink water',
          reason: SuppressionReason.game,
          queuedAt: now.subtract(const Duration(minutes: 5)),
        ),
      );
    }
    final clock = _FixedClock(now);
    await tester.pumpWidget(
      MyApp(
        gate: FakeContextGate(const []),
        prefsStore: _MemStore({
          'onboarded': true,
          'dark': dark,
          'profileName': ?name,
        }),
        openData: () async => data,
        alarmScheduler: FakeAlarmScheduler(clock),
        installedApps: FakeInstalledApps(const []),
        clock: clock,
      ),
    );
    await _settle(tester);
  }

  /// The big OJO in the Home hero.
  Finder heroOjo() => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == 'Tap OJO',
    ),
    matching: find.byType(OjoPuppet),
  );

  OjoPose heroPose(WidgetTester tester) =>
      tester.widget<OjoPuppet>(heroOjo().first).pose;

  group('hero pose follows the time of day', () {
    for (final (hour, pose) in [
      (8, OjoPose.wave),
      (14, OjoPose.talk),
      (19, OjoPose.sleep),
      (23, OjoPose.sleep),
    ]) {
      testWidgets('$hour:00 is ${pose.name}', (tester) async {
        await pumpHome(tester, DateTime(2026, 12, 8, hour, 5));
        expect(heroPose(tester), pose);
      });
    }

    testWidgets('tapping OJO cycles through reactions, shh and talk included', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      final seen = <OjoPose>{};
      for (var i = 0; i < 6; i++) {
        await tester.tap(heroOjo().first);
        await _settle(tester, 4);
        seen.add(heroPose(tester));
      }
      expect(seen, containsAll([OjoPose.talk, OjoPose.shh]));
    });
  });

  group('hero puppet', () {
    testWidgets('does not tick while another tab is showing', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      expect(
        TickerMode.valuesOf(tester.element(heroOjo().first)).enabled,
        isTrue,
      );
      await tester.tap(find.text('Reminders'));
      await _settle(tester, 4);
      expect(
        TickerMode.valuesOf(
          tester.element(find.byType(OjoPuppet, skipOffstage: false).first),
        ).enabled,
        isFalse,
        reason: 'hidden tab',
      );
      await tester.tap(find.text('Home'));
      await _settle(tester, 4);
      expect(
        TickerMode.valuesOf(tester.element(heroOjo().first)).enabled,
        isTrue,
      );
    });

    testWidgets('the big OJO is the front-facing puppet, not a flat picture', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 8, 5));
      expect(heroOjo(), findsOneWidget);
      final tapTarget = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Tap OJO',
      );
      expect(
        find.descendant(of: tapTarget, matching: find.byType(Ojo)),
        findsNothing,
      );
    });

    testWidgets('the evening puppet is sleepy and floats little zs', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 21, 5));
      final p = tester.widget<OjoPuppet>(heroOjo().first);
      expect(p.pose, OjoPose.sleep);
      expect(p.zzz, isTrue);
    });

    testWidgets('a tap makes OJO hop and smile', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      final before = tester.widget<OjoPuppet>(heroOjo().first).bounceKey;
      await tester.tap(heroOjo().first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 280));
      expect(
        tester.widget<OjoPuppet>(heroOjo().first).bounceKey,
        isNot(before),
      );
      final happyEye = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.contains('eye_happy_l'),
      );
      expect(happyEye, findsOneWidget);
    });
  });

  group('emotes on tap reactions', () {
    Finder burst() => find.byType(EmoteBurst);

    testWidgets('Boop pops sparkles, Andito pops a heart, the rest none', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      expect(burst(), findsNothing, reason: 'nothing before a tap');
      final expected = {1: 'sparkles', 5: 'heart'};
      for (var tap = 1; tap <= 6; tap++) {
        await tester.tap(heroOjo().first);
        await tester.pump(const Duration(milliseconds: 400));
        final emote = expected[tap];
        if (emote == null) {
          expect(burst(), findsNothing, reason: 'tap $tap');
        } else {
          expect(burst(), findsOneWidget, reason: 'tap $tap');
          expect(tester.widget<EmoteBurst>(burst()).emote, emote);
        }
        await _settle(tester, 20);
      }
    });

    testWidgets('a grumpy poke has no emote', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      for (var i = 0; i < 5; i++) {
        await tester.tap(heroOjo().first);
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(find.textContaining('Hindi ako stress ball'), findsOneWidget);
      expect(burst(), findsNothing);
      await _settle(tester, 40);
    });

    testWidgets('the burst plays out and goes', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      await tester.tap(heroOjo().first);
      await tester.pump(const Duration(milliseconds: 400));
      final opacity = tester
          .widgetList<Opacity>(
            find.descendant(of: burst(), matching: find.byType(Opacity)),
          )
          .first;
      expect(opacity.opacity, greaterThan(0));
      await _settle(tester, 20);
      final after = tester
          .widgetList<Opacity>(
            find.descendant(of: burst(), matching: find.byType(Opacity)),
          )
          .first;
      expect(after.opacity, 0);
    });
  });

  group('poking OJO', () {
    testWidgets('five quick pokes make him grumpy for a moment', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      for (var i = 0; i < 5; i++) {
        await tester.tap(heroOjo().first);
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(tester.widget<OjoPuppet>(heroOjo().first).face, PuppetFace.grumpy);
      expect(find.textContaining('Hindi ako stress ball'), findsOneWidget);
      await _settle(tester, 40);
      expect(tester.widget<OjoPuppet>(heroOjo().first).face, isNull);
    });

    testWidgets('slow taps never make him grumpy', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      for (var i = 0; i < 8; i++) {
        await tester.tap(heroOjo().first);
        await _settle(tester, 4);
        expect(tester.widget<OjoPuppet>(heroOjo().first).face, isNull);
      }
    });
  });

  /// What OJO can be tapped on: his figure, not the empty corners of his
  /// picture.
  Finder tapTarget() => find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == 'Tap OJO',
  );

  group('hero layout', () {
    for (final width in [320.0, 360.0, 412.0]) {
      for (final scale in [1.0, 1.3]) {
        for (final dark in [false, true]) {
          testWidgets(
            '${width.toInt()} dp, text x$scale, ${dark ? 'dark' : 'light'}: '
            'fits, bubble and OJO do not overlap',
            (tester) async {
              // Longest greeting and a long name, in the busiest part of the day.
              await pumpHome(
                tester,
                DateTime(2026, 12, 8, 8, 5),
                width: width,
                name: 'Alexandria',
                textScale: scale,
                dark: dark,
              );
              expect(tester.takeException(), isNull);
              final bubble = find
                  .ancestor(
                    of: find.textContaining('Fresh start'),
                    matching: find.byType(Container),
                  )
                  .first;
              final title = find.textContaining('Good morning');
              final card = tester.getRect(
                find
                    .ancestor(of: title, matching: find.byType(DecoratedBox))
                    .first,
              );
              final ojo = tester.getRect(tapTarget().first);
              final b = tester.getRect(bubble);
              expect(
                b.right,
                lessThanOrEqualTo(ojo.left + 8),
                reason: 'bubble vs OJO',
              );
              expect(b.left, greaterThanOrEqualTo(card.left));
              expect(
                tester.getRect(title).right,
                lessThanOrEqualTo(ojo.left + 8),
              );
              expect(
                card.height,
                lessThan(scale > 1 ? 340 : 240),
                reason: 'no giant empty block',
              );
            },
          );
        }
      }
    }

    testWidgets('OJO is big: at least 200 dp tall at 360 dp', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      expect(tester.getSize(heroOjo().first).height, greaterThanOrEqualTo(200));
    });

    testWidgets('the card keeps about the same height across moods and taps', (
      tester,
    ) async {
      double cardHeight() => tester
          .getSize(
            find
                .ancestor(
                  of: tapTarget().first,
                  matching: find.byType(DecoratedBox),
                )
                .first,
          )
          .height;
      await pumpHome(tester, DateTime(2026, 12, 8, 20, 5), name: 'Sam');
      final evening = cardHeight();
      expect(evening, inInclusiveRange(176, 200), reason: 'one-line greeting');
      for (var i = 0; i < 6; i++) {
        await tester.tap(tapTarget().first);
        await _settle(tester, 6);
        expect(cardHeight(), inInclusiveRange(176, 215), reason: 'tap $i');
      }
    });

    testWidgets('only his figure is the tap target', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      final target = tester.getRect(tapTarget().first);
      final puppet = tester.getRect(heroOjo().first);
      expect(target.width, lessThan(puppet.width * .75));
      expect(target.height, puppet.height);
      expect(target.center.dx, closeTo(puppet.center.dx, 1));
    });

    testWidgets('OJO peeks in: cropped by the card\'s bottom edge', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      final ojo = tester.getRect(heroOjo().first);
      final card = tester.getRect(
        find
            .ancestor(
              of: find.text('Afternoon!'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(ojo.bottom, greaterThan(card.bottom - 1));
      expect(ojo.right, greaterThanOrEqualTo(card.right - 1));
    });

    testWidgets('the hero uses at most one glow', (tester) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5));
      final blobs = find.descendant(
        of: find.ancestor(
          of: find.text('Afternoon!'),
          matching: find.byType(Container),
        ),
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'Blob',
        ),
      );
      expect(blobs.evaluate().length, lessThanOrEqualTo(1));
    });
  });

  group('queue card', () {
    testWidgets('a waiting nudge shows OJO asking for quiet (shh)', (
      tester,
    ) async {
      await pumpHome(tester, DateTime(2026, 12, 8, 14, 5), queued: true);
      expect(find.textContaining('waited quietly'), findsOneWidget);
      final card = find.ancestor(
        of: find.textContaining('waited quietly'),
        matching: find.byType(Container),
      );
      final shh = find.descendant(
        of: card.last,
        matching: find.byWidgetPredicate(
          (w) => w is Ojo && w.pose == OjoPose.shh,
        ),
      );
      expect(shh, findsOneWidget);
    });
  });
}
