import '../models/quiet_app.dart';
import '../repositories/quiet_apps_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [QuietAppsRepository].
class DriftQuietAppsRepository implements QuietAppsRepository {
  DriftQuietAppsRepository(this._db);

  final WijitDatabase _db;

  QuietApp _mapRow(QuietAppRow row) => QuietApp(
    packageName: row.packageName,
    displayName: row.displayName,
    addedAt: decodeDateTime(row.addedAtMicros),
  );

  @override
  Future<List<QuietApp>> getAll() async {
    final rows = await _db.select(_db.quietApps).get();
    final apps = rows.map(_mapRow).toList()
      ..sort((a, b) {
        final cmp = a.displayName.toLowerCase().compareTo(
          b.displayName.toLowerCase(),
        );
        return cmp != 0 ? cmp : a.packageName.compareTo(b.packageName);
      });
    return List.unmodifiable(apps);
  }

  @override
  Future<Set<String>> getPackageNames() async {
    final rows = await _db.select(_db.quietApps).get();
    return Set<String>.unmodifiable(rows.map((r) => r.packageName));
  }

  @override
  Future<bool> isQuietApp(String packageName) async {
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return false;
    final row = await (_db.select(
      _db.quietApps,
    )..where((t) => t.packageName.equals(trimmed))).getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> add(QuietApp app) async {
    await _db
        .into(_db.quietApps)
        .insertOnConflictUpdate(
          QuietAppsCompanion.insert(
            packageName: app.packageName,
            displayName: app.displayName,
            addedAtMicros: encodeDateTime(app.addedAt),
          ),
        );
  }

  @override
  Future<void> remove(String packageName) async {
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return;
    await (_db.delete(
      _db.quietApps,
    )..where((t) => t.packageName.equals(trimmed))).go();
  }
}
