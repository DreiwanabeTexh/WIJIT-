import '../models/timer_entry.dart';
import '../repositories/timer_repository.dart';

/// Pure-Dart in-memory fake for [TimerRepository].
class InMemoryTimerRepository implements TimerRepository {
  InMemoryTimerRepository({Iterable<TimerEntry> initialTimers = const []}) {
    for (final timer in initialTimers) {
      _timers[timer.id] = timer;
      if (timer.id >= _nextId) _nextId = timer.id + 1;
    }
  }

  final Map<int, TimerEntry> _timers = {};
  int _nextId = 1;

  @override
  Future<List<TimerEntry>> getAll() async {
    final list = _timers.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(list);
  }

  @override
  Future<TimerEntry?> getById(int id) async => _timers[id];

  @override
  Future<List<TimerEntry>> getDue(DateTime now) async {
    final due =
        _timers.values
            .where(
              (t) =>
                  t.status == TimerStatus.running &&
                  t.endsAt != null &&
                  !t.endsAt!.isAfter(now),
            )
            .toList()
          ..sort((a, b) {
            final cmp = a.endsAt!.compareTo(b.endsAt!);
            return cmp != 0 ? cmp : a.id.compareTo(b.id);
          });
    return List.unmodifiable(due);
  }

  @override
  Future<TimerEntry> create(TimerEntryDraft draft) async {
    final timer = TimerEntry(
      id: _nextId++,
      label: draft.label,
      durationSeconds: draft.durationSeconds,
      remainingSeconds: draft.remainingSeconds,
      status: draft.status,
      startedAt: draft.startedAt,
      endsAt: draft.endsAt,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
    _timers[timer.id] = timer;
    return timer;
  }

  @override
  Future<void> update(TimerEntry timer) async {
    if (!_timers.containsKey(timer.id)) {
      throw StateError('TimerEntry ${timer.id} does not exist');
    }
    _timers[timer.id] = timer;
  }

  @override
  Future<void> delete(int id) async {
    _timers.remove(id);
  }
}
