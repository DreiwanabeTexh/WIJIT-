import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/domain/ojo_brain.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/fake_context_gate.dart';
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

late FakeClock clock;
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
    brain = OjoBrain(
      gate: gate,
      reminders: data.reminders,
      queue: data.deferredQueue,
      quietApps: data.quietApps,
      settings: data.settings,
      clock: clock,
      random: Random(1),
    );
    await brain.start();
  });

  tearDown(() => brain.dispose());

  group('the everyday loop (US3, FR-006)', () {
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
        expect(bubble.pose, 'peek');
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

        await overlay(OverlayEvent.retracted);
        expect(await statusOf(water), ReminderInstanceStatus.retracted);
      },
    );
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

    test('water, stretch and bedtime held: only water comes back, the others stay listed', () async {
      await addSoft(ReminderKind.stretch, interval: 45);
      await addSoft(ReminderKind.bedtime, time: 10 * 60);
      await addSoft(ReminderKind.water, interval: 60);
      gate.phone = gaming;
      clock.advance(const Duration(minutes: 60)); // 10:00: all three due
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
      expect(gate.shownRequests, hasLength(1), reason: 'passed over: no peek');
      expect(await data.deferredQueue.getPending(), hasLength(2), reason: 'still listed');
    });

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
}
