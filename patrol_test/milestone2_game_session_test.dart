import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:wijit/background/brain_runner.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/platform/nudge_settings.dart';
import 'package:wijit/platform/overlay_event.dart';
import 'package:wijit/platform/overlay_request.dart';

import 'support/pretend_game_gate.dart';

/// Milestone 2 exit (checkpoint 7, spec 006 SC-001/SC-002): zero soft bubbles
/// while a game is in front, then the held nudge comes back once, after the
/// game, with the welcome-back line (D8, D25).
///
/// Uses the real overlay over the emulator; only the "is a game in front" fact
/// is pretended (see [PretendGameGate]). The test calls `brain.tick()` itself,
/// so "Keep OJO running" and the clock trick are not needed.
///
/// Needs "Display over other apps". Patrol reinstalls the app, which clears it,
/// so the test waits up to 2 min: grant it while the test starts with
/// `adb shell appops set com.wijit.wijit SYSTEM_ALERT_WINDOW allow`.
/// Run: `patrol test --target patrol_test/milestone2_game_session_test.dart --device <id>`.
void main() {
  patrolTest('no soft nudge during a game; the held nudge shows after it', (
    $,
  ) async {
    final gate = _RecordingGate();
    for (var i = 0; i < 120 && !await gate.hasOverlayPermission(); i++) {
      await $.pump(const Duration(seconds: 1));
    }
    expect(await gate.hasOverlayPermission(), isTrue, reason: 'grant it');

    final clock = FakeClock(DateTime(2026, 12, 8, 10));
    final data = WijitData.inMemory();
    await data.reminders.create(
      ReminderDraft(
        title: 'Water',
        kind: ReminderKind.water,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.interval,
        intervalMinutes: 60,
        createdAt: clock.now(),
      ),
    );
    // Pinned to the app's defaults (Gaming Gate on, cheerful), so a saved
    // settings file on the device cannot change the result.
    final brain = buildOjoBrain(
      data: data,
      gate: gate,
      clock: clock,
      userSettings: const FixedNudgeSettings(NudgeSettings.defaults()),
    );
    await brain.start();
    final events = <OverlayEvent>[];
    final sub = gate.overlayEvents.listen(events.add);

    // 1. A game is in front when water comes due: OJO stays quiet.
    gate.gaming = true;
    clock.advance(const Duration(minutes: 61));
    await brain.tick();
    final held = await data.deferredQueue.getPending();
    expect(held, hasLength(1), reason: 'water is held in the queue');
    expect(held.single.reason, SuppressionReason.game);

    // 2. Still gaming a minute later: still quiet. Wait longer than a bubble
    //    would stay up (8-12 s), so any bubble would have sent an event.
    clock.advance(const Duration(minutes: 1));
    await brain.tick();
    await $.pump(const Duration(seconds: 13));
    expect(gate.shown, isEmpty, reason: 'zero soft bubbles during the game');
    expect(events, isEmpty, reason: 'no bubble on screen during the game');

    // 3. The game ends. First free check: nothing yet (D25).
    gate.gaming = false;
    clock.advance(const Duration(minutes: 1));
    await brain.tick();
    expect(gate.shown, isEmpty, reason: 'first free check waits');

    // 4. Second free check: one welcome-back bubble, which retracts by itself.
    final retracted = gate.overlayEvents
        .where((e) => e == OverlayEvent.retracted)
        .first
        .timeout(const Duration(seconds: 20));
    clock.advance(const Duration(minutes: 1));
    final shownAt = DateTime.now();
    await brain.tick();
    expect(gate.shown, hasLength(1), reason: 'exactly one bubble after');
    final bubble = gate.shown.single;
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

    await $.pump(const Duration(seconds: 1));
    await retracted;
    final up = DateTime.now().difference(shownAt).inSeconds;
    expect(up, inInclusiveRange(7, 13));

    await sub.cancel();
    await brain.dispose();
    await data.close();
  });
}

/// [PretendGameGate] that also remembers every bubble the brain asked for.
class _RecordingGate extends PretendGameGate {
  _RecordingGate() : super(MethodChannelContextGate());

  final shown = <OverlayRequest>[];

  @override
  Future<void> showOverlay(OverlayRequest request) {
    shown.add(request);
    return super.showOverlay(request);
  }
}
