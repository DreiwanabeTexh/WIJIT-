import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/installed_app.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/quick_reminder_bar.dart';
import 'package:wijit/ui/screens/settings_screen.dart';
import 'package:wijit/ui/widgets/ojo_puppet.dart';
import 'package:wijit/ui/widgets/ojo_puppet_motion.dart';
import 'package:wijit/ui/widgets/peek_composition.dart';

class MemStore implements PrefsStore {
  MemStore([Map<String, Object?>? data]) : data = data ?? {};
  Map<String, Object?> data;
  @override
  Future<Map<String, Object?>> read() async => Map.of(data);
  @override
  Future<void> write(Map<String, Object?> json) async => data = Map.of(json);
}

class _FailingBackgroundGate extends FakeContextGate {
  _FailingBackgroundGate() : super(const []);
  @override
  Future<void> startBackground() async =>
      throw PlatformException(code: 'service_failed');
}

class _FixedClock implements Clock {
  _FixedClock(this.t);
  final DateTime t;
  @override
  DateTime now() => t;
}

/// Pumps frames without waiting for OJO's endless float animation to settle.
Future<void> settle(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeContextGate gate;
  late FakeAlarmScheduler alarms;
  late WijitData data;
  final clock = _FixedClock(DateTime(2026, 12, 8, 13, 52));

  setUp(() {
    gate = FakeContextGate(const []);
    alarms = FakeAlarmScheduler(clock);
    data = WijitData.inMemory();
  });

  Future<MemStore> pumpApp(
    WidgetTester tester, {
    bool onboarded = true,
    FakeContextGate? withGate,
    Map<String, Object?>? prefs,
  }) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = MemStore({'onboarded': onboarded, ...?prefs});
    await data.seedDefaultsIfFirstRun(clock.now());
    await tester.pumpWidget(
      MyApp(
        gate: withGate ?? gate,
        prefsStore: store,
        openData: () async => data,
        alarmScheduler: alarms,
        installedApps: FakeInstalledApps(const [
          InstalledApp(
            packageName: 'com.example.game',
            label: 'Star Hopper',
            isGameLikely: true,
          ),
          InstalledApp(
            packageName: 'com.example.notes',
            label: 'Jotter',
            isGameLikely: false,
          ),
        ]),
        clock: clock,
      ),
    );
    await settle(tester);
    return store;
  }

  Future<void> finish(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 4));

  Future<void> tapLabel(WidgetTester tester, String label) async {
    final f = find.bySemanticsLabel(label).last;
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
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

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pump();
    await tester.tap(find.text(text).first);
    await settle(tester);
  }

  testWidgets(
    'keeps the graded hierarchy MyApp -> MaterialApp -> MyHomePage -> Scaffold',
    (tester) async {
      await pumpApp(tester);
      final material = find.descendant(
        of: find.byType(MyApp),
        matching: find.byType(MaterialApp),
      );
      final home = find.descendant(
        of: material,
        matching: find.byType(MyHomePage),
      );
      expect(material, findsOneWidget);
      expect(home, findsOneWidget);
      expect(
        find.descendant(of: home, matching: find.byType(Scaffold)),
        findsWidgets,
      );
      await finish(tester);
    },
  );

  testWidgets(
    'quick-reminder bar keeps Container -> Row -> Columns -> (Icon, Container -> Text)',
    (tester) async {
      await pumpApp(tester);
      final bar = find.byType(QuickReminderBar);
      await tester.ensureVisible(bar);
      final row = find.descendant(
        of: find.descendant(of: bar, matching: find.byType(Container)).first,
        matching: find.byType(Row),
      );
      final column = find.descendant(
        of: row.first,
        matching: find.byType(Column),
      );
      expect(column, findsWidgets);
      expect(
        find.descendant(of: column.first, matching: find.byType(Icon)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.descendant(
            of: column.first,
            matching: find.byType(Container),
          ),
          matching: find.byType(Text),
        ),
        findsWidgets,
      );
      await finish(tester);
    },
  );

  testWidgets(
    'first run walks through onboarding without requesting anything by itself',
    (tester) async {
      final store = await pumpApp(tester, onboarded: false);
      expect(find.text('Get started'), findsOneWidget);
      await tapText(tester, 'Get started');
      await tapText(tester, 'Continue as guest');
      await tapText(tester, 'Nice to meet you, OJO');
      await tapText(tester, 'Continue with 4');
      expect(find.text('Can I peek in?'), findsOneWidget);
      await tapText(tester, 'Not now');
      expect(find.text("Can I tell when you're gaming?"), findsOneWidget);
      await tapText(tester, 'Not now');
      await tapText(tester, 'Sounds good');
      await tapText(tester, "Let's go");
      expect(find.text('Today'), findsOneWidget);
      expect(gate.overlayPermissionRequests, 0);
      expect(gate.usageAccessRequests, 0);
      await finish(tester);
      expect(store.data['onboarded'], isTrue);
    },
  );

  Future<void> walkToReady(WidgetTester tester) async {
    await tapText(tester, 'Get started');
    await tapText(tester, 'Continue as guest');
    await tapText(tester, 'Nice to meet you, OJO');
    await tapText(tester, 'Continue with 4');
    await tapText(tester, 'Next'); // peeking already allowed
    await tapText(tester, 'Not now');
    await tapText(tester, 'Sounds good');
  }

  testWidgets(
    'with peeking allowed, the last step offers "Keep OJO running" (on) and starts it',
    (tester) async {
      gate.hasOverlay = true;
      await pumpApp(tester, onboarded: false);
      await walkToReady(tester);
      expect(find.text('Keep OJO running'), findsOneWidget);
      expect(gate.backgroundRunning, isFalse);
      await tapText(tester, "Let's go");
      expect(gate.backgroundRunning, isTrue);
      await finish(tester);
    },
  );

  testWidgets(
    'switching "Keep OJO running" off on the last step keeps it off',
    (tester) async {
      gate.hasOverlay = true;
      await pumpApp(tester, onboarded: false);
      await walkToReady(tester);
      await tapLabel(tester, 'Keep OJO running after setup');
      await tapText(tester, "Let's go");
      expect(gate.backgroundRunning, isFalse);
      await finish(tester);
    },
  );

  testWidgets('without peeking allowed, the last step does not offer it', (
    tester,
  ) async {
    await pumpApp(tester, onboarded: false);
    await tapText(tester, 'Get started');
    await tapText(tester, 'Continue as guest');
    await tapText(tester, 'Nice to meet you, OJO');
    await tapText(tester, 'Continue with 4');
    await tapText(tester, 'Not now');
    await tapText(tester, 'Not now');
    await tapText(tester, 'Sounds good');
    expect(find.text('Keep OJO running'), findsNothing);
    await tapText(tester, "Let's go");
    expect(gate.backgroundRunning, isFalse);
    await finish(tester);
  });

  testWidgets(
    'picking Screen time in onboarding creates it; Meds gets a tip to add it',
    (tester) async {
      await pumpApp(tester, onboarded: false);
      expect(
        (await data.reminders.getAll()).where(
          (r) => r.kind == ReminderKind.screenTime,
        ),
        isEmpty,
        reason: 'not seeded',
      );
      await tapText(tester, 'Get started');
      await tapText(tester, 'Continue as guest');
      await tapText(tester, 'Nice to meet you, OJO');
      await tapText(tester, 'Continue with 4'); // water, stretch, screen, meds
      await tapText(tester, 'Not now');
      await tapText(tester, 'Not now');
      await tapText(tester, 'Sounds good');
      await tapText(tester, "Let's go");
      final screen = (await data.reminders.getAll())
          .where((r) => r.kind == ReminderKind.screenTime)
          .toList();
      expect(screen, hasLength(1));
      expect(screen.single.intervalMinutes, 30);
      expect(screen.single.enabled, isTrue);
      expect(find.textContaining('Add your meds'), findsOneWidget);
      await finish(tester);
    },
  );

  testWidgets('a local profile name is greeted on the home screen', (
    tester,
  ) async {
    await pumpApp(tester, prefs: {'profileName': 'Sam'});
    expect(find.text('Afternoon, Sam!'), findsOneWidget);
    await finish(tester);
  });

  testWidgets(
    '"Allow peeking" opens the real setting only after the explainer',
    (tester) async {
      await pumpApp(tester, onboarded: false);
      await tapText(tester, 'Get started');
      await tapText(tester, 'Continue as guest');
      await tapText(tester, 'Nice to meet you, OJO');
      await tapText(tester, 'Continue with 4');
      expect(gate.overlayPermissionRequests, 0);
      await tapText(tester, 'Allow peeking');
      expect(gate.overlayPermissionRequests, 1);
      gate.hasOverlay = true; // granted in system settings
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(find.text('Granted'), findsOneWidget);
      await finish(tester);
    },
  );

  testWidgets('bottom navigation reaches every tab', (tester) async {
    await pumpApp(tester);
    for (final (tab, marker) in [
      ('Reminders', 'Wellness Nudges'),
      ('Notes', 'Little helpers, all local'),
      ('Queue', 'Nothing waiting. Nice and quiet.'),
      ('Home', 'Today'),
    ]) {
      await tapTab(tester, tab);
      expect(find.text(marker), findsWidgets, reason: tab);
    }
    await finish(tester);
  });

  group('app shell (course widgets)', () {
    Scaffold homeScaffold(WidgetTester tester) => tester.widget<Scaffold>(
      find
          .ancestor(
            of: find.byType(BottomNavigationBar),
            matching: find.byType(Scaffold),
          )
          .first,
    );

    testWidgets(
      'MyHomePage Scaffold carries drawer, FAB and bottomNavigationBar',
      (tester) async {
        await pumpApp(tester);
        final s = homeScaffold(tester);
        expect(s.drawer, isNotNull);
        expect(s.bottomNavigationBar, isNotNull);
        expect(find.byType(BottomNavigationBar), findsOneWidget);
        expect(s.floatingActionButton, isNotNull);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        await finish(tester);
      },
    );

    testWidgets('the bottom bar highlights the tapped tab via currentIndex', (
      tester,
    ) async {
      await pumpApp(tester);
      BottomNavigationBar bar() =>
          tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(bar().currentIndex, 0);
      await tapTab(tester, 'Queue');
      expect(bar().currentIndex, 3);
      await finish(tester);
    });

    testWidgets(
      'the menu button opens the drawer and a ListTile navigates then closes it',
      (tester) async {
        await pumpApp(tester);
        await tapTab(tester, 'Queue');
        await tester.tap(find.byTooltip('Open menu').hitTestable());
        await settle(tester);
        expect(find.byType(DrawerHeader), findsOneWidget);
        await tester.tap(find.widgetWithText(ListTile, 'Home'));
        await settle(tester);
        expect(find.byType(DrawerHeader), findsNothing);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          0,
        );
        await finish(tester);
      },
    );

    testWidgets('the drawer opens Settings straight at a section', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Open menu'));
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, 'Permissions'));
      await settle(tester);
      expect(find.text('Make OJO yours'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      expect(find.text('Make OJO yours'), findsNothing);
      await finish(tester);
    });

    testWidgets('the drawer does not repeat the bottom bar tabs', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Open menu'));
      await settle(tester);
      final drawer = find.byType(Drawer);
      for (final t in ['Reminders', 'Notes & Timers', 'Queue']) {
        expect(
          find.descendant(
            of: drawer,
            matching: find.widgetWithText(ListTile, t),
          ),
          findsNothing,
          reason: t,
        );
      }
      await finish(tester);
    });

    testWidgets('the drawer dark mode switch flips the theme', (tester) async {
      final store = await pumpApp(tester);
      await tester.tap(find.byTooltip('Open menu'));
      await settle(tester);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Dark mode'));
      await settle(tester);
      expect(
        Theme.of(tester.element(find.byType(BottomNavigationBar))).brightness,
        Brightness.dark,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(store.data['dark'], isTrue);
      await finish(tester);
    });

    testWidgets('the FAB follows the tab: add reminder, new note, none', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(find.byTooltip('Add reminder'), findsOneWidget);
      await tapTab(tester, 'Queue');
      expect(find.byType(FloatingActionButton), findsNothing);
      await tapTab(tester, 'Reminders');
      await tester.tap(
        find.widgetWithText(FloatingActionButton, 'Add reminder'),
      );
      await settle(tester);
      expect(find.text('What should OJO remind you about?'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('a 360 dp phone lays out the shell without overflow', (
      tester,
    ) async {
      await pumpApp(tester);
      tester.view.physicalSize = const Size(360 * 3, 780 * 3);
      await settle(tester);
      for (final tab in ['Reminders', 'Notes', 'Queue', 'Home']) {
        await tapTab(tester, tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
      await finish(tester);
    });
  });

  testWidgets('seeded wellness nudges are listed and can be paused', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Reminders');
    expect(find.text('Water'), findsWidgets);
    final water = (await data.reminders.getAll()).firstWhere(
      (r) => r.title == 'Water',
    );
    expect(water.enabled, isTrue);
    await tapLabel(tester, 'Water enabled');
    expect((await data.reminders.getById(water.id))!.enabled, isFalse);
    await finish(tester);
  });

  testWidgets(
    'adding an alarm saves it and arms it with the native scheduler',
    (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'Reminders');
      await tapText(tester, 'Add reminder');
      await tapText(tester, 'Alarm');
      await tapText(tester, 'Next: choose a message');
      await tapText(tester, 'Save reminder');
      expect(find.text('Reminder saved'), findsOneWidget);
      final saved = (await data.reminders.getAll()).where(
        (r) => r.title == 'Alarm',
      );
      expect(saved, hasLength(1));
      expect(await alarms.pending(), isNotEmpty);
      await finish(tester);
    },
  );

  testWidgets('notes can be written and are stored locally', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'Notes');
    await tapText(tester, 'Write a note');
    await tester.enterText(find.byType(TextField).first, 'Groceries');
    await tester.enterText(find.byType(TextField).last, 'Oat milk');
    await tapText(tester, 'Save note');
    final notes = await data.notes.getAll();
    expect(notes.single.title, 'Groceries');
    expect(find.text('Groceries'), findsOneWidget);
    await finish(tester);
  });

  group('settings', () {
    /// Settings lives in the drawer: open it straight at [tab]'s section.
    Future<void> openSettings(WidgetTester tester, String tab) async {
      await tester.tap(find.byTooltip('Open menu'));
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, tab));
      await settle(tester);
    }

    testWidgets('a permission row explains before opening Android settings', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester, 'Permissions');
      await tapText(tester, 'Display over other apps');
      expect(find.text('Continue to Android settings'), findsOneWidget);
      expect(gate.overlayPermissionRequests, 0);
      await tapText(tester, 'Continue to Android settings');
      expect(gate.overlayPermissionRequests, 1);
      await finish(tester);
    });

    testWidgets('returning to the app re-checks the permissions', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester, 'Permissions');
      expect(find.text('Granted'), findsOneWidget); // only exact alarms
      gate.hasOverlay = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(find.text('Granted'), findsNWidgets(2));
      await finish(tester);
    });

    testWidgets(
      'the peek preview is sad only while OJO cannot peek over other apps',
      (tester) async {
        await pumpApp(tester);
        await openSettings(tester, 'OJO & peek');
        PuppetFace? face() => tester
            .widget<OjoPuppet>(
              find.descendant(
                of: find.byType(PeekPlayer),
                matching: find.byType(OjoPuppet),
              ),
            )
            .face;
        expect(face(), PuppetFace.sad);
        expect(find.text(peekBlockedLine), findsOneWidget);
        gate.hasOverlay = true;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await settle(tester);
        expect(face(), isNull);
        expect(find.text(peekBlockedLine), findsNothing);
        await finish(tester);
      },
    );

    testWidgets(
      'Test a peek shows one real bubble with a line from Dev 2 dialogue',
      (tester) async {
        gate.hasOverlay = true;
        await pumpApp(tester);
        await openSettings(tester, 'OJO & peek');
        await tapText(tester, 'Test a peek');
        expect(gate.shownRequests, hasLength(1));
        expect(gate.shownRequests.single.pose, 'talk');
        expect(gate.shownRequests.single.prop, 'cup');
        expect(
          OjoDialogue.dayLines[ReminderKind.water],
          contains(gate.shownRequests.single.text),
        );
        await finish(tester);
      },
    );

    testWidgets(
      'Test a peek without the permission explains instead of failing',
      (tester) async {
        await pumpApp(tester);
        await openSettings(tester, 'OJO & peek');
        await tapText(tester, 'Test a peek');
        expect(gate.shownRequests, isEmpty);
        expect(find.textContaining('Display over other apps'), findsOneWidget);
        expect(
          gate.overlayPermissionRequests,
          0,
          reason: 'never asks by itself',
        );
        await finish(tester);
      },
    );

    testWidgets('Try a chat shows one real chat bubble', (tester) async {
      gate.hasOverlay = true;
      await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      expect(find.text('OJO chats'), findsOneWidget);
      await tapText(tester, 'Try a chat');
      expect(gate.shownRequests, hasLength(1));
      expect(gate.shownRequests.single.text, isNotEmpty);
      expect(gate.shownRequests.single.actionLabel, isNotEmpty);
      await finish(tester);
    });

    testWidgets('Try a chat without the permission explains instead', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      await tapText(tester, 'Try a chat');
      expect(gate.shownRequests, isEmpty);
      expect(find.textContaining('Display over other apps'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('the OJO chats choice is saved in ui_prefs', (tester) async {
      final store = await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      await tapText(tester, 'Often');
      await tester.pump(const Duration(seconds: 1));
      expect(store.data['chats'], 'often');
      await tapText(tester, 'Off');
      await tester.pump(const Duration(seconds: 1));
      expect(store.data['chats'], 'off');
      await finish(tester);
    });

    testWidgets('each Try a move chip shows a chat bubble in that stage', (
      tester,
    ) async {
      gate.hasOverlay = true;
      await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      const chips = {
        'Edge': 'edge',
        'Top': 'top',
        'Bottom': 'bottom',
        'Sneaky': 'sneak',
        'Walk': 'walk',
        'Run': 'run',
        'Trip': 'trip',
      };
      for (final e in chips.entries) {
        await tapText(tester, e.key);
        expect(gate.shownRequests.last.stage, e.value);
      }
      expect(gate.shownRequests, hasLength(chips.length));
      await finish(tester);
    });

    testWidgets('Try a move without the permission explains instead', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      await tapText(tester, 'Run');
      expect(gate.shownRequests, isEmpty);
      expect(find.textContaining('Display over other apps'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('the Peek spots choice is saved in ui_prefs', (tester) async {
      final store = await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      await tapText(tester, 'Corner only');
      await tester.pump(const Duration(seconds: 1));
      expect(store.data['spots'], 'corner');
      await tapText(tester, 'Mix it up');
      await tester.pump(const Duration(seconds: 1));
      expect(store.data['spots'], 'mix');
      await finish(tester);
    });

    testWidgets('background mode is opt-in, and a failure leaves it off', (
      tester,
    ) async {
      final failing = _FailingBackgroundGate();
      await pumpApp(tester, withGate: failing);
      await openSettings(tester, 'Permissions');
      expect(failing.backgroundStarts, 0, reason: 'nothing starts by itself');
      await tapLabel(tester, 'Keep OJO running in the background');
      expect(find.textContaining('Could not start'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('background switch starts and stops the service', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester, 'Permissions');
      expect(find.textContaining('stop apps after a restart'), findsNothing);
      await tapLabel(tester, 'Keep OJO running in the background');
      expect(gate.backgroundStarts, 1);
      expect(
        find.textContaining('stop apps after a restart'),
        findsOneWidget,
        reason: 'the Auto-start tip shows while it is on',
      );
      await tapLabel(tester, 'Keep OJO running in the background');
      expect(gate.backgroundStops, 1);
      expect(find.textContaining('stop apps after a restart'), findsNothing);
      await finish(tester);
    });

    testWidgets('dark mode switches the theme and is remembered', (
      tester,
    ) async {
      final store = await pumpApp(tester);
      await openSettings(tester, 'General');
      await tapLabel(tester, 'Dark mode');
      final ctx = tester.element(find.byType(MyHomePage, skipOffstage: false));
      expect(Theme.of(ctx).extension<WjColors>()!.isDark, isTrue);
      await finish(tester);
      expect(store.data['dark'], isTrue);
    });

    testWidgets('the overlay corner is saved in app settings', (tester) async {
      await pumpApp(tester);
      await openSettings(tester, 'OJO & peek');
      await tapText(tester, 'Bottom-left');
      expect(
        (await data.settings.getSettings()).overlayCorner.name,
        'bottomLeft',
      );
      await finish(tester);
    });
  });
}
