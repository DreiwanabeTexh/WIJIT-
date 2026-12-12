import 'dart:async';
import 'dart:math';

import '../data/models/deferred_nudge.dart';
import '../data/models/reminder.dart';
import '../data/repositories/deferred_queue_repository.dart';
import '../data/repositories/quiet_apps_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../platform/context_gate.dart';
import '../platform/context_snapshot.dart';
import '../platform/nudge_settings.dart';
import '../platform/overlay_request.dart';
import 'clock.dart';
import 'deferred_queue_rules.dart';
import 'heads_up.dart';
import 'ojo_chat.dart';
import 'ojo_dialogue.dart';
import 'ojo_state_machine.dart';
import 'posture.dart';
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
    this._userSettings = const FixedNudgeSettings(NudgeSettings.defaults()),
    this._headsUps = const NoHeadsUps(),
  }) : _random = random ?? Random();

  final ContextGate _gate;
  final ReminderRepository _reminders;
  final DeferredQueueRepository _queue;
  final QuietAppsRepository _quietApps;
  final SettingsRepository _settings;
  final Clock _clock;
  final NudgeSettingsSource _userSettings;

  /// Events, doses and alarms coming up soon (D48).
  final HeadsUpSource _headsUps;

  /// The heads-ups already given, by key: each is said once (in memory only).
  final _saidHeadsUps = <String>{};

  /// One injected source of chance for lines, chats and gaps (constitution II).
  final Random _random;
  late final _dialogue = OjoDialogue(_random);
  late final _chats = ChatPicker(_random);

  /// When OJO may offer his next chat (spec 014 AC3).
  late DateTime _nextChatAt;

  /// The day OJO last gave the nightly recap (D47).
  DateTime? _recapDay;

  /// No chat (the recap included) before this: 20 minutes after a reminder.
  DateTime? _quietUntil;

  /// The user's choices (switches, tone, active hours, poses), read fresh at
  /// every tick so a change in the app applies on the next check (task A).
  NudgeSettings _user = const NudgeSettings.defaults();

  late OjoStateMachine _machine;
  late OverlayCorner _corner;
  StreamSubscription<Object?>? _events;

  /// Consecutive checks that found the phone free (D25).
  int _freeStreak = 0;

  /// When a held nudge last came back; older held ones are passed over (D11).
  DateTime? _lastResurface;

  /// The screen-on time of the session the current screen-time nudge belongs
  /// to; a different one means the phone was locked since (task B, D30).
  DateTime? _screenSession;

  /// From this check's gravity reading: is the user lying down (spec 016)?
  bool _lyingDown = false;

  /// Nudges OJO held for its own reasons (busy, overlay failed): they wait here,
  /// in memory, not in the stored queue (D24).
  final _line = <OjoNudge>[];

  /// Work runs one job at a time, so a tick and a bubble event never interleave.
  Future<void> _work = Future.value();

  /// Completes when the work started so far is finished.
  Future<void> get idle => _work;

  /// Reads the settings and starts listening to the bubble's events. Call once.
  Future<void> start() async {
    final s = await _settings.getSettings();
    _user = await _userSettings.read();
    _corner = s.overlayCorner;
    _nextChatAt = _clock.now().add(_chatGap());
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
    _user = await _userSettings.read();
    // One look at the phone per tick (research R3).
    final snapshot = await _gate.snapshot();
    final reason = await _phoneBusyReason(snapshot);
    _lyingDown = postureOf(snapshot) == Posture.lyingDown;
    if (snapshot.screenOnSince != _screenSession) {
      await _perform(_machine.endScreenSession());
    }
    _freeStreak = reason == null ? _freeStreak + 1 : 0;
    await _queue.purgeExpired(_clock.now()); // D7: stale held nudges go away
    await _perform(_machine.check(reason));
    await _offerLine(reason);
    // D25: a held nudge comes back only after two free checks in a row.
    if (_freeStreak >= 2 && _machine.state == OjoState.idle) {
      await _resurface();
    }
    await _scheduleDue(reason, snapshot.screenOnSince);
    await _offerHeadsUp(reason);
    await _offerChat(reason, snapshot);
  }

  /// AC2: a chat only at the end of a check, after reminders were scheduled,
  /// when OJO is idle, nothing waits in line and the phone was free twice.
  Future<void> _offerChat(
    SuppressionReason? reason,
    ContextSnapshot snapshot,
  ) async {
    final now = _clock.now();
    if (_user.chats == ChatFrequency.off ||
        _user.tone == NudgeTone.minimal || // AC6: minimal means quiet
        reason != null ||
        _freeStreak < 2 ||
        _machine.state != OjoState.idle ||
        _machine.current != null ||
        _line.isNotEmpty) {
      return;
    }
    final quiet = _quietUntil;
    if (quiet != null && now.isBefore(quiet)) return;
    if (_recapDue(now)) {
      // Nothing done yet: try again next check, until 22:00.
      final recap = recapChat(await _doneToday(now));
      if (recap != null) {
        _recapDay = now;
        _nextChatAt = now.add(_chatGap());
        await _showChat(recap);
        return;
      }
    }
    if (now.isBefore(_nextChatAt)) return;
    final chat = _chats.pick(
      now,
      screenOnSince: snapshot.screenOnSince,
      screenOnToday: snapshot.screenOnToday,
      name: _user.name,
    );
    _nextChatAt = now.add(_chatGap());
    if (chat == null) return; // night: try again a gap later
    await _showChat(chat);
  }

  /// D48: a heads-up before an event, dose or alarm, once, when the phone is
  /// free and nothing is on screen. Unlike a chat it ignores the chat switch
  /// and the tone, and it cuts in while a reminder only waits on its snooze.
  /// A busy phone delays it until the thing starts. Afterwards chats keep the
  /// same 20-minute quiet as after a reminder.
  Future<void> _offerHeadsUp(SuppressionReason? reason) async {
    if (reason != null) return;
    final snoozed = _machine.state == OjoState.snoozed;
    final idle =
        _machine.state == OjoState.idle &&
        _machine.current == null &&
        _line.isEmpty;
    if (!snoozed && !idle) return;
    final now = _clock.now();
    for (final headsUp in await _headsUps.openAt(now)) {
      if (!_saidHeadsUps.add(headsUp.key)) continue;
      _keepChatsQuiet(now);
      final nudge = _chatNudge(headsUpChat(headsUp, now));
      await _perform(
        snoozed ? _machine.cutIn(nudge) : _machine.nudgeDue(nudge, null),
      );
      return;
    }
  }

  /// No chat for 20 minutes after [now] (AC2).
  void _keepChatsQuiet(DateTime now) {
    final quiet = now.add(const Duration(minutes: 20));
    _quietUntil = quiet;
    if (quiet.isAfter(_nextChatAt)) _nextChatAt = quiet;
  }

  /// D47: once a day, from 20:00 up to the 22:00 quiet hours.
  bool _recapDue(DateTime now) {
    final last = _recapDay;
    final today =
        last != null &&
        last.year == now.year &&
        last.month == now.month &&
        last.day == now.day;
    return now.hour >= 20 && now.hour < 22 && !today;
  }

  /// How many of each soft reminder the user did since midnight.
  Future<Map<ReminderKind, int>> _doneToday(DateTime now) async {
    final kindOf = {for (final r in await _reminders.getAll()) r.id: r.kind};
    final done = await _reminders.getActedSince(
      DateTime(now.year, now.month, now.day),
    );
    final counts = <ReminderKind, int>{};
    for (final i in done) {
      final kind = kindOf[i.reminderId];
      if (kind != null) counts[kind] = (counts[kind] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> _showChat(OjoChat chat) =>
      _perform(_machine.nudgeDue(_chatNudge(chat), null));

  /// No instance id: a chat is never stored (AC1).
  static OjoNudge _chatNudge(OjoChat chat) => OjoNudge(
    reminderId: 0,
    kind: ReminderKind.custom,
    title: chat.text,
    chat: chat,
  );

  /// AC3: about 2 h (Sometimes) or 45 min (Often), jittered by ±25 %.
  Duration _chatGap() {
    final base = _user.chats == ChatFrequency.often ? 45 : 120;
    final jitter = 0.75 + 0.5 * _random.nextDouble();
    return Duration(seconds: (base * 60 * jitter).round());
  }

  /// Offers the waiting line once OJO is free. A nudge that cannot go yet goes
  /// back in line for the next check, so this never loops.
  Future<void> _offerLine(SuppressionReason? reason) async {
    if (_machine.state != OjoState.idle || _line.isEmpty) return;
    final waiting = [..._line];
    _line.clear();
    for (final nudge in waiting) {
      await _perform(_machine.nudgeDue(nudge, reason));
    }
  }

  /// D8: shows one held nudge (the best one, D12) with a welcome-back line.
  Future<void> _resurface() async {
    final now = _clock.now();
    final all = {for (final r in await _reminders.getAll()) r.id: r};
    final kindOf = {for (final r in all.values) r.id: r.kind};
    // D31: a held nudge outside its reminder's active hours waits, still listed.
    final pending = (await _queue.getPending(now: now)).where((n) {
      final reminder = all[n.reminderId];
      return reminder == null || (_hoursFor(reminder)?.contains(now) ?? true);
    });
    final winner = pickResurface(
      pending.toList(),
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
      message: winner.message,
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
        message: nudge.message,
        reason: reason,
        queuedAt: now,
        expiresAt: expiry,
      ),
    );
    await _setStatus(nudge, ReminderInstanceStatus.suppressed);
  }

  /// The suppression policy's answer for a soft nudge right now (null = free).
  Future<SuppressionReason?> _phoneBusyReason(ContextSnapshot snapshot) async =>
      suppressionReason(
        snapshot: snapshot,
        priority: ReminderPriority.soft,
        quietApps: await _quietApps.getPackageNames(),
        settings: _user,
      );

  /// Asks the scheduler (spec 002) about every enabled reminder.
  Future<void> _scheduleDue(
    SuppressionReason? reason,
    DateTime? screenOnSince,
  ) async {
    final now = _clock.now();
    final enabled = await _reminders.getEnabled();
    final bedtime = enabled
        .where(
          (r) =>
              r.kind == ReminderKind.bedtime &&
              r.priority == ReminderPriority.soft &&
              r.timeOfDayMinutes != null,
        )
        .firstOrNull;
    for (final reminder in enabled) {
      var latest = await _reminders.getLatestInstance(reminder.id);
      if (latest != null && _isLeftover(latest)) {
        // Left open by an earlier run: close it so the reminder is not stuck.
        await _reminders.updateInstanceStatus(
          latest.id,
          ReminderInstanceStatus.dismissed,
          updatedAt: now,
        );
        latest = await _reminders.getLatestInstance(reminder.id);
      }
      final decision = decideSchedule(
        reminder: reminder,
        latest: latest,
        now: now,
        bedtimeMinutes: bedtime?.timeOfDayMinutes,
        activeHours: _hoursFor(reminder),
        screenOnSince: screenOnSince,
      );
      if (decision is Missed) {
        // D22: too old to show; recording it also restarts the rhythm.
        await _reminders.createInstance(
          ReminderInstanceDraft(
            reminderId: reminder.id,
            scheduledFor: decision.scheduledFor,
            status: ReminderInstanceStatus.dismissed,
            updatedAt: now,
          ),
        );
      }
      if (decision is Due) {
        // D30: screen time is never queued or held in line. It waits, with no
        // instance yet, until the phone and OJO are free in the same session.
        if (reminder.kind == ReminderKind.screenTime) {
          if (reason != null || _machine.current != null) continue;
          _screenSession = screenOnSince;
        }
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
          message: reminder.message,
          instanceId: instance.id,
        );
        await _perform(_machine.nudgeDue(nudge, reason));
      }
    }
  }

  /// The reminder's active hours. With none saved, a repeating reminder keeps
  /// the 9:00 to 21:00 the app shows; a timed one (bedtime) has no limit.
  ActiveHours? _hoursFor(Reminder reminder) =>
      _user.activeHoursFor(reminder.id) ??
      (reminder.scheduleType == ReminderScheduleType.interval
          ? defaultActiveHours
          : null);

  /// An open instance that OJO is not handling right now.
  bool _isLeftover(ReminderInstance instance) {
    const open = {
      ReminderInstanceStatus.pending,
      ReminderInstanceStatus.shown,
      ReminderInstanceStatus.snoozed,
    };
    if (!open.contains(instance.status)) return false;
    final inHand = {
      _machine.current?.instanceId,
      for (final n in _line) n.instanceId,
    };
    return !inHand.contains(instance.id);
  }

  /// Carries out what the state machine asked for.
  Future<void> _perform(List<OjoEffect> effects) async {
    for (final effect in effects) {
      final nudge = effect.nudge;
      switch (effect) {
        case ShowBubble(:final retry):
          try {
            await _gate.showOverlay(
              _dialogue.bubbleFor(
                nudge,
                _clock.now(),
                _corner,
                tone: _user.tone,
                pose: _user.poseFor(nudge.reminderId),
                retry: retry,
                spots: _user.spots,
                lyingDown: _lyingDown,
              ),
            );
          } catch (_) {
            // D16: no bubble (for example, the overlay permission was turned off).
            await _perform(_machine.overlayFailed());
            continue;
          }
          if (nudge.chat == null) {
            // AC2: after a real reminder bubble, no chat for 20 minutes.
            _keepChatsQuiet(_clock.now());
          }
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
          if (cause == HoldCause.busyPhone) {
            await _queueHeld(nudge, reason!);
          } else {
            _line.add(nudge); // D24: OJO's own reasons wait in line
          }
        case DropNudge():
          await _setStatus(nudge, ReminderInstanceStatus.dismissed);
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
