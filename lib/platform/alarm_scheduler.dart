import 'alarm_event.dart';
import 'alarm_request.dart';

/// Why an alarm could not be scheduled (for example `time_in_past`). Pure Dart.
class AlarmRefused implements Exception {
  const AlarmRefused(this.reason);

  final String reason;

  @override
  String toString() => 'AlarmRefused($reason)';
}

/// Rings alarms and medication reminders on time with the app closed (spec 012).
/// Kotlin rings and reports; the app (Dev 2/Dev 3 logic) decides which alarms exist and
/// schedules the next occurrence of repeating ones when it sees `rang`. Tests use
/// `FakeAlarmScheduler`.
abstract class AlarmScheduler {
  /// Schedules [request]; the same id replaces an earlier alarm. Throws [AlarmRefused] when
  /// it cannot (for example the time is in the past).
  Future<void> schedule(AlarmRequest request);

  Future<void> cancel(int id);

  /// Alarms still waiting to ring, soonest first.
  Future<List<AlarmRequest>> pending();

  /// Rang, stopped or snoozed (delivered while the app or the background service is running).
  Stream<AlarmEvent> get events;
}
