import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_med_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/meds/meds_view_model.dart';

void _runMedsContractTests(
  String label,
  Future<MedsViewModel> Function(FakeClock clock) createEmptyVm,
) {
  final t0 = DateTime(2026, 11, 22, 8, 0);

  group(label, () {
    test('adds, edits, toggles, marks taken and deletes medications', () async {
      final clock = FakeClock(t0);
      final vm = await createEmptyVm(clock);
      var notifications = 0;
      vm.addListener(() => notifications++);

      final med = await vm.addMedication(
        name: 'Vitamin D3',
        dosage: '1000 IU',
        scheduleMinutesOfDay: const [480],
        notes: 'With breakfast',
      );
      expect(vm.medications, [med]);
      expect(vm.enabledMedications, [med]);

      clock.advance(const Duration(minutes: 15));
      await vm.markTaken(med.id);
      expect(vm.medications.first.lastTakenAt, clock.now());

      await vm.toggleMedication(med.id, false);
      expect(vm.medications.first.enabled, isFalse);
      expect(vm.enabledMedications, isEmpty);

      await vm.editMedication(
        vm.medications.first.copyWith(
          dosage: '2000 IU',
          updatedAt: clock.now(),
        ),
      );
      expect(vm.medications.first.dosage, '2000 IU');

      await vm.deleteMedication(med.id);
      expect(vm.medications, isEmpty);
      expect(notifications, greaterThanOrEqualTo(5));
    });
  });
}

void main() {
  final t0 = DateTime(2026, 11, 22, 8, 0);

  test('FakeMedsViewModel provides seeded medications by default', () {
    final MedsViewModel vm = FakeMedsViewModel(clock: FakeClock(t0));
    expect(vm.medications, isNotEmpty);
    expect(vm.enabledMedications, isNotEmpty);
  });

  _runMedsContractTests(
    'FakeMedsViewModel (MedsViewModel contract)',
    (clock) async => FakeMedsViewModel(clock: clock, seeded: false),
  );

  _runMedsContractTests(
    'RepositoryMedsViewModel backed by Drift SQLite (MedsViewModel contract)',
    (clock) async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryMedsViewModel(DriftMedRepository(db), clock: clock);
      await vm.refresh();
      return vm;
    },
  );
}
