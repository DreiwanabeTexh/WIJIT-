import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_deferred_queue_repository.dart';
import '../../data/fakes/in_memory_quiet_apps_repository.dart';
import '../../data/fakes/in_memory_reminder_repository.dart';
import '../../data/fakes/in_memory_settings_repository.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/deferred_nudge.dart';
import '../../data/models/quiet_app.dart';
import '../../data/models/reminder.dart';
import '../../domain/clock.dart';

const Set<ReminderKind> _quickReminderKinds = {
  ReminderKind.water,
  ReminderKind.stretch,
  ReminderKind.bedtime,
  ReminderKind.screenTime,
};

/// Screen contract for the Sanctuary Hub + quick-reminder bar (Spec 007).
///
/// Screen widgets should depend only on [HubViewModel], never on
/// [FakeHubViewModel], so swapping to the repository-backed implementation in
/// Checkpoint 3 requires zero screen edits.
abstract class HubViewModel extends ChangeNotifier {
  List<Reminder> get quickReminders;
  List<DeferredNudge> get deferredQueue;
  int get deferredCount => deferredQueue.length;
  List<QuietApp> get quietApps;
  AppSettings get settings;
  bool get isLoading;
  String? get errorMessage;

  Future<void> refresh();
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
}

/// Checkpoint 1 fake implementation backed by in-memory repositories and
/// realistic default sample data so Assets 1 can build the Sanctuary hub now.
class FakeHubViewModel extends HubViewModel {
  FakeHubViewModel({
    Clock? clock,
    bool seeded = true,
    List<Reminder>? initialQuickReminders,
    List<DeferredNudge>? initialDeferredQueue,
    List<QuietApp>? initialQuietApps,
    AppSettings initialSettings = const AppSettings.defaults(),
  }) : _clock = clock ?? const SystemClock() {
    final now = _clock.now();
    final reminders =
        initialQuickReminders ?? (seeded ? _defaultQuickReminders(now) : []);
    final deferred =
        initialDeferredQueue ?? (seeded ? _defaultDeferred(now) : []);
    final quiet = initialQuietApps ?? (seeded ? _defaultQuietApps(now) : []);

    _reminders = InMemoryReminderRepository(initialReminders: reminders);
    _deferred = InMemoryDeferredQueueRepository(initialItems: deferred);
    _quietApps = InMemoryQuietAppsRepository(initialApps: quiet);
    _settingsRepo = InMemorySettingsRepository(
      initialSettings: initialSettings,
    );

    _quickReminders = List<Reminder>.unmodifiable(
      reminders.where((r) => _quickReminderKinds.contains(r.kind)),
    );
    _deferredQueue = List<DeferredNudge>.unmodifiable(deferred);
    _quietAppList = List<QuietApp>.unmodifiable(
      List<QuietApp>.of(quiet)..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      ),
    );
    _settings = initialSettings;
  }

  final Clock _clock;
  late final InMemoryReminderRepository _reminders;
  late final InMemoryDeferredQueueRepository _deferred;
  late final InMemoryQuietAppsRepository _quietApps;
  late final InMemorySettingsRepository _settingsRepo;

  List<Reminder> _quickReminders = const [];
  List<DeferredNudge> _deferredQueue = const [];
  List<QuietApp> _quietAppList = const [];
  AppSettings _settings = const AppSettings.defaults();
  bool _isLoading = false;
  String? _errorMessage;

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
  String? get errorMessage => _errorMessage;

  Future<void> _syncState() async {
    final allReminders = await _reminders.getAll();
    _quickReminders = List<Reminder>.unmodifiable(
      allReminders.where((r) => _quickReminderKinds.contains(r.kind)),
    );
    _deferredQueue = await _deferred.getPending(now: _clock.now());
    _quietAppList = await _quietApps.getAll();
    _settings = await _settingsRepo.getSettings();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _syncState();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  Future<void> toggleQuickReminder(int reminderId, bool enabled) async {
    _errorMessage = null;
    await _reminders.setEnabled(reminderId, enabled, updatedAt: _clock.now());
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
      final existing = await _reminders.getById(reminderId);
      if (existing == null) {
        throw StateError('Reminder $reminderId does not exist');
      }
      await _reminders.update(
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
      final existing = await _reminders.getById(reminderId);
      if (existing == null) {
        throw StateError('Reminder $reminderId does not exist');
      }
      await _reminders.update(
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
      await _quietApps.add(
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
    await _quietApps.remove(packageName);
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
