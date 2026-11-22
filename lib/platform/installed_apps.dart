import 'installed_app.dart';

/// Lists the apps the user can open, so the Quiet Apps screen can offer them (spec 013).
/// Kotlin only reports the list; the user's picks (Dev 3) and the rule that uses them (Dev 2)
/// live in Dart. Pure Dart; tests use `FakeInstalledApps`.
abstract class InstalledApps {
  /// Every app with a launcher icon, sorted by name (case-insensitive), without duplicates and
  /// without WIJIT itself. Empty if the list cannot be read. Read on demand; never stored.
  Future<List<InstalledApp>> launchableApps();
}
