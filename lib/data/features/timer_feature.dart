import '../../domain/clock.dart';
import '../models/timer_entry.dart';
import '../repositories/timer_repository.dart';

/// Pure-Dart feature logic for Countdown Timers (Spec 008).
class TimerFeature {
  TimerFeature(this._repo, this._clock);

  final TimerRepository _repo;
  final Clock _clock;

  Future<List<TimerEntry>> listAll() => _repo.getAll();

  /// Live remaining seconds computed from [_clock] when [timer] is running.
  int remainingSecondsFor(TimerEntry timer) {
    if (timer.status != TimerStatus.running || timer.endsAt == null) {
      return timer.remainingSeconds;
    }
    final diff = timer.endsAt!.difference(_clock.now()).inSeconds;
    return diff.clamp(0, timer.durationSeconds);
  }

  Future<TimerEntry> create({
    required String label,
    required int durationSeconds,
  }) => _repo.create(
    TimerEntryDraft(
      label: label,
      durationSeconds: durationSeconds,
      createdAt: _clock.now(),
    ),
  );

  Future<TimerEntry> edit(int id, {String? label, int? durationSeconds}) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('TimerEntry $id does not exist');
    }
    final newDuration = durationSeconds ?? existing.durationSeconds;
    final resetTiming =
        durationSeconds != null && durationSeconds != existing.durationSeconds;
    final updated = existing.copyWith(
      label: label ?? existing.label,
      durationSeconds: newDuration,
      remainingSeconds: resetTiming ? newDuration : existing.remainingSeconds,
      status: resetTiming ? TimerStatus.idle : existing.status,
      startedAt: resetTiming ? null : existing.startedAt,
      endsAt: resetTiming ? null : existing.endsAt,
      updatedAt: _clock.now(),
    );
    await _repo.update(updated);
    return updated;
  }

  Future<TimerEntry> start(int id) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('TimerEntry $id does not exist');
    }
    final now = _clock.now();
    final remaining = existing.remainingSeconds > 0
        ? existing.remainingSeconds
        : existing.durationSeconds;
    final updated = existing.copyWith(
      status: TimerStatus.running,
      remainingSeconds: remaining,
      startedAt: now,
      endsAt: now.add(Duration(seconds: remaining)),
      updatedAt: now,
    );
    await _repo.update(updated);
    return updated;
  }

  Future<TimerEntry> pause(int id) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('TimerEntry $id does not exist');
    }
    if (existing.status != TimerStatus.running) return existing;
    final now = _clock.now();
    final remaining = remainingSecondsFor(existing);
    final updated = existing.copyWith(
      status: remaining == 0 ? TimerStatus.completed : TimerStatus.paused,
      remainingSeconds: remaining,
      endsAt: null,
      updatedAt: now,
    );
    await _repo.update(updated);
    return updated;
  }

  Future<TimerEntry> reset(int id) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('TimerEntry $id does not exist');
    }
    final updated = existing.copyWith(
      status: TimerStatus.idle,
      remainingSeconds: existing.durationSeconds,
      startedAt: null,
      endsAt: null,
      updatedAt: _clock.now(),
    );
    await _repo.update(updated);
    return updated;
  }

  Future<TimerEntry> complete(int id) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('TimerEntry $id does not exist');
    }
    final updated = existing.copyWith(
      status: TimerStatus.completed,
      remainingSeconds: 0,
      endsAt: null,
      updatedAt: _clock.now(),
    );
    await _repo.update(updated);
    return updated;
  }

  /// Running timers whose `endsAt <= clock.now()`.
  Future<List<TimerEntry>> getDue() => _repo.getDue(_clock.now());

  /// Marks every currently due running timer as `completed` and returns them.
  Future<List<TimerEntry>> completeDueTimers() async {
    final due = await getDue();
    final completed = <TimerEntry>[];
    for (final timer in due) {
      completed.add(await complete(timer.id));
    }
    return List<TimerEntry>.unmodifiable(completed);
  }

  Future<void> delete(int id) => _repo.delete(id);
}
