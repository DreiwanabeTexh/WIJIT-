import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_med_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/ui/meds/meds_view_model.dart';

class _ToggleRefusingMedScheduler implements AlarmScheduler {
  _ToggleRefusingMedScheduler(this._delegate);

  final FakeAlarmScheduler _delegate;
  String? refuseReason;

  @override
  Future<void> schedule(AlarmRequest request) async {
    if (refuseReason != null) throw AlarmRefused(refuseReason!);
    await _delegate.schedule(request);
  }

  @override
  Future<void> cancel(int id) => _delegate.cancel(id);

  @override
  Future<List<AlarmRequest>> pending() => _delegate.pending();

  @override
  Stream<AlarmEvent> get events => _delegate.events;
}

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

  test(
    'RepositoryMedsViewModel syncs native AlarmScheduler doses when provided',
    () async {
      final clock = FakeClock(t0);
      final scheduler = FakeAlarmScheduler(clock);
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryMedsViewModel(
        DriftMedRepository(db),
        clock: clock,
        alarmScheduler: scheduler,
      );

      final created = await vm.addMedication(
        name: 'Vitamin C',
        dosage: '500 mg',
        scheduleMinutesOfDay: const [9 * 60, 21 * 60],
      );
      final pending = await scheduler.pending();
      expect(pending, hasLength(2));
      expect(pending.every((r) => r.kind == AlarmKind.medication), isTrue);

      await vm.toggleMedication(created.id, false);
      expect(await scheduler.pending(), isEmpty);

      await vm.toggleMedication(created.id, true);
      expect(await scheduler.pending(), hasLength(2));

      await vm.deleteMedication(created.id);
      expect(await scheduler.pending(), isEmpty);
    },
  );

  test(
    'RepositoryMedsViewModel exposes syncWarning on AlarmRefused and supports clearSyncWarning & clearError',
    () async {
      final clock = FakeClock(t0);
      final scheduler = _ToggleRefusingMedScheduler(FakeAlarmScheduler(clock))
        ..refuseReason = 'exact_alarm_not_allowed';
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryMedsViewModel(
        DriftMedRepository(db),
        clock: clock,
        alarmScheduler: scheduler,
      );

      final created = await vm.addMedication(
        name: 'Vitamin C',
        dosage: '500 mg',
        scheduleMinutesOfDay: const [9 * 60],
      );
      expect(vm.medications.map((m) => m.id), [created.id]);
      expect(vm.syncWarning, isNotNull);
      expect(vm.syncWarning!.toLowerCase(), contains('exact alarm'));

      vm.clearSyncWarning();
      expect(vm.syncWarning, isNull);

      await vm.toggleMedication(created.id, true);
      expect(vm.syncWarning, isNotNull);
      scheduler.refuseReason = null;
      await vm.toggleMedication(created.id, true);
      expect(vm.syncWarning, isNull);

      await expectLater(
        () => vm.addMedication(
          name: ' ',
          dosage: '500 mg',
          scheduleMinutesOfDay: const [9 * 60],
        ),
        throwsArgumentError,
      );
      expect(vm.errorMessage, isNotNull);
      vm.clearError();
      expect(vm.errorMessage, isNull);
    },
  );

  test(
    'MedsViewModel exposes todayAdherence, takenDoseIndicesToday, nextDoseAt, and markDoseTaken',
    () async {
      final clock = FakeClock(DateTime(2026, 11, 23, 8, 15));
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryMedsViewModel(DriftMedRepository(db), clock: clock);

      final med = await vm.addMedication(
        name: 'Vitamin C',
        dosage: '500 mg',
        scheduleMinutesOfDay: const [8 * 60, 20 * 60],
      );
      expect(vm.todayAdherence.scheduledDoses, 2);
      expect(vm.todayAdherence.takenDoses, 0);
      expect(vm.takenDoseIndicesToday(med.id), isEmpty);
      expect(vm.nextDoseAt(med), DateTime(2026, 11, 23, 20, 0));

      await vm.markDoseTaken(med.id, 0);
      expect(vm.todayAdherence.takenDoses, 1);
      expect(vm.todayAdherence.adherenceRatio, closeTo(0.5, 1e-6));
      expect(vm.takenDoseIndicesToday(med.id), {0});
    },
  );
}
