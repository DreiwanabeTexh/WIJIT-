import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/domain/heads_up.dart';
import 'package:wijit/domain/ojo_brain.dart';
import 'package:wijit/domain/ojo_chat.dart';
import 'package:wijit/domain/ojo_chat_lines.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/nudge_settings.dart';
import 'package:wijit/platform/overlay_event.dart';
import 'package:wijit/platform/overlay_request.dart';

import 'test_reminders.dart';

const free = ContextSnapshot(
  foregroundPackage: 'com.example.notes',
  isGameLikely: false,
  isFullscreenLandscapeVideo: false,
  isInCall: false,
  isDnd: false,
);
const gaming = ContextSnapshot(
  foregroundPackage: 'com.example.game',
  isGameLikely: true,
  isFullscreenLandscapeVideo: false,
  isInCall: false,
  isDnd: false,
);

/// Free, and on the back with the phone held above the face (spec 016).
final lyingFree = ContextSnapshot.fromMap({
  ...free.toMap(),
  'gravity': [0.3, 2.0, -9.5],
  'displayRotation': 0,
});

/// Dev 1's fake gate, with a phone state the test can change and an overlay that can break.
class TestGate extends FakeContextGate {
  TestGate() : super(const [], hasOverlay: true);

  ContextSnapshot phone = free;
  bool overlayBroken = false;

  @override
  Future<ContextSnapshot> snapshot() async {
    snapshotCount++;
    return phone;
  }

  @override
  Future<void> showOverlay(OverlayRequest request) async {
    if (overlayBroken) throw StateError('no overlay permission');
    return super.showOverlay(request);
  }
}

/// The user's settings, changeable between ticks like the app's settings file.
/// Chats are off unless a test turns them on, so reminder tests see only
/// reminders (spec 014).
class TestSettings implements NudgeSettingsSource {
  NudgeSettings value = userSettings();
  @override
  Future<NudgeSettings> read() async => value;
}

NudgeSettings userSettings({
  bool gate = true,
  bool game = true,
  NudgeTone tone = NudgeTone.cheerful,
  Map<int, ActiveHours> hours = const {},
  Map<int, String> poses = const {},
  ChatFrequency chats = ChatFrequency.off,
}) => NudgeSettings(
  gamingGate: gate,
  suppressWhenGaming: game,
  suppressWhenVideo: true,
  suppressWhenCall: true,
  suppressWhenDnd: true,
  tone: tone,
  activeHours: hours,
  poses: poses,
  chats: chats,
  spots: SpotsMode.corner, // spec 015 stages have their own tests
);

late FakeClock clock;
late TestSettings settings;
late TestGate gate;
late WijitData data;
late OjoBrain brain;

Future<Reminder> addSoft(ReminderKind kind, {int? interval, int? time}) =>
    data.reminders.create(
      ReminderDraft(
        title: kind.name,
        kind: kind,
        priority: ReminderPriority.soft,
        scheduleType: interval != null
            ? ReminderScheduleType.interval
            : ReminderScheduleType.dailyTime,
        intervalMinutes: interval,
        timeOfDayMinutes: time,
        createdAt: clock.now(),
      ),
    );

Future<ReminderInstanceStatus?> statusOf(Reminder r) async =>
    (await data.reminders.getLatestInstance(r.id))?.status;

/// The bubble sends one event; let the brain handle it.
Future<void> overlay(OverlayEvent event) async {
  gate.emitOverlayEvent(event);
  await Future<void>.delayed(Duration.zero);
  await brain.idle;
}

void main() {
  setUp(() async {
    clock = FakeClock(at(9));
    gate = TestGate();
    data = WijitData.inMemory();
    settings = TestSettings();
    brain = OjoBrain(
      gate: gate,
      reminders: data.reminders,
      queue: data.deferredQueue,
      quietApps: data.quietApps,
      settings: data.settings,
      clock: clock,
      random: Random(1),
      userSettings: settings,
    );
    await brain.start();
  });

  tearDown(() => brain.dispose());

  group('the everyday loop (US3, FR-006)', () {
    test(
      'corner-only (the harness default): the bubble has no stage',
      () async {
        await addSoft(ReminderKind.water, interval: 60);
        clock.advance(const Duration(minutes: 60));
        await brain.tick();
        expect(gate.shownRequests.single.stage, isNull);
      },
    );

    test('spots mix: the bubble carries a stage', () async {
      await brain.dispose();
      settings.value = const NudgeSettings.defaults(); // spots: mix
      brain = OjoBrain(
        gate: gate,
        reminders: data.reminders,
        queue: data.deferredQueue,
        quietApps: data.quietApps,
        settings: data.settings,
        clock: clock,
        random: Random(1),
        userSettings: settings,
      );
      await brain.start();
      await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      expect(gate.shownRequests.single.stage, isNotNull);
    });

    test('nothing due: no bubble', () async {
      await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 59));
      await brain.tick();
      expect(gate.shownRequests, isEmpty);
    });

    test(
      'water due on a free phone: one water bubble, instance shown',
      () async {
        final water = await addSoft(ReminderKind.water, interval: 60);
        clock.advance(const Duration(minutes: 60));

        await brain.tick();

        expect(gate.shownRequests, hasLength(1));
        final bubble = gate.shownRequests.single;
        expect(OjoDialogue.dayLines[ReminderKind.water], contains(bubble.text));
        expect(bubble.pose, 'talk');
        expect(bubble.prop, 'cup');
        expect(bubble.actionLabel, 'On it!');
        expect(await statusOf(water), ReminderInstanceStatus.shown);
      },
    );

    test('a tap marks it acted', () async {
      final water = await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 60));
      await brain.tick();

      await overlay(OverlayEvent.actionTapped);

      expect(await statusOf(water), ReminderInstanceStatus.acted);
    });

    test(
      'ignored once: snoozed; ignored again after the snooze: retracted',
      () async {
        final water = await addSoft(ReminderKind.water, interval: 60);
        clock.advance(const Duration(minutes: 60));
        await brain.tick();

        await overlay(OverlayEvent.retracted);
        expect(await statusOf(water), ReminderInstanceStatus.snoozed);

        final snooze = (await data.settings.getSettings()).defaultSnoozeMinutes;
        clock.advance(Duration(minutes: snooze));
        await brain.tick();
        expect(gate.shownRequests, hasLength(2), reason: 'one retry');
        expect(
          OjoDialogue.retryLines[ReminderKind.water],
          contains(gate.shownRequests.last.text),
          reason: 'the retry says "no rush" (D34)',
        );

        await overlay(OverlayEvent.retracted);
        expect(await statusOf(water), ReminderInstanceStatus.retracted);
      },
    );
  });

  group("the user's line reaches the bubble (task D, D32)", () {
    Future<void> addCustom() => data.reminders.create(
      ReminderDraft(
        title: 'Cat',
        message: 'Feed Mingming!',
        kind: ReminderKind.custom,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.interval,
        intervalMinutes: 60,
        createdAt: clock.now(),
      ),
    );

    test('on a free phone', () async {
      await addCustom();
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      expect(gate.shownRequests.single.text, 'Feed Mingming!');
    });

    test('after being held during a game', () async {
      await addCustom();
      gate.phone = gaming;
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      gate.phone = free;
      for (var i = 0; i < 2; i++) {
        clock.advance(const Duration(minutes: 1));
        await brain.tick();
      }
      expect(gate.shownRequests.single.text, 'Feed Mingming!');
    });
  });

  group('a game session (US1, FR-001, FR-003, D25)', () {
    const minute = Duration(minutes: 1);

    /// Water becomes due while a game runs, then the game ends.
    Future<Reminder> waterHeldDuringGame() async {
      final water = await addSoft(ReminderKind.water, interval: 60);
      gate.phone = gaming;
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      return water;
    }

    test(
      'no bubble during the game; the nudge is queued with its reason and expiry',
      () async {
        final water = await waterHeldDuringGame();

        expect(gate.shownRequests, isEmpty);
        final held = await data.deferredQueue.getPending();
        expect(held, hasLength(1));
        expect(held.single.reason, SuppressionReason.game);
        expect(
          held.single.expiresAt,
          clock.now().add(const Duration(minutes: 60)),
        );
        expect(await statusOf(water), ReminderInstanceStatus.suppressed);
      },
    );

    test('still gaming a minute later: still nothing', () async {
      await waterHeldDuringGame();
      clock.advance(minute);
      await brain.tick();
      expect(gate.shownRequests, isEmpty);
    });

    test(
      'after the game: nothing on the first free check, welcome back on the second',
      () async {
        await waterHeldDuringGame();
        gate.phone = free;

        clock.advance(minute);
        await brain.tick();
        expect(gate.shownRequests, isEmpty, reason: 'first free check');

        clock.advance(minute);
        await brain.tick();
        expect(gate.shownRequests, hasLength(1));
        final bubble = gate.shownRequests.single;
        expect(bubble.pose, 'happy');
        expect(
          OjoDialogue.welcomeBackLines[ReminderKind.water],
          contains(bubble.text),
        );
        expect(
          await data.deferredQueue.getPending(),
          isEmpty,
          reason: 'resurfaced',
        );
      },
    );

    test('busy again between the free checks: the count starts over', () async {
      await waterHeldDuringGame();
      for (final phone in [free, gaming, free]) {
        gate.phone = phone;
        clock.advance(minute);
        await brain.tick();
      }
      expect(gate.shownRequests, isEmpty);

      clock.advance(minute);
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
    });
  });

  group('several held nudges (US2, FR-004, FR-005, D11, D12)', () {
    const minute = Duration(minutes: 1);

    Future<void> freeChecks(int n) async {
      gate.phone = free;
      for (var i = 0; i < n; i++) {
        clock.advance(minute);
        await brain.tick();
      }
    }

    test(
      'water, stretch and bedtime held: only water comes back, the others stay listed',
      () async {
        // Water and stretch must come before the wind-down hour: from an hour
        // before bedtime on, they pause (D21, D44).
        await addSoft(ReminderKind.stretch, interval: 120);
        await addSoft(ReminderKind.bedtime, time: 12 * 60 + 1);
        await addSoft(ReminderKind.water, interval: 120);
        gate.phone = gaming;
        clock.advance(const Duration(hours: 2)); // 11:00: water, stretch due
        await brain.tick();
        clock.advance(const Duration(minutes: 61)); // 12:01: bedtime due
        await brain.tick();
        expect(await data.deferredQueue.getPending(), hasLength(3));

        await freeChecks(2);
        expect(gate.shownRequests, hasLength(1));
        expect(
          OjoDialogue.welcomeBackLines[ReminderKind.water],
          contains(gate.shownRequests.single.text),
        );
        await overlay(OverlayEvent.actionTapped);

        await freeChecks(5);
        expect(
          gate.shownRequests,
          hasLength(1),
          reason: 'passed over: no peek',
        );
        expect(
          await data.deferredQueue.getPending(),
          hasLength(2),
          reason: 'still listed',
        );
      },
    );

    test('an expired held nudge never comes back and is removed', () async {
      await addSoft(ReminderKind.bedtime, time: 10 * 60);
      gate.phone = gaming;
      clock.advance(const Duration(minutes: 60)); // 10:00 bedtime held
      await brain.tick();
      clock.advance(const Duration(hours: 2)); // expires at 12:00
      await brain.tick();

      await freeChecks(2);

      expect(gate.shownRequests, isEmpty);
      expect(await data.deferredQueue.getPending(), isEmpty, reason: 'purged');
    });
  });

  group('waiting in line, missed and leftover nudges (US3, FR-002, FR-006, D24)', () {
    test(
      'stretch due while the water bubble is up waits, then peeks once OJO is free',
      () async {
        await addSoft(ReminderKind.water, interval: 60);
        final stretch = await addSoft(ReminderKind.stretch, interval: 60);
        clock.advance(const Duration(minutes: 60));
        await brain.tick();
        expect(
          gate.shownRequests,
          hasLength(1),
          reason: 'one bubble at a time',
        );
        expect(await statusOf(stretch), ReminderInstanceStatus.pending);
        expect(
          await data.deferredQueue.getPending(),
          isEmpty,
          reason: 'not stored (D24)',
        );

        await overlay(OverlayEvent.actionTapped);
        clock.advance(const Duration(minutes: 1));
        await brain.tick();

        expect(gate.shownRequests, hasLength(2));
        expect(
          OjoDialogue.dayLines[ReminderKind.stretch],
          contains(gate.shownRequests.last.text),
        );
        expect(await statusOf(stretch), ReminderInstanceStatus.shown);
      },
    );

    test(
      'a second reminder of the same type while one is up is dropped (D17)',
      () async {
        await addSoft(ReminderKind.water, interval: 60);
        final secondWater = await addSoft(ReminderKind.water, interval: 60);
        clock.advance(const Duration(minutes: 60));
        await brain.tick();

        expect(gate.shownRequests, hasLength(1));
        expect(await statusOf(secondWater), ReminderInstanceStatus.dismissed);
      },
    );

    test(
      'the bubble cannot be shown: the nudge waits and is shown on the next check',
      () async {
        final water = await addSoft(ReminderKind.water, interval: 60);
        gate.overlayBroken = true;
        clock.advance(const Duration(minutes: 60));
        await brain.tick();
        expect(gate.shownRequests, isEmpty);
        expect(await statusOf(water), ReminderInstanceStatus.pending);

        gate.overlayBroken = false;
        clock.advance(const Duration(minutes: 1));
        await brain.tick();

        expect(gate.shownRequests, hasLength(1));
        expect(await statusOf(water), ReminderInstanceStatus.shown);
      },
    );

    test(
      'a reminder missed long ago is recorded as dismissed, not shown (D22)',
      () async {
        final bedtime = await addSoft(ReminderKind.bedtime, time: 10 * 60);
        clock.advance(
          const Duration(hours: 3, minutes: 30),
        ); // 12:30, due was 10:00

        await brain.tick();

        expect(gate.shownRequests, isEmpty);
        expect(await statusOf(bedtime), ReminderInstanceStatus.dismissed);
      },
    );

    test(
      'an instance left open by an earlier run is closed, so the reminder is not stuck',
      () async {
        final water = await addSoft(ReminderKind.water, interval: 60);
        await data.reminders.createInstance(
          ReminderInstanceDraft(
            reminderId: water.id,
            scheduledFor: at(9),
            status: ReminderInstanceStatus.shown,
            updatedAt: at(9),
          ),
        );
        clock.advance(const Duration(minutes: 5));

        await brain.tick();
        expect(await statusOf(water), ReminderInstanceStatus.dismissed);

        clock.advance(const Duration(minutes: 60));
        await brain.tick();
        expect(
          gate.shownRequests,
          hasLength(1),
          reason: 'the rhythm continues',
        );
      },
    );
  });

  test(
    'the brain passes the bedtime time on: no water after bedtime (D21)',
    () async {
      // A 13:30 bedtime winds down from 12:30 (D44); a morning one would
      // pause nothing.
      await addSoft(ReminderKind.bedtime, time: 13 * 60 + 30);
      await addSoft(ReminderKind.water, interval: 240);
      clock.advance(const Duration(hours: 4)); // 13:00 water would be due
      await brain.tick();

      final waterLines = {
        ...OjoDialogue.dayLines[ReminderKind.water]!,
        ...OjoDialogue.nightLines[ReminderKind.water]!,
      };
      expect(
        gate.shownRequests.where((b) => waterLines.contains(b.text)),
        isEmpty,
        reason: 'water is paused after bedtime',
      );
    },
  );

  group("the user's settings (task A)", () {
    // Water every 60 min from 09:00: due at 10:00.
    Future<Reminder> waterDue() async {
      final water = await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 60));
      return water;
    }

    test('game switch off: water shows while gaming', () async {
      await waterDue();
      settings.value = userSettings(game: false);
      gate.phone = gaming;
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
    });

    test('Gaming Gate off: water shows while gaming', () async {
      await waterDue();
      settings.value = userSettings(gate: false);
      gate.phone = gaming;
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
    });

    test('outside its active hours water does not show', () async {
      final water = await addSoft(ReminderKind.water, interval: 60);
      settings.value = userSettings(
        hours: {water.id: ActiveHours(12 * 60, 17 * 60)},
      );
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      expect(gate.shownRequests, isEmpty);
    });

    test('with no hours saved, water keeps the shown 9 AM to 9 PM', () async {
      // Seeded reminders have no saved hours, but the app shows 9:00-21:00.
      clock.advance(const Duration(hours: 11)); // 20:00
      await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 60)); // 21:00: due, but closed
      await brain.tick();
      expect(gate.shownRequests, isEmpty);

      clock.advance(const Duration(hours: 13)); // 10:00 next day
      await brain.tick();
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
    });

    test('with no hours saved, a held water waits for 9 AM', () async {
      clock.advance(const Duration(hours: 10, minutes: 59)); // 19:59
      await addSoft(ReminderKind.water, interval: 60);
      gate.phone = gaming;
      clock.advance(const Duration(minutes: 60));
      await brain.tick(); // 20:59: due, held by the game
      gate.phone = free;
      clock.advance(const Duration(minutes: 2));
      await brain.tick();
      clock.advance(const Duration(minutes: 1));
      await brain.tick(); // 21:02, free twice
      expect(gate.shownRequests, isEmpty);
    });

    test('a bedtime with no hours saved still shows at night', () async {
      await addSoft(ReminderKind.bedtime, time: 22 * 60);
      clock.advance(const Duration(hours: 13)); // 22:00
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
    });

    test('lying down, a stretch uses the lying-down lines (D45)', () async {
      await addSoft(ReminderKind.stretch, interval: 60);
      gate.phone = lyingFree;
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      expect(
        OjoDialogue.lyingLines[ReminderKind.stretch],
        contains(gate.shownRequests.single.text),
      );
    });

    test('sitting up, a stretch uses the day lines', () async {
      await addSoft(ReminderKind.stretch, interval: 60);
      clock.advance(const Duration(minutes: 60));
      await brain.tick();
      expect(
        OjoDialogue.dayLines[ReminderKind.stretch],
        contains(gate.shownRequests.single.text),
      );
    });

    test('the minimal tone gives a short line', () async {
      await waterDue();
      settings.value = userSettings(tone: NudgeTone.minimal);
      await brain.tick();
      expect(
        OjoDialogue.minimalLines[ReminderKind.water],
        contains(gate.shownRequests.single.text),
      );
    });

    test("the user's pose for the reminder is used", () async {
      final water = await waterDue();
      settings.value = userSettings(poses: {water.id: 'idle'});
      await brain.tick();
      expect(gate.shownRequests.single.pose, 'idle');
    });

    test('a settings change between ticks is picked up', () async {
      final water = await addSoft(ReminderKind.water, interval: 60);
      settings.value = userSettings(
        hours: {water.id: ActiveHours(11 * 60, 17 * 60)},
      );
      clock.advance(const Duration(minutes: 60));
      await brain.tick(); // 10:00, outside 11:00-17:00
      expect(gate.shownRequests, isEmpty);

      settings.value = userSettings(
        hours: {water.id: ActiveHours(9 * 60, 17 * 60)},
      );
      clock.advance(const Duration(minutes: 1));
      await brain.tick(); // same water, now inside
      expect(gate.shownRequests, hasLength(1));
    });
  });

  group('screen time (task B, D6, D7, D30)', () {
    // 45 min of unbroken use; the phone was unlocked at 09:00.
    ContextSnapshot using(DateTime since, {bool game = false}) =>
        ContextSnapshot(
          foregroundPackage: game ? 'com.example.game' : 'com.example.notes',
          isGameLikely: game,
          isFullscreenLandscapeVideo: false,
          isInCall: false,
          isDnd: false,
          screenOnSince: since,
        );
    final screenLines = {
      ...OjoDialogue.dayLines[ReminderKind.screenTime]!,
      ...OjoDialogue.nightLines[ReminderKind.screenTime]!,
      ...OjoDialogue.retryLines[ReminderKind.screenTime]!,
    };
    int screenBubbles() =>
        gate.shownRequests.where((b) => screenLines.contains(b.text)).length;
    Future<void> after(int minutes) async {
      clock.advance(Duration(minutes: minutes));
      await brain.tick();
    }

    late Reminder screen;
    setUp(() async {
      screen = await addSoft(ReminderKind.screenTime, interval: 45);
      gate.phone = using(at(9));
    });

    test('not before 45 minutes, then one break bubble', () async {
      await after(44);
      expect(screenBubbles(), 0);
      await after(1);
      expect(screenBubbles(), 1);
      expect(gate.shownRequests.single.actionLabel, 'In a bit');
    });

    test('once per session, then again after a new unlock', () async {
      await after(45);
      await overlay(OverlayEvent.retracted); // ignored: one retry
      await after(15);
      await overlay(OverlayEvent.retracted); // ignored again: gives up
      await after(60);
      expect(screenBubbles(), 2, reason: 'the bubble and its one retry');

      gate.phone = using(clock.now()); // locked and unlocked
      await after(44);
      expect(screenBubbles(), 2);
      await after(1);
      expect(screenBubbles(), 3);
    });

    test('"In a bit" in the same session peeks again', () async {
      await after(45);
      await overlay(OverlayEvent.actionTapped);
      expect(await statusOf(screen), ReminderInstanceStatus.snoozed);
      await after(15);
      expect(screenBubbles(), 2);
    });

    test(
      '"In a bit", then lock and unlock: the old one is forgotten',
      () async {
        await after(45);
        await overlay(OverlayEvent.actionTapped);
        gate.phone = using(clock.now().add(const Duration(minutes: 5)));
        await after(15);
        expect(screenBubbles(), 1);
        expect(await statusOf(screen), ReminderInstanceStatus.dismissed);
      },
    );

    test('due during a game: never queued, peeks once free (D30)', () async {
      gate.phone = using(at(9), game: true);
      await after(45);
      expect(screenBubbles(), 0);
      expect(await data.deferredQueue.getPending(now: clock.now()), isEmpty);

      gate.phone = using(at(9));
      await after(1);
      expect(screenBubbles(), 1);
    });

    test(
      'due during a game, then a new unlock: the old one never shows',
      () async {
        gate.phone = using(at(9), game: true);
        await after(45);
        gate.phone = using(clock.now());
        await after(1);
        expect(screenBubbles(), 0);
      },
    );

    test('due while the water bubble is up: peeks right after it', () async {
      await addSoft(ReminderKind.water, interval: 45);
      await after(45);
      await overlay(OverlayEvent.actionTapped); // water done
      await after(1);
      expect(screenBubbles(), 1);
    });

    test('outside its active hours: no bubble', () async {
      settings.value = userSettings(
        hours: {screen.id: ActiveHours(12 * 60, 17 * 60)},
      );
      await after(60);
      expect(screenBubbles(), 0);
    });
  });

  group("held nudges wait for their active hours (task B, D31)", () {
    // Bedtime and a custom reminder, both at 10:00, held by a game until 11:30.
    // Timed nudges stay valid until 12:00 (D7, D23).
    late Reminder bedtime;
    setUp(() async {
      bedtime = await addSoft(ReminderKind.bedtime, time: 10 * 60);
      gate.phone = gaming;
      clock.advance(const Duration(minutes: 60));
      await brain.tick(); // 10:00: held
    });

    Future<void> freeTwiceAt1130() async {
      clock.advance(const Duration(minutes: 90));
      gate.phone = free;
      await brain.tick();
      clock.advance(const Duration(minutes: 1));
      await brain.tick();
    }

    Future<bool> stillListed(Reminder r) async =>
        (await data.deferredQueue.getPending(
          now: clock.now(),
        )).any((n) => n.reminderId == r.id);

    test('outside its hours it does not come back and stays listed', () async {
      settings.value = userSettings(
        hours: {bedtime.id: ActiveHours(9 * 60, 11 * 60)},
      );
      await freeTwiceAt1130();
      expect(gate.shownRequests, isEmpty);
      expect(await stillListed(bedtime), isTrue);
    });

    test('once its hours open again it can come back', () async {
      settings.value = userSettings(
        hours: {bedtime.id: ActiveHours(9 * 60, 11 * 60)},
      );
      await freeTwiceAt1130();
      settings.value = userSettings(
        hours: {bedtime.id: ActiveHours(9 * 60, 12 * 60)},
      );
      clock.advance(const Duration(minutes: 1));
      await brain.tick();
      expect(gate.shownRequests, hasLength(1));
      expect(gate.shownRequests.single.pose, 'happy');
    });

    test('another held nudge inside its hours comes back instead', () async {
      final custom = await data.reminders.create(
        ReminderDraft(
          title: 'Feed the cat',
          kind: ReminderKind.custom,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.dailyTime,
          timeOfDayMinutes: 10 * 60,
          createdAt: at(9),
        ),
      );
      await brain.tick(); // still gaming: the custom one is held too
      expect(await stillListed(custom), isTrue);
      settings.value = userSettings(
        hours: {bedtime.id: ActiveHours(9 * 60, 11 * 60)},
      );
      await freeTwiceAt1130();
      expect(gate.shownRequests.single.text, custom.title);
      expect(await stillListed(bedtime), isTrue);
    });
  });

  group('chats between reminders (spec 014 AC2, AC3, AC6)', () {
    const minute = Duration(minutes: 1);
    const corner = OverlayCorner.bottomRight;

    /// Every chat line by its text, to rebuild the chat a bubble shows.
    final chatByText = {
      for (final (kind, pool) in [
        (ChatKind.wellbeing, wellbeingLines),
        (ChatKind.motivation, motivationLines),
        (ChatKind.joke, jokeLines),
        (ChatKind.oneLiner, oneLinerLines),
        (ChatKind.movie, movieLines),
      ])
        for (final l in pool)
          l.text: OjoChat(kind: kind, text: l.text, punchline: l.punchline),
    };
    bool isChat(OverlayRequest r) => chatByText.containsKey(r.text);
    int chats() => gate.shownRequests.where(isChat).length;

    /// A fresh brain with these settings: the first gap is drawn at start.
    Future<void> restart(
      ChatFrequency chats, {
      NudgeTone tone = NudgeTone.cheerful,
      Random? random,
    }) async {
      await brain.dispose();
      settings.value = userSettings(chats: chats, tone: tone);
      brain = OjoBrain(
        gate: gate,
        reminders: data.reminders,
        queue: data.deferredQueue,
        quietApps: data.quietApps,
        settings: data.settings,
        clock: clock,
        random: random ?? Random(1),
        userSettings: settings,
      );
      await brain.start();
    }

    /// Ticks once a minute for [minutes] minutes.
    Future<void> ticks(int minutes) async {
      for (var i = 0; i < minutes; i++) {
        clock.advance(minute);
        await brain.tick();
      }
    }

    group('the nightly recap (D47)', () {
      Future<void> waterDoneAt10() async {
        await addSoft(ReminderKind.water, interval: 60);
        await ticks(60); // 10:00: water shows
        await overlay(OverlayEvent.actionTapped);
      }

      Iterable<String> recaps() => gate.shownRequests
          .map((r) => r.text)
          .where((t) => t.startsWith('Today:'));

      test('between 20:00 and 22:00 OJO sums up the day, once', () async {
        await restart(ChatFrequency.sometimes);
        await waterDoneAt10();
        clock.advance(const Duration(hours: 9, minutes: 58)); // 19:58
        await brain.tick();
        expect(recaps(), isEmpty);
        await ticks(3); // 20:01, free twice
        expect(recaps(), ['Today: 1 sip. Nice! 💛']);
        await ticks(90);
        expect(recaps(), hasLength(1));
      });

      test(
        'not right after a reminder: it waits the 20-minute quiet',
        () async {
          await restart(ChatFrequency.sometimes);
          await addSoft(ReminderKind.water, interval: 60);
          clock.advance(const Duration(hours: 10, minutes: 59)); // 19:59
          await brain.tick(); // the overnight water was missed, next one 20:59
          await ticks(60); // 20:59: water shows
          await overlay(OverlayEvent.actionTapped);
          await ticks(5); // 21:04
          expect(recaps(), isEmpty);
          await ticks(20); // 21:24
          expect(recaps(), ['Today: 1 sip. Nice! 💛']);
        },
      );

      test('done only after 20:00 still gets a recap', () async {
        await restart(ChatFrequency.sometimes);
        clock.advance(const Duration(hours: 11)); // 20:00
        await brain.tick();
        await addSoft(ReminderKind.water, interval: 30); // due 20:30
        // Let any chat go by, then tap "On it!" on the water bubble.
        final water = OjoDialogue.dayLines[ReminderKind.water]!;
        var tapped = false;
        for (var i = 0; i < 40 && !tapped; i++) {
          final before = gate.shownRequests.length;
          await ticks(1);
          if (gate.shownRequests.length == before) continue;
          tapped = water.contains(gate.shownRequests.last.text);
          await overlay(
            tapped ? OverlayEvent.actionTapped : OverlayEvent.retracted,
          );
        }
        expect(tapped, isTrue);
        expect(recaps(), isEmpty);
        await ticks(25); // past the 20-minute quiet
        expect(recaps(), ['Today: 1 sip. Nice! 💛']);
      });

      test('nothing done today: no recap', () async {
        await restart(ChatFrequency.sometimes);
        clock.advance(const Duration(hours: 11));
        await ticks(5); // 20:05
        expect(recaps(), isEmpty);
      });

      test('chats off: no recap', () async {
        await restart(ChatFrequency.off);
        await waterDoneAt10();
        clock.advance(const Duration(hours: 10));
        await ticks(5);
        expect(recaps(), isEmpty);
      });
    });

    test(
      'Sometimes: none before 90 min, one by 150 min (120 min ± 25 %)',
      () async {
        await restart(ChatFrequency.sometimes);
        await ticks(89);
        expect(gate.shownRequests, isEmpty);
        await ticks(61);
        expect(chats(), 1);
      },
    );

    test('Often: none before 33 min, one by 57 min (45 min ± 25 %)', () async {
      await restart(ChatFrequency.often);
      await ticks(33);
      expect(gate.shownRequests, isEmpty);
      await ticks(24);
      expect(chats(), 1);
    });

    test('the chat looks like chatBubble (emote, reveal)', () async {
      await restart(ChatFrequency.often);
      await ticks(57);
      final bubble = gate.shownRequests.single;
      expect(bubble, chatBubble(chatByText[bubble.text]!, corner));
    });

    test(
      'one free check is not enough: the phone must be free twice',
      () async {
        await restart(ChatFrequency.often);
        clock.advance(const Duration(minutes: 60));
        await brain.tick();
        expect(gate.shownRequests, isEmpty);
        await ticks(1);
        expect(chats(), 1);
      },
    );

    test('none while the phone is busy', () async {
      await restart(ChatFrequency.often);
      gate.phone = gaming;
      await ticks(120);
      expect(gate.shownRequests, isEmpty);
    });

    test('none when chats are off', () async {
      await restart(ChatFrequency.off);
      await ticks(180);
      expect(gate.shownRequests, isEmpty);
    });

    test('none in the minimal tone', () async {
      await restart(ChatFrequency.often, tone: NudgeTone.minimal);
      await ticks(180);
      expect(gate.shownRequests, isEmpty);
    });

    test('none at night (22:00-07:00)', () async {
      await restart(ChatFrequency.often);
      clock.advance(const Duration(hours: 13)); // 22:00
      await ticks(8 * 60 + 59); // until 06:59
      expect(gate.shownRequests, isEmpty);
    });

    test('a reminder due in the same check wins', () async {
      await restart(ChatFrequency.often);
      await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 59));
      await brain.tick(); // 09:59, first free check
      await ticks(1); // 10:00: water due, chat due too
      expect(gate.shownRequests, hasLength(1));
      expect(
        OjoDialogue.dayLines[ReminderKind.water],
        contains(gate.shownRequests.single.text),
      );
    });

    test('no chat for 20 min after a reminder bubble', () async {
      await restart(ChatFrequency.often);
      await addSoft(ReminderKind.water, interval: 60);
      clock.advance(const Duration(minutes: 59));
      await brain.tick();
      await ticks(1); // 10:00 water
      await overlay(OverlayEvent.actionTapped);
      await ticks(19);
      expect(chats(), 0);
      await ticks(1); // 10:20
      expect(chats(), 1);
    });

    test('an ignored chat is not retried, stored or queued', () async {
      await restart(ChatFrequency.often);
      await ticks(57);
      expect(chats(), 1);
      await overlay(OverlayEvent.retracted);
      await ticks(33); // under the next gap
      expect(gate.shownRequests, hasLength(1), reason: 'no retry');
      expect(await data.deferredQueue.getPending(now: clock.now()), isEmpty);
    });

    test("a screen fact uses the check's unbroken use", () async {
      // Shortest gap, and a fact whenever one is eligible.
      await restart(ChatFrequency.often, random: ZeroRandom());
      gate.phone = ContextSnapshot(
        foregroundPackage: 'com.example.notes',
        isGameLikely: false,
        isFullscreenLandscapeVideo: false,
        isInCall: false,
        isDnd: false,
        screenOnSince: at(8),
      );
      await ticks(34); // 09:34, 1h 34m since 08:00
      final bubble = gate.shownRequests.single;
      final fact = OjoChat(
        kind: ChatKind.screenStat,
        text: screenStreakLines.first.replaceAll('{t}', '1h 34m'),
      );
      expect(bubble, chatBubble(fact, corner));
      expect(bubble.prop, 'phone');
    });
  });

  group('heads-ups before events, meds and alarms (D48)', () {
    late TestHeadsUps source;

    /// A fresh brain that knows about [source]'s heads-ups.
    Future<void> restart({
      ChatFrequency chats = ChatFrequency.off,
      NudgeTone tone = NudgeTone.cheerful,
    }) async {
      await brain.dispose();
      settings.value = userSettings(chats: chats, tone: tone);
      brain = OjoBrain(
        gate: gate,
        reminders: data.reminders,
        queue: data.deferredQueue,
        quietApps: data.quietApps,
        settings: data.settings,
        clock: clock,
        random: Random(1),
        userSettings: settings,
        headsUps: source,
      );
      await brain.start();
    }

    setUp(() {
      source = TestHeadsUps()
        ..items = [
          HeadsUp(
            key: 'event:1:19',
            kind: HeadsUpKind.event,
            title: 'Group call',
            at: at(19),
            from: at(18),
            until: at(19),
          ),
        ];
    });

    Iterable<String> headsUps() =>
        gate.shownRequests.map((r) => r.text).where((t) => t.contains('📅'));

    Future<void> tickAt(DateTime t) async {
      clock.advance(t.difference(clock.now()));
      await brain.tick();
    }

    test('OJO says it once while the heads-up is open', () async {
      await restart();
      await tickAt(at(17, 59));
      expect(headsUps(), isEmpty);
      await tickAt(at(18, 30));
      expect(headsUps(), ['Group call in 30 min 📅']);
      expect(gate.shownRequests.last.actionLabel, 'Got it!');
      await overlay(OverlayEvent.actionTapped);
      await tickAt(at(18, 31));
      await tickAt(at(18, 45));
      expect(headsUps(), hasLength(1));
    });

    test('chats off or a minimal tone still get heads-ups', () async {
      await restart(chats: ChatFrequency.off, tone: NudgeTone.minimal);
      await tickAt(at(18, 30));
      expect(headsUps(), hasLength(1));
    });

    test(
      'busy (gaming): OJO waits and says it once the phone is free',
      () async {
        await restart();
        gate.phone = gaming;
        await tickAt(at(18, 10));
        expect(headsUps(), isEmpty);
        gate.phone = free;
        await tickAt(at(18, 20));
        expect(headsUps(), ['Group call in 40 min 📅']);
      },
    );

    test('never while another bubble is up', () async {
      await restart();
      await tickAt(at(17, 30));
      await addSoft(ReminderKind.water, interval: 60); // due 18:30
      await tickAt(at(18, 30)); // water and the heads-up both: water first
      expect(gate.shownRequests, hasLength(1));
      expect(headsUps(), isEmpty);
      await overlay(OverlayEvent.actionTapped);
      await tickAt(at(18, 31));
      expect(headsUps(), hasLength(1));
    });

    test('an ignored, snoozed reminder does not hold it up', () async {
      await restart();
      await tickAt(at(17, 30));
      await addSoft(ReminderKind.water, interval: 60); // due 18:30
      await tickAt(at(18, 30)); // water shows
      await overlay(OverlayEvent.retracted); // ignored: snoozed
      await tickAt(at(18, 31));
      expect(headsUps(), ['Group call in 30 min 📅']);
      await overlay(OverlayEvent.retracted);
      // Water comes back after its snooze, as if nothing cut in.
      await tickAt(at(18, 40));
      expect(gate.shownRequests, hasLength(3));
      expect(gate.shownRequests.last.prop, 'cup'); // water's retry
    });

    test('closed before the phone was free: it is dropped', () async {
      await restart();
      gate.phone = gaming;
      await tickAt(at(18, 30));
      gate.phone = free;
      await tickAt(at(19));
      expect(headsUps(), isEmpty);
    });

    test(
      'a heads-up keeps chats away for 20 minutes, like a reminder',
      () async {
        await restart(chats: ChatFrequency.often);
        await tickAt(at(18, 30));
        await overlay(OverlayEvent.actionTapped);
        final shown = gate.shownRequests.length;
        for (var m = 31; m < 50; m++) {
          await tickAt(at(18, m));
          if (gate.shownRequests.length > shown) {
            await overlay(OverlayEvent.retracted);
          }
        }
        expect(gate.shownRequests.length, shown);
      },
    );

    test('the brain without a source has no heads-ups', () async {
      await tickAt(at(18, 30));
      expect(headsUps(), isEmpty);
    });
  });
}

/// Heads-ups the test sets; open ones are returned like the real feed does.
class TestHeadsUps implements HeadsUpSource {
  List<HeadsUp> items = [];
  @override
  Future<List<HeadsUp>> openAt(DateTime now) async => [
    for (final h in items)
      if (h.isOpenAt(now)) h,
  ];
}

/// A Random that always says 0.
class ZeroRandom implements Random {
  @override
  int nextInt(int max) => 0;
  @override
  double nextDouble() => 0;
  @override
  bool nextBool() => false;
}
