import '../models/quiet_app.dart';

/// Local storage contract for user-configured `quiet_apps`.
/// Pure Dart (constitution II): usable directly by `lib/domain/`.
abstract class QuietAppsRepository {
  /// All quiet apps ordered by `displayName` (case-insensitive) then package.
  Future<List<QuietApp>> getAll();

  /// Fast set of package identifiers for suppression checks.
  Future<Set<String>> getPackageNames();

  Future<bool> isQuietApp(String packageName);

  /// Inserts or updates a quiet app by `packageName`.
  Future<void> add(QuietApp app);

  /// Removes a quiet app by `packageName`. Safe no-op if missing.
  Future<void> remove(String packageName);
}
