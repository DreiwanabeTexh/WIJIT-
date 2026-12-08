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

    return AppSettings(
      overlayCorner: overlayCorner,
      retractSeconds: retractSeconds,
      defaultSnoozeMinutes: defaultSnoozeMinutes,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _db.transaction(() async {
      final entries = <String, String>{
        _kOverlayCorner: settings.overlayCorner.name,
        _kRetractSeconds: settings.retractSeconds.toString(),
        _kDefaultSnoozeMinutes: settings.defaultSnoozeMinutes.toString(),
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
