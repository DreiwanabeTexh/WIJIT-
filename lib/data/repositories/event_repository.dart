import '../models/schedule_event.dart';

/// Local storage contract for `events` (including yearly birthdays).
/// Pure Dart (constitution II).
abstract class EventRepository {
  Future<List<ScheduleEvent>> getAll();
  Future<ScheduleEvent?> getById(int id);

  /// Enabled events (including yearly birthdays) whose next occurrence on or
  /// after [from] is on or before [to], ordered ascending by occurrence then ID.
  Future<List<ScheduleEvent>> getUpcoming(DateTime from, DateTime to);

  /// Enabled events whose active lead-time window
  /// `[occurrence - remindBeforeMinutes, occurrence]` contains [now].
  Future<List<ScheduleEvent>> getDue(DateTime now);

  Future<ScheduleEvent> create(ScheduleEventDraft draft);
  Future<void> update(ScheduleEvent event);

  /// Records that a specific [occurrence] of event [id] has been acknowledged
  /// so `getDue` does not repeatedly fire it during its lead-time window.
  Future<void> acknowledgeOccurrence(
    int id,
    DateTime occurrence, {
    required DateTime updatedAt,
  });

  Future<void> delete(int id);
}
