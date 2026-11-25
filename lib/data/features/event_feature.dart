import '../../domain/clock.dart';
import '../models/schedule_event.dart';
import '../repositories/event_repository.dart';

/// Pure-Dart feature logic for Events including yearly Birthdays (Spec 008).
class EventFeature {
  EventFeature(this._repo, this._clock);

  final EventRepository _repo;
  final Clock _clock;

  Future<List<ScheduleEvent>> listAll() => _repo.getAll();

  Future<List<ScheduleEvent>> listBirthdays() async {
    final all = await _repo.getAll();
    return List<ScheduleEvent>.unmodifiable(all.where((e) => e.isBirthday));
  }

  Future<ScheduleEvent> create({
    required String title,
    required DateTime eventDate,
    String description = '',
    bool isBirthday = false,
    bool? isAllDay,
    bool? recurYearly,
    int remindBeforeMinutes = 60,
    bool enabled = true,
  }) => _repo.create(
    ScheduleEventDraft(
      title: title,
      description: description,
      eventDate: eventDate,
      isBirthday: isBirthday,
      isAllDay: isAllDay,
      recurYearly: recurYearly,
      remindBeforeMinutes: remindBeforeMinutes,
      enabled: enabled,
      createdAt: _clock.now(),
    ),
  );

  Future<void> edit(ScheduleEvent event) =>
      _repo.update(event.copyWith(updatedAt: _clock.now()));

  /// Acknowledges the active or next occurrence of [id] so `getDue()` stops
  /// re-firing it inside the current lead window.
  Future<void> acknowledgeDueOccurrence(int id) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('ScheduleEvent $id does not exist');
    }
    final now = _clock.now();
    final occurrence =
        existing.nextOccurrenceOnOrAfter(now) ?? existing.eventDate;
    await _repo.acknowledgeOccurrence(id, occurrence, updatedAt: now);
  }

  Future<void> delete(int id) => _repo.delete(id);

  /// Upcoming enabled events and yearly birthdays within `[now, now + horizon]`.
  Future<List<ScheduleEvent>> getUpcoming({
    Duration horizon = const Duration(days: 30),
  }) {
    final now = _clock.now();
    return _repo.getUpcoming(now, now.add(horizon));
  }

  /// Enabled events/birthdays whose active `[occ - remindBeforeMinutes, occ]`
  /// lead window contains `clock.now()`.
  Future<List<ScheduleEvent>> getDue() => _repo.getDue(_clock.now());
}
