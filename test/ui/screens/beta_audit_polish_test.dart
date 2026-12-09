import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/installed_app.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/wj_widgets.dart';

class _MemStore implements PrefsStore {
  _MemStore(this.data);
  Map<String, Object?> data;
  @override
  Future<Map<String, Object?>> read() async => Map.of(data);
  @override
  Future<void> write(Map<String, Object?> json) async => data = Map.of(json);
}

class _RefusingAlarmScheduler extends FakeAlarmScheduler {
  _RefusingAlarmScheduler(super.clock);

  @override
  Future<void> schedule(AlarmRequest request) async {
    throw const AlarmRefused('exact_alarm_not_allowed');
  }
}

class _FixedClock implements Clock {
  _FixedClock(this.t);
  final DateTime t;
  @override
  DateTime now() => t;
}

/// `flutter test` draws every glyph with the wide "Ahem" font unless the app's
/// own fonts are loaded, which would make 360 dp overflow checks meaningless.
Future<void> loadAppFonts() async {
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

Future<void> settle(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  final clock = _FixedClock(DateTime(2026, 12, 8, 13, 52));
  late WijitData data;

  setUpAll(loadAppFonts);
  setUp(() => data = WijitData.inMemory());

  /// The beta test phone: 360 x 802 dp.
  Future<void> pumpApp(
    WidgetTester tester, {
    bool onboarded = true,
    AlarmScheduler? alarmScheduler,
  }) async {
    tester.view.physicalSize = const Size(360, 802);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await data.seedDefaultsIfFirstRun(clock.now());
    await tester.pumpWidget(
      MyApp(
        gate: FakeContextGate(const []),
        prefsStore: _MemStore({'onboarded': onboarded}),
        openData: () async => data,
        alarmScheduler: alarmScheduler ?? FakeAlarmScheduler(clock),
        installedApps: FakeInstalledApps(const [
          InstalledApp(
            packageName: 'com.example.game',
            label: 'Star Hopper',
            isGameLikely: true,
          ),
        ]),
        clock: clock,
      ),
    );
    await settle(tester);
  }

  Future<void> tapLabel(WidgetTester tester, String label) async {
    final f = find.bySemanticsLabel(label).last;
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pump();
    await tester.tap(find.text(text).first);
    await settle(tester);
  }

  /// Taps a tab in the Material [BottomNavigationBar] by its label.
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(label),
      ),
    );
    await settle(tester);
  }

  Future<void> openTab(WidgetTester tester, String nav, String sub) async {
    if (nav == 'Settings') {
      // Settings sections are drawer links.
      await tester.tap(find.byTooltip('Open menu'));
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, sub));
      await settle(tester);
      return;
    }
    await tapTab(tester, nav);
    await tapText(tester, sub);
  }

  group('settings', () {
    testWidgets('the Quiet Apps count follows toggles right after returning', (
      tester,
    ) async {
      await pumpApp(tester);
      await openTab(tester, 'Settings', 'General');
      expect(find.text('Gaming Gate on · 0 quiet apps'), findsOneWidget);
      await tapText(tester, 'Quiet Apps');
      await tapLabel(tester, 'Star Hopper quiet');
      await tester.pageBack();
      await settle(tester);
      expect(find.text('Gaming Gate on · 1 quiet app'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Permissions has no unwired notification switches', (
      tester,
    ) async {
      await pumpApp(tester);
      await openTab(tester, 'Settings', 'Permissions');
      for (final dead in [
        'Firm reminders as notifications',
        'Gentle vibration',
        'Peek chime',
        'Morning summary',
      ]) {
        expect(find.text(dead), findsNothing, reason: dead);
      }
      expect(find.text('Notifications'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('honest copy', () {
    testWidgets('the timer tab does not promise to hold nudges back', (
      tester,
    ) async {
      await pumpApp(tester);
      await openTab(tester, 'Notes', 'Timers');
      expect(find.textContaining('wait in the queue'), findsNothing);
      expect(find.textContaining('cheer you on'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a running timer does not say nudges will wait', (
      tester,
    ) async {
      await pumpApp(tester);
      await openTab(tester, 'Notes', 'Timers');
      await tapText(tester, 'Start');
      expect(find.textContaining('Nudges will wait'), findsNothing);
      expect(
        find.text('Head down, I will keep watch until the timer finishes.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('an alarm called "Alarm" is not announced as "Alarm alarm"', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Reminders');
      await tapText(tester, 'Add reminder');
      await tapText(tester, 'Alarm');
      await tapText(tester, 'Next: choose a message');
      await tapText(tester, 'Save reminder');
      expect(
        find.text('Your alarm will ring at 7:00 AM (Weekdays).'),
        findsOneWidget,
      );
      await tapText(tester, 'Back to reminders');
      await tapText(tester, 'Schedule');
      expect(find.bySemanticsLabel('Alarm alarm enabled'), findsNothing);
      expect(find.bySemanticsLabel('Alarm enabled'), findsWidgets);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets(
      'refused alarm shows the scheduling warning instead of promising a ring',
      (tester) async {
        await pumpApp(tester, alarmScheduler: _RefusingAlarmScheduler(clock));
        await tapTab(tester, 'Reminders');
        await tapText(tester, 'Add reminder');
        await tapText(tester, 'Alarm');
        await tapText(tester, 'Next: choose a message');
        await tapText(tester, 'Save reminder');
        expect(find.textContaining('Your alarm will ring'), findsNothing);
        expect(find.text('Saved, with a heads-up'), findsOneWidget);
        expect(
          find.textContaining('exact alarm permission is disabled'),
          findsWidgets,
        );
        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('360 dp layouts', () {
    testWidgets('onboarding profile text clears OJO', (tester) async {
      await pumpApp(tester, onboarded: false);
      await tapText(tester, 'Get started');
      expect(find.text('Join OJO in the corner.'), findsOneWidget);
      final text = tester.getRect(find.text('Join OJO in the corner.'));
      final ojo = tester.getRect(find.byType(OjoPuppet));
      expect(text.right, lessThan(ojo.left));
      expect(tester.takeException(), isNull);
    });

    testWidgets('home speech bubble ends left of OJO and never overflows', (
      tester,
    ) async {
      await pumpApp(tester);
      // The speech bubble's text (15 px label) plus its 14 px side padding.
      final bubbleText = find.byWidgetPredicate(
        (w) =>
            w is Text && w.style?.fontSize == 15 && w.style?.height == 20 / 15,
      );
      for (var i = 0; i < 8; i++) {
        // What can be tapped is his figure (not the empty corners of his
        // picture, which reach over the words).
        final ojo = tester.getRect(
          find
              .ancestor(
                of: find.byType(OjoPuppet).first,
                matching: find.byType(GestureDetector),
              )
              .first,
        );
        final bubbleRight = tester.getRect(bubbleText.first).right + 14;
        expect(bubbleRight, lessThanOrEqualTo(ojo.left));
        await tester.tap(
          find
              .ancestor(
                of: find.byType(OjoPuppet).first,
                matching: find.byType(GestureDetector),
              )
              .first,
        );
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'tap $i');
      }
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('the Add reminder button never covers a Schedule card button', (
      tester,
    ) async {
      await pumpApp(tester);
      // A real phone's status bar pushes the cards down.
      tester.view.padding = const FakeViewPadding(top: 36);
      tester.view.viewPadding = const FakeViewPadding(top: 36);
      await openTab(tester, 'Reminders', 'Schedule');
      final fabRect = tester.getRect(
        find.widgetWithText(FloatingActionButton, 'Add reminder'),
      );
      final adds = find.widgetWithText(WjButton, 'Add');
      expect(adds, findsNWidgets(4), reason: 'every empty card offers Add');
      for (var i = 0; i < 4; i++) {
        final r = tester.getRect(adds.at(i));
        expect(
          r.overlaps(fabRect),
          isFalse,
          reason: 'Add button #$i at $r vs FAB at $fabRect',
        );
      }
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('timer presets fit in a row, including "25m · Pomo"', (
      tester,
    ) async {
      await pumpApp(tester);
      await openTab(tester, 'Notes', 'Timers');
      expect(find.text('25m · Pomo'), findsOneWidget);
      await tapText(tester, '25m · Pomo');
      final chip = tester.getRect(
        find.ancestor(
          of: find.text('25m · Pomo'),
          matching: find.byType(WjChip),
        ),
      );
      final label = tester.getRect(find.text('25m · Pomo'));
      expect(label.left, greaterThanOrEqualTo(chip.left));
      expect(label.right, lessThanOrEqualTo(chip.right));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
