import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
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
}
