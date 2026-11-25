import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_event_repository.dart';
import '../../data/features/event_feature.dart';
import '../../data/models/schedule_event.dart';
import '../../data/repositories/event_repository.dart';
import '../../domain/clock.dart';

/// Screen contract for Events including birthdays (Spec 008).
abstract class EventsViewModel extends ChangeNotifier {
  List<ScheduleEvent> get events;
  List<ScheduleEvent> get birthdays;
  bool get birthdaysOnly;
  List<ScheduleEvent> get visibleEvents => birthdaysOnly ? birthdays : events;
  bool get isLoading;
  String? get errorMessage;

  List<ScheduleEvent> upcomingEvents({
    Duration horizon = const Duration(days: 30),
  });
  bool isDueNow(ScheduleEvent event);

  Future<void> refresh();
  void setBirthdaysOnly(bool value);
  Future<ScheduleEvent> addEvent({
    required String title,
    required DateTime eventDate,
    String description = '',
    bool isBirthday = false,
    bool? isAllDay,
    bool? recurYearly,
    int remindBeforeMinutes = 60,
  });
  Future<void> editEvent(ScheduleEvent event);
  Future<void> acknowledgeEvent(int eventId);
  Future<void> deleteEvent(int eventId);
  void clearError();
}

/// Real repository-backed [EventsViewModel] delegating to [EventFeature].
class RepositoryEventsViewModel extends EventsViewModel {
  RepositoryEventsViewModel(
    EventRepository repo, {
    Clock? clock,
    List<ScheduleEvent> initialEvents = const [],
  }) : _clock = clock ?? const SystemClock(),
       _feature = EventFeature(repo, clock ?? const SystemClock()),
       _events = List<ScheduleEvent>.unmodifiable(_sort(initialEvents));

  final Clock _clock;
  final EventFeature _feature;
  List<ScheduleEvent> _events;
  bool _birthdaysOnly = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<ScheduleEvent> get events => _events;

  @override
  List<ScheduleEvent> get birthdays =>
      List<ScheduleEvent>.unmodifiable(_events.where((e) => e.isBirthday));

  @override
  bool get birthdaysOnly => _birthdaysOnly;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  List<ScheduleEvent> upcomingEvents({
    Duration horizon = const Duration(days: 30),
  }) {
    final now = _clock.now();
    final until = now.add(horizon);
    final matches = <(ScheduleEvent, DateTime)>[];
    for (final event in _events) {
      if (!event.enabled) continue;
      final occ = event.nextOccurrenceOnOrAfter(now);
      if (occ != null && !occ.isAfter(until)) {
        matches.add((event, occ));
      }
    }
    matches.sort((a, b) {
      final cmp = a.$2.compareTo(b.$2);
      return cmp != 0 ? cmp : a.$1.id.compareTo(b.$1.id);
    });
    return List<ScheduleEvent>.unmodifiable(matches.map((p) => p.$1));
  }

  @override
  bool isDueNow(ScheduleEvent event) => event.isDueAt(_clock.now());

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _events = await _feature.listAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void setBirthdaysOnly(bool value) {
    if (_birthdaysOnly == value) return;
    _birthdaysOnly = value;
    notifyListeners();
  }

  @override
  Future<ScheduleEvent> addEvent({
    required String title,
    required DateTime eventDate,
    String description = '',
    bool isBirthday = false,
    bool? isAllDay,
    bool? recurYearly,
    int remindBeforeMinutes = 60,
  }) async {
    _errorMessage = null;
    try {
      final created = await _feature.create(
        title: title,
        eventDate: eventDate,
        description: description,
        isBirthday: isBirthday,
        isAllDay: isAllDay,
        recurYearly: recurYearly,
        remindBeforeMinutes: remindBeforeMinutes,
      );
      _events = await _feature.listAll();
      notifyListeners();
      return created;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid event';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> editEvent(ScheduleEvent event) async {
    _errorMessage = null;
    await _feature.edit(event);
    _events = await _feature.listAll();
    notifyListeners();
  }

  @override
  Future<void> acknowledgeEvent(int eventId) async {
    _errorMessage = null;
    try {
      await _feature.acknowledgeDueOccurrence(eventId);
    } on StateError {
      return;
    }
    _events = await _feature.listAll();
    notifyListeners();
  }

  @override
  Future<void> deleteEvent(int eventId) async {
    _errorMessage = null;
    await _feature.delete(eventId);
    _events = await _feature.listAll();
    notifyListeners();
  }

  static List<ScheduleEvent> _sort(Iterable<ScheduleEvent> items) {
    final list = items.toList()
      ..sort((a, b) {
        final cmp = a.eventDate.compareTo(b.eventDate);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
    return list;
  }
}

/// Checkpoint 1 fake implementation for Assets 1's Events screen.
class FakeEventsViewModel extends RepositoryEventsViewModel {
  factory FakeEventsViewModel({
    Clock? clock,
    bool seeded = true,
    List<ScheduleEvent>? initialEvents,
  }) {
    final activeClock = clock ?? const SystemClock();
    final seed =
        initialEvents ??
        (seeded ? _defaultEvents(activeClock.now()) : const []);
    return FakeEventsViewModel._(
      InMemoryEventRepository(initialEvents: seed),
      clock: activeClock,
      initialEvents: seed,
    );
  }

  FakeEventsViewModel._(super.repo, {super.clock, super.initialEvents});

  static List<ScheduleEvent> _defaultEvents(DateTime now) => [
    ScheduleEvent(
      id: 1,
      title: 'Project demo rehearsal',
      description: 'Run through the OJO suppression flow',
      eventDate: now.add(const Duration(days: 5)),
      remindBeforeMinutes: 60,
      createdAt: now,
      updatedAt: now,
    ),
    ScheduleEvent(
      id: 2,
      title: 'Best friend birthday',
      description: 'Send a greeting early!',
      eventDate: DateTime(
        now.year,
        now.month,
        now.day,
        9,
        0,
      ).add(const Duration(days: 14)),
      isBirthday: true,
      isAllDay: true,
      recurYearly: true,
      remindBeforeMinutes: 120,
      createdAt: now,
      updatedAt: now,
    ),
  ];
}
