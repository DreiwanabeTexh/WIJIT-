import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_quiet_apps_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/installed_app.dart';
import 'package:wijit/platform/installed_apps.dart';
import 'package:wijit/ui/quiet_apps/quiet_apps_view_model.dart';

class _FailingInstalledApps implements InstalledApps {
  @override
  Future<List<InstalledApp>> launchableApps() async {
    throw StateError('package manager unavailable');
  }
}

void _runQuietAppsVmContractTests(
  String label,
  Future<QuietAppsViewModel> Function(
    FakeClock clock,
    List<InstalledApp> installed,
  )
  createVm,
) {
  final t0 = DateTime(2026, 11, 23, 10, 0);
  const sampleApps = [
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
      packageName: 'com.unknown.app',
      label: 'Reader',
      isGameLikely: null,
    ),
  ];

  group(label, () {
    test(
      'loads launchable apps, filters by search, toggles and adds all likely games',
      () async {
        final vm = await createVm(FakeClock(t0), sampleApps);
        var notifications = 0;
        vm.addListener(() => notifications++);

        expect(vm.allApps, hasLength(4));
        expect(vm.selectedCount, 0);
        expect(vm.likelyGameCount, 2);

        // Search filters by label or package (case-insensitive)
        vm.setSearchQuery('genshin');
        expect(vm.filteredApps, hasLength(1));
        expect(
          vm.filteredApps.first.app.packageName,
          'com.miHoYo.GenshinImpact',
        );

        vm.setSearchQuery('');
        expect(vm.filteredApps, hasLength(4));

        // Toggle a single app on, then off
        await vm.toggleApp(sampleApps.first);
        expect(vm.selectedCount, 1);
        expect(vm.allApps.first.isQuiet, isTrue);

        await vm.toggleApp(sampleApps.first);
        expect(vm.selectedCount, 0);
        expect(vm.allApps.first.isQuiet, isFalse);

        // Spec 013 US2: add all detected games (ignores null & false)
        final added = await vm.addAllLikelyGames();
        expect(added, 2);
        expect(vm.selectedCount, 2);
        expect(
          vm.allApps
              .where((c) => c.isQuiet)
              .map((c) => c.app.packageName)
              .toSet(),
          {'com.miHoYo.GenshinImpact', 'com.mobile.legends'},
        );

        // Calling again adds 0 new entries
        expect(await vm.addAllLikelyGames(), 0);

        await vm.clearAllQuietApps();
        expect(vm.selectedCount, 0);
        expect(notifications, greaterThanOrEqualTo(6));
        vm.clearError();
        expect(vm.errorMessage, isNull);
      },
    );
  });
}

void main() {
  final t0 = DateTime(2026, 11, 23, 10, 0);

  test(
    'FakeQuietAppsViewModel exposes seeded apps and quiet picks synchronously',
    () {
      final QuietAppsViewModel vm = FakeQuietAppsViewModel(
        clock: FakeClock(t0),
      );
      expect(vm.allApps, isNotEmpty);
      expect(vm.selectedCount, greaterThan(0));
    },
  );

  _runQuietAppsVmContractTests(
    'FakeQuietAppsViewModel (QuietAppsViewModel contract)',
    (clock, installed) async {
      final vm = FakeQuietAppsViewModel(
        clock: clock,
        seeded: false,
        initialInstalledApps: installed,
      );
      await vm.refresh();
      return vm;
    },
  );

  _runQuietAppsVmContractTests(
    'RepositoryQuietAppsViewModel backed by Drift SQLite + FakeInstalledApps',
    (clock, installed) async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryQuietAppsViewModel(
        installedApps: FakeInstalledApps(installed),
        quietApps: DriftQuietAppsRepository(db),
        clock: clock,
      );
      await vm.refresh();
      return vm;
    },
  );

  test('clearError clears errorMessage after a failed refresh', () async {
    final db = WijitDatabase.inMemory();
    addTearDown(db.close);
    final vm = RepositoryQuietAppsViewModel(
      installedApps: _FailingInstalledApps(),
      quietApps: DriftQuietAppsRepository(db),
      clock: FakeClock(t0),
    );
    await vm.refresh();
    expect(vm.errorMessage, isNotNull);

    vm.clearError();
    expect(vm.errorMessage, isNull);
  });
}
