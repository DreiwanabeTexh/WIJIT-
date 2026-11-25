import '../models/schedule_event.dart';
import '../repositories/event_repository.dart';

/// Pure-Dart in-memory fake for [EventRepository].
class InMemoryEventRepository implements EventRepository {
  InMemoryEventRepository({Iterable<ScheduleEvent> initialEvents = const []}) {
    for (final event in initialEvents) {
      _events[event.id] = event;
      if (event.id >= _nextId) _nextId = event.id + 1;
    }
  }

  final Map<int, ScheduleEvent> _events = {};
  int _nextId = 1;

  @override
  Future<List<ScheduleEvent>> getAll() async {
    final list = _events.values.toList()
      ..sort((a, b) {
        final cmp = a.eventDate.compareTo(b.eventDate);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    return List.unmodifiable(list);
  }

  @override
  Future<ScheduleEvent?> getById(int id) async => _events[id];

  @override
  Future<List<ScheduleEvent>> getUpcoming(DateTime from, DateTime to) async {
    final matches = <(ScheduleEvent, DateTime)>[];
    for (final event in _events.values) {
      if (!event.enabled) continue;
      final occ = event.nextOccurrenceOnOrAfter(from);
      if (occ != null && !occ.isAfter(to)) {
        matches.add((event, occ));
      }
    }
    matches.sort((a, b) {
      final cmp = a.$2.compareTo(b.$2);
      return cmp != 0 ? cmp : a.$1.id.compareTo(b.$1.id);
    });
    return List.unmodifiable(matches.map((pair) => pair.$1));
  }

  @override
  Future<List<ScheduleEvent>> getDue(DateTime now) async {
    final matches = <(ScheduleEvent, DateTime)>[];
    for (final event in _events.values) {
      if (!event.isDueAt(now)) continue;
      final occ = event.nextOccurrenceOnOrAfter(now)!;
      matches.add((event, occ));
    }
    matches.sort((a, b) {
      final cmp = a.$2.compareTo(b.$2);
      return cmp != 0 ? cmp : a.$1.id.compareTo(b.$1.id);
    });
    return List.unmodifiable(matches.map((pair) => pair.$1));
  }

  @override
  Future<ScheduleEvent> create(ScheduleEventDraft draft) async {
    final event = ScheduleEvent(
      id: _nextId++,
      title: draft.title,
      description: draft.description,
      eventDate: draft.eventDate,
      isBirthday: draft.isBirthday,
      isAllDay: draft.isAllDay,
      recurYearly: draft.recurYearly,
      remindBeforeMinutes: draft.remindBeforeMinutes,
      enabled: draft.enabled,
      acknowledgedOccurrence: draft.acknowledgedOccurrence,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
    _events[event.id] = event;
    return event;
  }

  @override
  Future<void> update(ScheduleEvent event) async {
    if (!_events.containsKey(event.id)) {
      throw StateError('ScheduleEvent ${event.id} does not exist');
    }
    _events[event.id] = event;
  }

  @override
  Future<void> acknowledgeOccurrence(
    int id,
    DateTime occurrence, {
    required DateTime updatedAt,
  }) async {
    final existing = _events[id];
    if (existing == null) {
      throw StateError('ScheduleEvent $id does not exist');
    }
    _events[id] = existing.copyWith(
      acknowledgedOccurrence: occurrence,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<void> delete(int id) async {
    _events.remove(id);
  }
}
