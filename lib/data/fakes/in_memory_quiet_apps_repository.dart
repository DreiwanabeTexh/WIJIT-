import '../models/quiet_app.dart';
import '../repositories/quiet_apps_repository.dart';

/// Pure-Dart in-memory fake for [QuietAppsRepository].
class InMemoryQuietAppsRepository implements QuietAppsRepository {
  InMemoryQuietAppsRepository({Iterable<QuietApp> initialApps = const []}) {
    for (final app in initialApps) {
      _apps[app.packageName] = app;
    }
  }

  final Map<String, QuietApp> _apps = {};

  @override
  Future<List<QuietApp>> getAll() async {
    final list = _apps.values.toList()
      ..sort((a, b) {
        final cmp = a.displayName.toLowerCase().compareTo(
          b.displayName.toLowerCase(),
        );
        return cmp != 0 ? cmp : a.packageName.compareTo(b.packageName);
      });
    return List.unmodifiable(list);
  }

  @override
  Future<Set<String>> getPackageNames() async =>
      Set<String>.unmodifiable(_apps.keys);

  @override
  Future<bool> isQuietApp(String packageName) async =>
      _apps.containsKey(packageName.trim());

  @override
  Future<void> add(QuietApp app) async {
    _apps[app.packageName] = app;
  }

  @override
  Future<void> remove(String packageName) async {
    _apps.remove(packageName.trim());
  }
}
