import 'installed_app.dart';
import 'installed_apps.dart';

/// Test double with a fixed list. Pure Dart, no device needed.
class FakeInstalledApps implements InstalledApps {
  FakeInstalledApps(List<InstalledApp> apps) : _apps = List.unmodifiable(apps);

  final List<InstalledApp> _apps;

  @override
  Future<List<InstalledApp>> launchableApps() async => _apps;
}
