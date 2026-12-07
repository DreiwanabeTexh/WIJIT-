import 'dart:async';
import 'dart:math';

import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';
import '../data/repositories/deferred_queue_repository.dart';
import '../data/repositories/quiet_apps_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../platform/context_gate.dart';
import '../platform/overlay_request.dart';
import 'clock.dart';
import 'deferred_queue_rules.dart';
import 'ojo_dialogue.dart';
import 'ojo_state_machine.dart';
import 'reminder_scheduler.dart';
import 'suppression_policy.dart';

/// OJO's brain (spec 006): ties the scheduler, the suppression policy, the state
/// machine and the dialogue to the phone and the stored data.
///
/// Dev 1 runs it in `backgroundMain`: `start()` once, then `tick()` every 30-60 s.
class OjoBrain {
  OjoBrain({
    required this._gate,
    required this._reminders,
    required this._queue,
    required this._quietApps,
    required this._settings,
    required this._clock,
    Random? random,
  }) : _dialogue = OjoDialogue(random ?? Random());

  final ContextGate _gate;
  final ReminderRepository _reminders;
  final DeferredQueueRepository _queue;
  final QuietAppsRepository _quietApps;
  final SettingsRepository _settings;
  final Clock _clock;
  final OjoDialogue _dialogue;

  late OjoStateMachine _machine;
  late OverlayCorner _corner;
  StreamSubscription<Object?>? _events;

  /// Consecutive checks that found the phone free (D25).
  int _freeStreak = 0;

  /// When a held nudge last came back; older held ones are passed over (D11).
  DateTime? _lastResurface;

  /// Work runs one job at a time, so a tick and a bubble event never interleave.
  Future<void> _work = Future.value();

  /// Completes when the work started so far is finished.
  Future<void> get idle => _work;

  /// Reads the settings and starts listening to the bubble's events. Call once.
  Future<void> start() async {
    final s = await _settings.getSettings();
    _corner = s.overlayCorner;
    _machine = OjoStateMachine(
      clock: _clock,
      retractSeconds: s.retractSeconds,
      snoozeMinutes: s.defaultSnoozeMinutes,
    );
    _events = _gate.overlayEvents.listen(
      (event) => _serial(() => _perform(_machine.overlayEvent(event))),
    );
  }

  /// One check: called by Dev 1's timer.
  Future<void> tick() => _serial(_tick);

  /// Stops listening and waits for running work.
  Future<void> dispose() async {
    await _events?.cancel();
    await _work;
  }

  Future<void> _serial(Future<void> Function() job) {
    final next = _work.then((_) => job());
    _work = next.catchError((Object _) {});
    return next;
  }

  Future<void> _tick() async {
    // One look at the phone per tick (research R3).
    final reason = await _phoneBusyReason();
    _freeStreak = reason == null ? _freeStreak + 1 : 0;
    await _queue.purgeExpired(_clock.now()); // D7: stale held nudges go away
    await _perform(_machine.check(reason));
    // D25: a held nudge comes back only after two free checks in a row.
    if (_freeStreak >= 2 && _machine.state == OjoState.idle) {
      await _resurface();
    }
    await _scheduleDue(reason);
  }

  /// D8: shows one held nudge (the best one, D12) with a welcome-back line.
  Future<void> _resurface() async {
    final now = _clock.now();
    final kindOf = {for (final r in await _reminders.getAll()) r.id: r.kind};
    final winner = pickResurface(
      await _queue.getPending(now: now),
      kindOf,
      queuedAfter: _lastResurface,
    );
    if (winner == null) return;
    await _queue.markResurfaced(winner.id, now);
    _lastResurface = now;
    final nudge = OjoNudge(
      reminderId: winner.reminderId,
      kind: kindOf[winner.reminderId] ?? ReminderKind.custom,
      title: winner.title,
      welcomeBack: true,
      instanceId: winner.instanceId,
    );
    await _perform(_machine.nudgeDue(nudge, null));
  }

  /// Stores a nudge held because the phone was busy, with its expiry (D7).
  Future<void> _queueHeld(OjoNudge nudge, SuppressionReason reason) async {
    final now = _clock.now();
    final reminder = await _reminders.getById(nudge.reminderId);
    final latest = await _reminders.getLatestInstance(nudge.reminderId);
    final expiry = reminder == null
        ? null
        : heldExpiry(
            reminder: reminder,
            scheduledFor: latest?.scheduledFor ?? now,
            heldAt: now,
          );
    if (expiry == null) {
      await _setStatus(nudge, ReminderInstanceStatus.dismissed);
      return;
    }
    await _queue.enqueue(
      DeferredNudgeDraft(
        reminderId: nudge.reminderId,
        instanceId: nudge.instanceId,
        title: nudge.title,
        reason: reason,
        queuedAt: now,
        expiresAt: expiry,
      ),
    );
    await _setStatus(nudge, ReminderInstanceStatus.suppressed);
  }

  /// The suppression policy's answer for a soft nudge right now (null = free).
  Future<SuppressionReason?> _phoneBusyReason() async => suppressionReason(
    snapshot: await _gate.snapshot(),
    priority: ReminderPriority.soft,
    quietApps: await _quietApps.getPackageNames(),
  );

  /// Asks the scheduler (spec 002) about every enabled reminder.
  Future<void> _scheduleDue(SuppressionReason? reason) async {
    final now = _clock.now();
    final enabled = await _reminders.getEnabled();
    for (final reminder in enabled) {
      final decision = decideSchedule(
        reminder: reminder,
        latest: await _reminders.getLatestInstance(reminder.id),
        now: now,
      );
      if (decision is Due) {
        final instance = await _reminders.createInstance(
          ReminderInstanceDraft(
            reminderId: reminder.id,
            scheduledFor: decision.scheduledFor,
            updatedAt: now,
          ),
        );
        final nudge = OjoNudge(
          reminderId: reminder.id,
          kind: reminder.kind,
          title: reminder.title,
          instanceId: instance.id,
        );
        await _perform(_machine.nudgeDue(nudge, reason));
      }
    }
  }

  /// Carries out what the state machine asked for.
  Future<void> _perform(List<OjoEffect> effects) async {
    for (final effect in effects) {
      final nudge = effect.nudge;
      switch (effect) {
        case ShowBubble():
          await _gate.showOverlay(
            _dialogue.bubbleFor(nudge, _clock.now(), _corner),
          );
          await _setStatus(nudge, ReminderInstanceStatus.shown);
          await _perform(_machine.overlayShown());
        case NudgeActed():
          await _setStatus(
            nudge,
            ReminderInstanceStatus.acted,
            actedAt: _clock.now(),
          );
        case NudgeSnoozed(:final until):
          await _setStatus(
            nudge,
            ReminderInstanceStatus.snoozed,
            snoozedUntil: until,
          );
        case NudgeRetracted():
          await _setStatus(nudge, ReminderInstanceStatus.retracted);
        case HoldNudge(:final reason, :final cause):
          if (cause == HoldCause.busyPhone) await _queueHeld(nudge, reason!);
        case DropNudge():
          break;
      }
    }
  }

  Future<void> _setStatus(
    OjoNudge nudge,
    ReminderInstanceStatus status, {
    DateTime? actedAt,
    DateTime? snoozedUntil,
  }) async {
    final id = nudge.instanceId;
    if (id == null) return;
    await _reminders.updateInstanceStatus(
      id,
      status,
      actedAt: actedAt,
      snoozedUntil: snoozedUntil,
      updatedAt: _clock.now(),
    );
  }
}
