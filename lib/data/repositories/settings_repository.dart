import '../models/app_settings.dart';

/// Local storage contract for typed `settings`.
/// Pure Dart (constitution II): usable directly by `lib/domain/`.
abstract class SettingsRepository {
  /// Returns saved settings, or [AppSettings.defaults] if none saved yet.
  Future<AppSettings> getSettings();

  Future<void> saveSettings(AppSettings settings);
}
