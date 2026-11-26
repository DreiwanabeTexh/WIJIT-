import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_deferred_queue_repository.dart';
import '../../data/fakes/in_memory_quiet_apps_repository.dart';
import '../../data/fakes/in_memory_reminder_repository.dart';
import '../../data/fakes/in_memory_settings_repository.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/deferred_nudge.dart';
import '../../data/models/quiet_app.dart';
import '../../data/models/reminder.dart';
import '../../data/repositories/deferred_queue_repository.dart';
import '../../data/repositories/quiet_apps_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/wijit_data.dart';
import '../../domain/clock.dart';

const Set<ReminderKind> _quickReminderKinds = {
  ReminderKind.water,
  ReminderKind.stretch,
  ReminderKind.bedtime,
  ReminderKind.screenTime,
};

/// Screen contract for the Sanctuary Hub + quick-reminder bar (Spec 007).
///
/// Screen widgets should depend only on [HubViewModel], never on a concrete
/// subclass, so swapping between fake and Drift repositories requires zero
/// screen edits.
abstract class HubViewModel extends ChangeNotifier {
  List<Reminder> get quickReminders;
  List<DeferredNudge> get deferredQueue;
  int get deferredCount => deferredQueue.length;
  List<QuietApp> get quietApps;
  AppSettings get settings;
  bool get isLoading;
  bool get isWatching;
  String? get errorMessage;

  Future<void> refresh();

  /// Reloads all Sanctuary hub state from local WAL storage without toggling
  /// [isLoading] (ideal for `AppLifecycleState.resumed` after `backgroundMain`
  /// enqueues deferred nudges).
  Future<void> refreshSilently();

  /// Subscribes to reactive reminder and deferred-queue streams for live
  /// updates inside the UI engine.
  void startWatching();

  Future<void> stopWatching();
  Future<void> toggleQuickReminder(int reminderId, bool enabled);
  Future<void> updateQuickReminderInterval(int reminderId, int intervalMinutes);
  Future<void> updateQuickReminderDailyTime(
    int reminderId,
    int timeOfDayMinutes,
  );
  Future<void> dismissDeferred(int nudgeId);
  Future<void> clearDeferredQueue();
  Future<void> addQuietApp({
    required String packageName,
    required String displayName,
  });
  Future<void> removeQuietApp(String packageName);
  Future<void> updateSettings(AppSettings settings);
  Future<void> resetSettingsToDefaults();
  void clearError();
}

/// Real repository-backed [HubViewModel] (Checkpoint 3).
class RepositoryHubViewModel extends HubViewModel {
  RepositoryHubViewModel({
    required ReminderRepository reminders,
    required DeferredQueueRepository deferredQueue,
    required QuietAppsRepository quietApps,
    required SettingsRepository settings,
    Clock? clock,
    List<Reminder> initialQuickReminders = const [],
    List<DeferredNudge> initialDeferredQueue = const [],
    List<QuietApp> initialQuietApps = const [],
    AppSettings initialSettings = const AppSettings.defaults(),
  }) : _reminderRepo = reminders,
       _deferred = deferredQueue,
       _quietAppsRepo = quietApps,
       _settingsRepo = settings,
       _clock = clock ?? const SystemClock(),
       _quickReminders = List<Reminder>.unmodifiable(initialQuickReminders),
       _deferredQueue = List<DeferredNudge>.unmodifiable(initialDeferredQueue),
       _quietAppList = List<QuietApp>.unmodifiable(initialQuietApps),
       _settings = initialSettings;

  factory RepositoryHubViewModel.fromData(WijitData data, {Clock? clock}) =>
      RepositoryHubViewModel(
        reminders: data.reminders,
        deferredQueue: data.deferredQueue,
        quietApps: data.quietApps,
        settings: data.settings,
        clock: clock,
      );

  final ReminderRepository _reminderRepo;
  final DeferredQueueRepository _deferred;
  final QuietAppsRepository _quietAppsRepo;
  final SettingsRepository _settingsRepo;
  final Clock _clock;

  List<Reminder> _quickReminders;
  List<DeferredNudge> _deferredQueue;
  List<QuietApp> _quietAppList;
  AppSettings _settings;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;
  StreamSubscription<List<Reminder>>? _remindersSub;
  StreamSubscription<List<DeferredNudge>>? _deferredSub;

  @override
  List<Reminder> get quickReminders => _quickReminders;

  @override
  List<DeferredNudge> get deferredQueue => _deferredQueue;

  @override
  List<QuietApp> get quietApps => _quietAppList;

  @override
  AppSettings get settings => _settings;

  @override
  bool get isLoading => _isLoading;

  @override
  bool get isWatching => _remindersSub != null || _deferredSub != null;

  @override
  String? get errorMessage => _errorMessage;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void startWatching() {
    if (_disposed || isWatching) return;
    _remindersSub = _reminderRepo.watchAll().listen((all) {
      if (_disposed) return;
      _quickReminders = List<Reminder>.unmodifiable(
        all.where((r) => _quickReminderKinds.contains(r.kind)),
      );
      _safeNotify();
    });
    _deferredSub = _deferred.watchPending().listen((pending) {
      if (_disposed) return;
      final now = _clock.now();
      _deferredQueue = List<DeferredNudge>.unmodifiable(
        pending.where((n) => !n.isExpiredAt(now)),
      );
      _safeNotify();
    });
  }

  @override
  Future<void> stopWatching() async {
    final rSub = _remindersSub;
    final dSub = _deferredSub;
    _remindersSub = null;
    _deferredSub = null;
    await Future.wait([?rSub?.cancel(), ?dSub?.cancel()]);
  }

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  Future<void> _syncState() async {
    final allReminders = await _reminderRepo.getAll();
    _quickReminders = List<Reminder>.unmodifiable(
      allReminders.where((r) => _quickReminderKinds.contains(r.kind)),
    );
    _deferredQueue = await _deferred.getPending(now: _clock.now());
    _quietAppList = await _quietAppsRepo.getAll();
    _settings = await _settingsRepo.getSettings();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      await _syncState();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  @override
  Future<void> refreshSilently() async {
    _errorMessage = null;
    try {
      await _syncState();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _safeNotify();
    }
  }

  @override
  Future<void> toggleQuickReminder(int reminderId, bool enabled) async {
    _errorMessage = null;
    await _reminderRepo.setEnabled(
      reminderId,
      enabled,
      updatedAt: _clock.now(),
    );
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> updateQuickReminderInterval(
    int reminderId,
    int intervalMinutes,
  ) async {
    _errorMessage = null;
    try {
      final existing = await _reminderRepo.getById(reminderId);
      if (existing == null) {
        throw StateError('Reminder $reminderId does not exist');
      }
      await _reminderRepo.update(
        existing.copyWith(
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: intervalMinutes,
          updatedAt: _clock.now(),
        ),
      );
      await _syncState();
      notifyListeners();
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid interval';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> updateQuickReminderDailyTime(
    int reminderId,
    int timeOfDayMinutes,
  ) async {
    _errorMessage = null;
    try {
      final existing = await _reminderRepo.getById(reminderId);
      if (existing == null) {
        throw StateError('Reminder $reminderId does not exist');
      }
      await _reminderRepo.update(
        existing.copyWith(
          scheduleType: ReminderScheduleType.dailyTime,
          timeOfDayMinutes: timeOfDayMinutes,
          updatedAt: _clock.now(),
        ),
      );
      await _syncState();
      notifyListeners();
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid time of day';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> dismissDeferred(int nudgeId) async {
    _errorMessage = null;
    await _deferred.dismiss(nudgeId);
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> clearDeferredQueue() async {
    _errorMessage = null;
    await _deferred.clearPending();
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> addQuietApp({
    required String packageName,
    required String displayName,
  }) async {
    _errorMessage = null;
    try {
      await _quietAppsRepo.add(
        QuietApp(
          packageName: packageName,
          displayName: displayName,
          addedAt: _clock.now(),
        ),
      );
      await _syncState();
      notifyListeners();
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid app entry';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> removeQuietApp(String packageName) async {
    _errorMessage = null;
    await _quietAppsRepo.remove(packageName);
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> updateSettings(AppSettings settings) async {
    _errorMessage = null;
    await _settingsRepo.saveSettings(settings);
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> resetSettingsToDefaults() async {
    await updateSettings(const AppSettings.defaults());
  }

  @override
  void dispose() {
    _disposed = true;
    _remindersSub?.cancel();
    _deferredSub?.cancel();
    _remindersSub = null;
    _deferredSub = null;
    super.dispose();
  }
}

/// Checkpoint 1 fake implementation backed by in-memory repositories and
/// realistic default sample data so Assets 1 can build screens without a DB.
class FakeHubViewModel extends RepositoryHubViewModel {
  factory FakeHubViewModel({
    Clock? clock,
    bool seeded = true,
    List<Reminder>? initialQuickReminders,
    List<DeferredNudge>? initialDeferredQueue,
    List<QuietApp>? initialQuietApps,
    AppSettings initialSettings = const AppSettings.defaults(),
  }) {
    final activeClock = clock ?? const SystemClock();
    final now = activeClock.now();
    final reminders =
        initialQuickReminders ?? (seeded ? _defaultQuickReminders(now) : []);
    final deferred =
        initialDeferredQueue ?? (seeded ? _defaultDeferred(now) : []);
    final quiet = initialQuietApps ?? (seeded ? _defaultQuietApps(now) : []);
    final sortedQuiet = List<QuietApp>.of(quiet)
      ..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );

    return FakeHubViewModel._(
      reminders: InMemoryReminderRepository(initialReminders: reminders),
      deferredQueue: InMemoryDeferredQueueRepository(initialItems: deferred),
      quietApps: InMemoryQuietAppsRepository(initialApps: quiet),
      settings: InMemorySettingsRepository(initialSettings: initialSettings),
      clock: activeClock,
      initialQuickReminders: reminders
          .where((r) => _quickReminderKinds.contains(r.kind))
          .toList(),
      initialDeferredQueue: deferred,
      initialQuietApps: sortedQuiet,
      initialSettings: initialSettings,
    );
  }

  FakeHubViewModel._({
    required super.reminders,
    required super.deferredQueue,
    required super.quietApps,
    required super.settings,
    required super.clock,
    required super.initialQuickReminders,
    required super.initialDeferredQueue,
    required super.initialQuietApps,
    required super.initialSettings,
  });

  static List<Reminder> _defaultQuickReminders(DateTime now) => [
    Reminder(
      id: 1,
      title: 'Water',
      message: 'Had some water lately?',
      kind: ReminderKind.water,
      priority: ReminderPriority.soft,
      scheduleType: ReminderScheduleType.interval,
      intervalMinutes: 60,
      createdAt: now,
      updatedAt: now,
    ),
    Reminder(
      id: 2,
      title: 'Stretch & Screen Break',
      message: 'Quick stretch and look away from the screen.',
      kind: ReminderKind.stretch,
      priority: ReminderPriority.soft,
      scheduleType: ReminderScheduleType.interval,
      intervalMinutes: 45,
      createdAt: now,
      updatedAt: now,
    ),
    Reminder(
      id: 3,
      title: 'Bedtime Wind-down',
      message: 'Time to wrap up and get some rest.',
      kind: ReminderKind.bedtime,
      priority: ReminderPriority.soft,
      scheduleType: ReminderScheduleType.dailyTime,
      timeOfDayMinutes: 23 * 60,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  static List<DeferredNudge> _defaultDeferred(DateTime now) => [
    DeferredNudge(
      id: 1,
      reminderId: 1,
      title: 'Water',
      message: 'Had some water lately?',
      reason: SuppressionReason.game,
      queuedAt: now.subtract(const Duration(minutes: 25)),
    ),
    DeferredNudge(
      id: 2,
      reminderId: 2,
      title: 'Stretch & Screen Break',
      message: 'Quick stretch and look away from the screen.',
      reason: SuppressionReason.fullscreenVideo,
      queuedAt: now.subtract(const Duration(minutes: 10)),
    ),
  ];

  static List<QuietApp> _defaultQuietApps(DateTime now) => [
    QuietApp(
      packageName: 'com.mobile.legends',
      displayName: 'Mobile Legends',
      addedAt: now,
    ),
    QuietApp(
      packageName: 'com.miHoYo.GenshinImpact',
      displayName: 'Genshin Impact',
      addedAt: now,
    ),
  ];
}
