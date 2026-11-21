import '../models/timer_entry.dart';

/// Local storage contract for `timers`. Pure Dart (constitution II).
abstract class TimerRepository {
  Future<List<TimerEntry>> getAll();
  Future<TimerEntry?> getById(int id);

  /// Running timers with `endsAt <= now`, ordered ascending by `endsAt` then ID.
  Future<List<TimerEntry>> getDue(DateTime now);

  Future<TimerEntry> create(TimerEntryDraft draft);
  Future<void> update(TimerEntry timer);
  Future<void> delete(int id);
}
