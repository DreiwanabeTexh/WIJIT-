import '../../platform/overlay_request.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [SettingsRepository] backed by key-value
/// rows in `settings`.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final WijitDatabase _db;

  static const _kOverlayCorner = 'overlay_corner';
  static const _kRetractSeconds = 'retract_seconds';
  static const _kDefaultSnoozeMinutes = 'default_snooze_minutes';
  static const _kHardRemindersBypassDnd = 'hard_reminders_bypass_dnd';
  static const _kBackgroundModeEnabled = 'background_mode_enabled';

  @override
  Future<AppSettings> getSettings() async {
    final rows = await _db.select(_db.settings).get();
    if (rows.isEmpty) return const AppSettings.defaults();

    final map = {for (final r in rows) r.key: r.value};
    const defaults = AppSettings.defaults();

    final cornerRaw = map[_kOverlayCorner];
    final overlayCorner = cornerRaw == null
        ? defaults.overlayCorner
        : OverlayCorner.values.firstWhere(
            (c) => c.name == cornerRaw,
            orElse: () => defaults.overlayCorner,
          );

    final retractParsed = int.tryParse(map[_kRetractSeconds] ?? '');
    final retractSeconds =
        retractParsed != null &&
            retractParsed >= AppSettings.minRetractSeconds &&
            retractParsed <= AppSettings.maxRetractSeconds
        ? retractParsed
        : defaults.retractSeconds;

    final snoozeParsed = int.tryParse(map[_kDefaultSnoozeMinutes] ?? '');
    final defaultSnoozeMinutes = snoozeParsed != null && snoozeParsed > 0
        ? snoozeParsed
        : defaults.defaultSnoozeMinutes;

    final bypassDnd = map[_kHardRemindersBypassDnd] == null
        ? defaults.hardRemindersBypassDnd
        : map[_kHardRemindersBypassDnd] == 'true';

    final backgroundEnabled = map[_kBackgroundModeEnabled] == null
        ? defaults.backgroundModeEnabled
        : map[_kBackgroundModeEnabled] == 'true';

    return AppSettings(
      overlayCorner: overlayCorner,
      retractSeconds: retractSeconds,
      defaultSnoozeMinutes: defaultSnoozeMinutes,
      hardRemindersBypassDnd: bypassDnd,
      backgroundModeEnabled: backgroundEnabled,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _db.transaction(() async {
      final entries = <String, String>{
        _kOverlayCorner: settings.overlayCorner.name,
        _kRetractSeconds: settings.retractSeconds.toString(),
        _kDefaultSnoozeMinutes: settings.defaultSnoozeMinutes.toString(),
        _kHardRemindersBypassDnd: settings.hardRemindersBypassDnd.toString(),
        _kBackgroundModeEnabled: settings.backgroundModeEnabled.toString(),
      };
      for (final entry in entries.entries) {
        await _db
            .into(_db.settings)
            .insertOnConflictUpdate(
              SettingsCompanion.insert(key: entry.key, value: entry.value),
            );
      }
    });
  }
}
