import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:wijit/background/brain_runner.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';

import 'support/pretend_game_gate.dart';

/// Proves the checkpoint 7 helper works on a device: Dev 2's brain, driven by
/// [PretendGameGate], shows the real overlay, which retracts by itself.
/// Needs "Display over other apps". Patrol reinstalls the app, which clears it,
/// so the test waits up to 2 min for it: grant it while the test starts with
/// `adb shell appops set com.wijit.wijit SYSTEM_ALERT_WINDOW allow`
/// (or tap it in Settings > Apps > wijit).
/// Run: `patrol test --target patrol_test/pretend_game_gate_smoke_test.dart --device <id>`.
void main() {
  patrolTest('a due water nudge shows on the real overlay and retracts', (
    $,
  ) async {
    final gate = PretendGameGate(MethodChannelContextGate());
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
    final brain = buildOjoBrain(data: data, gate: gate, clock: clock);
    await brain.start();

    final retracted = gate.overlayEvents
        .where((e) => e == OverlayEvent.retracted)
        .first
        .timeout(const Duration(seconds: 20));
    clock.advance(const Duration(minutes: 61));
    final shownAt = DateTime.now();
    await brain.tick();
    await $.pump(const Duration(seconds: 1));
    await retracted;
    final up = DateTime.now().difference(shownAt).inSeconds;
    expect(up, inInclusiveRange(7, 13));

    await brain.dispose();
    await data.close();
  });
}
