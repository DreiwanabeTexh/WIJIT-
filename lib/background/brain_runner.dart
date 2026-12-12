import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/features/heads_up_feed.dart';
import '../data/wijit_data.dart';
import '../domain/clock.dart';
import '../domain/ojo_brain.dart';
import '../platform/context_gate.dart';
import '../platform/nudge_settings.dart';
import '../platform/retract_stamping_gate.dart';
import '../ui/app/ui_prefs.dart';

/// Builds Dev 2's brain (spec 006) from the shared data and the phone bridge.
/// [userSettings] defaults to the app's saved settings file, read on every check.
OjoBrain buildOjoBrain({
  required WijitData data,
  required ContextGate gate,
  Clock clock = const SystemClock(),
  NudgeSettingsSource? userSettings,
}) => OjoBrain(
  // The brain builds its bubbles in lib/domain/; the gate adds the user's
  // auto-retract time to each one on its way to the overlay.
  gate: RetractStampingGate(
    gate,
    () async => (await data.settings.getSettings()).retractSeconds,
  ),
  reminders: data.reminders,
  queue: data.deferredQueue,
  quietApps: data.quietApps,
  settings: data.settings,
  clock: clock,
  userSettings: userSettings ?? StoredNudgeSettings(),
  // D48: heads-ups before events, doses and alarms.
  headsUps: HeadsUpFeed(
    reminders: data.reminders,
    meds: data.meds,
    events: data.events,
  ),
);

/// Runs the brain while background mode is on: `start()` once, one check right
/// away, then one every [interval] (30 s, from the brain contract: the
/// welcome-back nudge needs two free checks, so it arrives within about a
/// minute). A failing check is logged and the next one still runs.
class BrainRunner {
  BrainRunner({
    required this._start,
    required this._tick,
    required this._dispose,
    this.interval = const Duration(seconds: 30),
  });

  BrainRunner.forBrain(
    OjoBrain brain, {
    Duration interval = const Duration(seconds: 30),
  }) : this(
         start: brain.start,
         tick: brain.tick,
         dispose: brain.dispose,
         interval: interval,
       );

  final Future<void> Function() _start;
  final Future<void> Function() _tick;
  final Future<void> Function() _dispose;
  final Duration interval;
  Timer? _timer;
  bool _checking = false;

  Future<void> start() async {
    await _start();
    await _check();
    _timer = Timer.periodic(interval, (_) => _check());
  }

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    await _dispose();
  }

  Future<void> _check() async {
    if (_checking) return; // a slow check never overlaps the next
    _checking = true;
    try {
      await _tick();
    } catch (e) {
      // Type only: never log reminder contents (privacy).
      debugPrint('BG_BRAIN_TICK_FAILED ${e.runtimeType}');
    } finally {
      _checking = false;
    }
  }
}
