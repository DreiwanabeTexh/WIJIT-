import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_quiet_apps_repository.dart';
import '../../data/models/quiet_app.dart';
import '../../data/repositories/quiet_apps_repository.dart';
import '../../domain/clock.dart';
import '../../platform/fake_installed_apps.dart';
import '../../platform/installed_app.dart';
import '../../platform/installed_apps.dart';

/// Pairs a launchable [InstalledApp] (Spec 013) with whether the user selected
/// it in their Quiet Apps blocklist (`quiet_apps`).
class QuietAppCandidate {
  const QuietAppCandidate({required this.app, required this.isQuiet});

  final InstalledApp app;
  final bool isQuiet;

  @override
  bool operator ==(Object other) =>
      other is QuietAppCandidate &&
      other.app == app &&
      other.isQuiet == isQuiet;

  @override
  int get hashCode => Object.hash(app, isQuiet);
}

/// Screen contract for the Quiet Apps picker (Specs 001 + 013).
///
/// Reads launchable apps on demand from [InstalledApps] and persists ONLY the
/// user's explicit picks via [QuietAppsRepository] (Constitution IV).
abstract class QuietAppsViewModel extends ChangeNotifier {
  List<QuietAppCandidate> get allApps;
  List<QuietAppCandidate> get filteredApps;
  String get searchQuery;
  int get selectedCount;
  int get likelyGameCount;
  bool get isLoading;
  String? get errorMessage;

  Future<void> refresh();
  void setSearchQuery(String query);
  Future<void> toggleApp(InstalledApp app);

  /// Adds every launchable app with `isGameLikely == true` that is not already
  /// selected (Spec 013 US2). Returns how many new apps were added.
  Future<int> addAllLikelyGames();

  Future<void> clearAllQuietApps();
  void clearError();
}

/// Real repository-backed [QuietAppsViewModel] using Dev 1's [InstalledApps]
/// contract and Dev 3's [QuietAppsRepository].
class RepositoryQuietAppsViewModel extends QuietAppsViewModel {
  RepositoryQuietAppsViewModel({
    required InstalledApps installedApps,
    required QuietAppsRepository quietApps,
    Clock? clock,
    List<InstalledApp> initialInstalledApps = const [],
    Set<String> initialQuietPackages = const {},
  }) : _installedAppsSource = installedApps,
       _quietAppsRepo = quietApps,
       _clock = clock ?? const SystemClock(),
       _installed = List<InstalledApp>.unmodifiable(initialInstalledApps),
       _quietPackages = Set<String>.of(initialQuietPackages);

  final InstalledApps _installedAppsSource;
  final QuietAppsRepository _quietAppsRepo;
  final Clock _clock;

  List<InstalledApp> _installed;
  Set<String> _quietPackages;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<QuietAppCandidate> get allApps => List<QuietAppCandidate>.unmodifiable(
    _installed.map(
      (app) => QuietAppCandidate(
        app: app,
        isQuiet: _quietPackages.contains(app.packageName),
      ),
    ),
  );

  @override
  List<QuietAppCandidate> get filteredApps {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return allApps;
    return List<QuietAppCandidate>.unmodifiable(
      allApps.where(
        (c) =>
            c.app.label.toLowerCase().contains(query) ||
            c.app.packageName.toLowerCase().contains(query),
      ),
    );
  }

  @override
  String get searchQuery => _searchQuery;

  @override
  int get selectedCount => _quietPackages.length;

  @override
  int get likelyGameCount =>
      _installed.where((app) => app.isGameLikely == true).length;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _installedAppsSource.launchableApps(),
        _quietAppsRepo.getPackageNames(),
      ]);
      _installed = List<InstalledApp>.unmodifiable(
        results[0] as List<InstalledApp>,
      );
      _quietPackages = Set<String>.of(results[1] as Set<String>);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  Future<void> toggleApp(InstalledApp app) async {
    _errorMessage = null;
    if (_quietPackages.contains(app.packageName)) {
      await _quietAppsRepo.remove(app.packageName);
    } else {
      await _quietAppsRepo.add(
        QuietApp(
          packageName: app.packageName,
          displayName: app.label,
          addedAt: _clock.now(),
        ),
      );
    }
    _quietPackages = Set<String>.of(await _quietAppsRepo.getPackageNames());
    notifyListeners();
  }

  @override
  Future<int> addAllLikelyGames() async {
    _errorMessage = null;
    var added = 0;
    final now = _clock.now();
    for (final app in _installed) {
      if (app.isGameLikely == true &&
          !_quietPackages.contains(app.packageName)) {
        await _quietAppsRepo.add(
          QuietApp(
            packageName: app.packageName,
            displayName: app.label,
            addedAt: now,
          ),
        );
        added++;
      }
    }
    _quietPackages = Set<String>.of(await _quietAppsRepo.getPackageNames());
    notifyListeners();
    return added;
  }

  @override
  Future<void> clearAllQuietApps() async {
    _errorMessage = null;
    for (final pkg in _quietPackages.toList()) {
      await _quietAppsRepo.remove(pkg);
    }
    _quietPackages = Set<String>.of(await _quietAppsRepo.getPackageNames());
    notifyListeners();
  }
}

/// Fake implementation backed by [FakeInstalledApps] and
/// [InMemoryQuietAppsRepository] so screens can be built without a device.
class FakeQuietAppsViewModel extends RepositoryQuietAppsViewModel {
  factory FakeQuietAppsViewModel({
    Clock? clock,
    bool seeded = true,
    List<InstalledApp>? initialInstalledApps,
    List<QuietApp>? initialQuietApps,
  }) {
    final activeClock = clock ?? const SystemClock();
    final now = activeClock.now();
    final installed =
        initialInstalledApps ?? (seeded ? _defaultInstalled : const []);
    final quiet = initialQuietApps ?? (seeded ? _defaultQuiet(now) : const []);
    return FakeQuietAppsViewModel._(
      installedApps: FakeInstalledApps(installed),
      quietApps: InMemoryQuietAppsRepository(initialApps: quiet),
      clock: activeClock,
      initialInstalledApps: installed,
      initialQuietPackages: quiet.map((q) => q.packageName).toSet(),
    );
  }

  FakeQuietAppsViewModel._({
    required super.installedApps,
    required super.quietApps,
    required super.clock,
    required super.initialInstalledApps,
    required super.initialQuietPackages,
  });

  static const _defaultInstalled = [
    InstalledApp(
      packageName: 'com.android.chrome',
      label: 'Chrome',
      isGameLikely: false,
    ),
    InstalledApp(
      packageName: 'com.miHoYo.GenshinImpact',
      label: 'Genshin Impact',
      isGameLikely: true,
    ),
    InstalledApp(
      packageName: 'com.mobile.legends',
      label: 'Mobile Legends',
      isGameLikely: true,
    ),
    InstalledApp(
      packageName: 'com.google.android.youtube',
      label: 'YouTube',
      isGameLikely: false,
    ),
  ];

  static List<QuietApp> _defaultQuiet(DateTime now) => [
    QuietApp(
      packageName: 'com.mobile.legends',
      displayName: 'Mobile Legends',
      addedAt: now,
    ),
  ];
}
