import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_timer_repository.dart';
import '../../data/models/timer_entry.dart';
import '../../data/repositories/timer_repository.dart';
import '../../domain/clock.dart';

/// Screen contract for Timers (Spec 008).
abstract class TimerViewModel extends ChangeNotifier {
  List<TimerEntry> get timers;
  bool get isLoading;
  String? get errorMessage;

  Future<void> refresh();
  Future<TimerEntry> addTimer({
    required String label,
    required int durationSeconds,
  });
  Future<void> startTimer(int timerId);
  Future<void> pauseTimer(int timerId);
  Future<void> resetTimer(int timerId);
  Future<void> deleteTimer(int timerId);
  void clearError();
}

/// Real repository-backed [TimerViewModel] (Checkpoint 3).
class RepositoryTimerViewModel extends TimerViewModel {
  RepositoryTimerViewModel(
    this._repo, {
    Clock? clock,
    List<TimerEntry> initialTimers = const [],
  }) : _clock = clock ?? const SystemClock(),
       _timers = List<TimerEntry>.unmodifiable(initialTimers);

  final TimerRepository _repo;
  final Clock _clock;
  List<TimerEntry> _timers;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<TimerEntry> get timers => _timers;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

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
      _timers = await _repo.getAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  Future<TimerEntry> addTimer({
    required String label,
    required int durationSeconds,
  }) async {
    _errorMessage = null;
    try {
      final created = await _repo.create(
        TimerEntryDraft(
          label: label,
          durationSeconds: durationSeconds,
          createdAt: _clock.now(),
        ),
      );
      _timers = await _repo.getAll();
      notifyListeners();
      return created;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid timer';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> startTimer(int timerId) async {
    _errorMessage = null;
    final existing = await _repo.getById(timerId);
    if (existing == null) return;
    final now = _clock.now();
    final remaining = existing.remainingSeconds > 0
        ? existing.remainingSeconds
        : existing.durationSeconds;
    await _repo.update(
      existing.copyWith(
        status: TimerStatus.running,
        remainingSeconds: remaining,
        startedAt: now,
        endsAt: now.add(Duration(seconds: remaining)),
        updatedAt: now,
      ),
    );
    _timers = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> pauseTimer(int timerId) async {
    _errorMessage = null;
    final existing = await _repo.getById(timerId);
    if (existing == null || existing.status != TimerStatus.running) return;
    final now = _clock.now();
    final remaining = existing.endsAt == null
        ? existing.remainingSeconds
        : existing.endsAt!
              .difference(now)
              .inSeconds
              .clamp(0, existing.durationSeconds);
    await _repo.update(
      existing.copyWith(
        status: remaining == 0 ? TimerStatus.completed : TimerStatus.paused,
        remainingSeconds: remaining,
        endsAt: null,
        updatedAt: now,
      ),
    );
    _timers = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> resetTimer(int timerId) async {
    _errorMessage = null;
    final existing = await _repo.getById(timerId);
    if (existing == null) return;
    await _repo.update(
      existing.copyWith(
        status: TimerStatus.idle,
        remainingSeconds: existing.durationSeconds,
        startedAt: null,
        endsAt: null,
        updatedAt: _clock.now(),
      ),
    );
    _timers = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> deleteTimer(int timerId) async {
    _errorMessage = null;
    await _repo.delete(timerId);
    _timers = await _repo.getAll();
    notifyListeners();
  }
}

/// Checkpoint 1 fake implementation for Assets 1's Timer screen.
class FakeTimerViewModel extends RepositoryTimerViewModel {
  factory FakeTimerViewModel({
    Clock? clock,
    bool seeded = true,
    List<TimerEntry>? initialTimers,
  }) {
    final activeClock = clock ?? const SystemClock();
    final seed =
        initialTimers ??
        (seeded ? _defaultTimers(activeClock.now()) : const []);
    return FakeTimerViewModel._(
      InMemoryTimerRepository(initialTimers: seed),
      clock: activeClock,
      initialTimers: seed,
    );
  }

  FakeTimerViewModel._(super.repo, {super.clock, super.initialTimers});

  static List<TimerEntry> _defaultTimers(DateTime now) => [
    TimerEntry(
      id: 1,
      label: 'Study sprint',
      durationSeconds: 25 * 60,
      remainingSeconds: 25 * 60,
      status: TimerStatus.idle,
      createdAt: now,
      updatedAt: now,
    ),
    TimerEntry(
      id: 2,
      label: 'Eye rest break',
      durationSeconds: 5 * 60,
      remainingSeconds: 5 * 60,
      status: TimerStatus.idle,
      createdAt: now,
      updatedAt: now,
    ),
  ];
}
