import 'dart:async';

import '../domain/clock.dart';
import 'alarm_event.dart';
import 'alarm_request.dart';
import 'alarm_scheduler.dart';

/// Test double: keeps alarms in memory and lets a test make them ring. Pure Dart, no device.
class FakeAlarmScheduler implements AlarmScheduler {
  FakeAlarmScheduler(this._clock);

  /// Same snooze length as the native side.
  static const snoozeDuration = Duration(minutes: 5);

  final Clock _clock;
  final Map<int, AlarmRequest> _pending = {};
  final _events = StreamController<AlarmEvent>.broadcast();

  /// The last alarm that rang, kept so [snooze] can put it back.
  final Map<int, AlarmRequest> _rang = {};

  @override
  Future<void> schedule(AlarmRequest request) async {
    if (!request.at.isAfter(_clock.now())) throw const AlarmRefused('time_in_past');
    _pending[request.id] = request;
  }

  @override
  Future<void> cancel(int id) async {
    _pending.remove(id);
  }

  @override
  Future<List<AlarmRequest>> pending() async {
    final list = _pending.values.toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return list;
  }

  @override
  Stream<AlarmEvent> get events => _events.stream;

  /// Simulate the alarm ringing.
  void fire(int id) {
    final request = _pending.remove(id);
    if (request != null) _rang[id] = request;
    _events.add(AlarmEvent(id, AlarmEventType.rang));
  }

  /// Simulate the user pressing Stop.
  void stop(int id) => _events.add(AlarmEvent(id, AlarmEventType.stopped));

  /// Simulate the user pressing Snooze: the alarm comes back [snoozeDuration] later.
  void snooze(int id) {
    final request = _rang[id] ?? _pending[id];
    if (request != null) {
      _pending[id] = AlarmRequest(
        id: id,
        at: _clock.now().add(snoozeDuration),
        title: request.title,
        message: request.message,
        kind: request.kind,
      );
    }
    _events.add(AlarmEvent(id, AlarmEventType.snoozed));
  }
}
