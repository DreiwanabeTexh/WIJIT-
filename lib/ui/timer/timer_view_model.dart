import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_timer_repository.dart';
import '../../data/features/timer_feature.dart';
import '../../data/models/timer_entry.dart';
import '../../data/repositories/timer_repository.dart';
import '../../domain/clock.dart';

/// Screen contract for Timers (Spec 008).
abstract class TimerViewModel extends ChangeNotifier {
  List<TimerEntry> get timers;
  bool get hasRunningTimers =>
      timers.any((t) => t.status == TimerStatus.running);
  bool get isTicking;
  bool get isLoading;
  String? get errorMessage;

  int remainingSecondsFor(TimerEntry timer);

  Future<void> refresh();
  Future<TimerEntry> addTimer({
    required String label,
    required int durationSeconds,
  });
  Future<void> editTimer(int timerId, {String? label, int? durationSeconds});
  Future<void> startTimer(int timerId);
  Future<void> pauseTimer(int timerId);
  Future<void> resetTimer(int timerId);
  Future<void> deleteTimer(int timerId);
  Future<List<TimerEntry>> tick();
  void clearError();
}

/// Real repository-backed [TimerViewModel] delegating to [TimerFeature] with a
/// self-managing periodic countdown ticker that runs only while at least one
/// timer is running and at least one UI listener is attached.
class RepositoryTimerViewModel extends TimerViewModel {
  RepositoryTimerViewModel(
    TimerRepository repo, {
    Clock? clock,
    List<TimerEntry> initialTimers = const [],
    Duration tickInterval = const Duration(seconds: 1),
  }) : _feature = TimerFeature(repo, clock ?? const SystemClock()),
       _timers = List<TimerEntry>.unmodifiable(initialTimers),
       _interval = tickInterval;

  final TimerFeature _feature;
  final Duration _interval;
  List<TimerEntry> _timers;
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _ticker;
  bool _tickInFlight = false;
  bool _disposed = false;

  @override
  List<TimerEntry> get timers => _timers;

  @override
  bool get isTicking => _ticker != null;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  int remainingSecondsFor(TimerEntry timer) =>
      _feature.remainingSecondsFor(timer);

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _syncTicker();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    _syncTicker();
  }

  void _syncTicker() {
    if (_disposed || !hasListeners || !hasRunningTimers) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(_interval, (_) {
      _onPeriodicTick();
    });
  }

  Future<void> _onPeriodicTick() async {
    if (_disposed || _tickInFlight) return;
    _tickInFlight = true;
    try {
      await tick();
    } catch (_) {
      // Ignore transient errors if the backing DB closes during teardown.
    } finally {
      _tickInFlight = false;
    }
  }

  void _safeNotify() {
    if (_disposed) return;
    _syncTicker();
    notifyListeners();
  }

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      _timers = await _feature.listAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  @override
  Future<TimerEntry> addTimer({
    required String label,
    required int durationSeconds,
  }) async {
    _errorMessage = null;
    try {
      final created = await _feature.create(
        label: label,
        durationSeconds: durationSeconds,
      );
      _timers = await _feature.listAll();
      _safeNotify();
      return created;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid timer';
      _safeNotify();
      rethrow;
    }
  }

  @override
  Future<void> editTimer(
    int timerId, {
    String? label,
    int? durationSeconds,
  }) async {
    _errorMessage = null;
    try {
      await _feature.edit(
        timerId,
        label: label,
        durationSeconds: durationSeconds,
      );
      _timers = await _feature.listAll();
      _safeNotify();
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid timer';
      _safeNotify();
      rethrow;
    } on StateError {
      return;
    }
  }

  @override
  Future<void> startTimer(int timerId) async {
    _errorMessage = null;
    try {
      await _feature.start(timerId);
    } on StateError {
      return;
    }
    _timers = await _feature.listAll();
    _safeNotify();
  }

  @override
  Future<void> pauseTimer(int timerId) async {
    _errorMessage = null;
    try {
      await _feature.pause(timerId);
    } on StateError {
      return;
    }
    _timers = await _feature.listAll();
    _safeNotify();
  }

  @override
  Future<void> resetTimer(int timerId) async {
    _errorMessage = null;
    try {
      await _feature.reset(timerId);
    } on StateError {
      return;
    }
    _timers = await _feature.listAll();
    _safeNotify();
  }

  @override
  Future<void> deleteTimer(int timerId) async {
    _errorMessage = null;
    await _feature.delete(timerId);
    _timers = await _feature.listAll();
    _safeNotify();
  }

  @override
  Future<List<TimerEntry>> tick() async {
    final completed = await _feature.completeDueTimers();
    _timers = await _feature.listAll();
    _safeNotify();
    return completed;
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }
}

/// Checkpoint 1 fake implementation for Assets 1's Timer screen.
class FakeTimerViewModel extends RepositoryTimerViewModel {
  factory FakeTimerViewModel({
    Clock? clock,
    bool seeded = true,
    List<TimerEntry>? initialTimers,
    Duration tickInterval = const Duration(seconds: 1),
  }) {
    final activeClock = clock ?? const SystemClock();
    final seed =
        initialTimers ??
        (seeded ? _defaultTimers(activeClock.now()) : const []);
    return FakeTimerViewModel._(
      InMemoryTimerRepository(initialTimers: seed),
      clock: activeClock,
      initialTimers: seed,
      tickInterval: tickInterval,
    );
  }

  FakeTimerViewModel._(
    super.repo, {
    super.clock,
    super.initialTimers,
    super.tickInterval,
  });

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
