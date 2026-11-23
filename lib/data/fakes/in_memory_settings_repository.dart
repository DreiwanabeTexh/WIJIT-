import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

/// Pure-Dart in-memory fake for [SettingsRepository].
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({
    AppSettings initialSettings = const AppSettings.defaults(),
  }) : _settings = initialSettings;

  AppSettings _settings;

  @override
  Future<AppSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}
