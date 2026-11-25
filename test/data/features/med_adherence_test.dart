import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_med_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/fakes/in_memory_med_repository.dart';
import 'package:wijit/data/features/med_feature.dart';
import 'package:wijit/data/repositories/med_repository.dart';
import 'package:wijit/domain/clock.dart';

void _runMedAdherenceSuite(
  String label,
  Future<MedRepository> Function() createRepo,
) {
  group(label, () {
    test(
      'tracks per-dose completion, daily adherence ratio, nextDoseAt, and per-dose getDue',
      () async {
        // Monday 2026-11-23 08:10
        final clock = FakeClock(DateTime(2026, 11, 23, 8, 10));
        final repo = await createRepo();
        final feature = MedFeature(repo, clock);

        final vitamin = await feature.create(
          name: 'Vitamin C',
          dosage: '500 mg',
          scheduleMinutesOfDay: const [8 * 60, 20 * 60],
        );
        // Weekday-only med that does NOT apply on Sunday (day 7)
        final mondayMed = await feature.create(
          name: 'Iron',
          dosage: '65 mg',
          scheduleMinutesOfDay: const [12 * 60],
          repeatDays: const {1, 3, 5},
        );
        // Disabled med should not count toward adherence
        await feature.create(
          name: 'Paused Med',
          dosage: '10 mg',
          scheduleMinutesOfDay: const [14 * 60],
          enabled: false,
        );

        // Before taking anything: 3 scheduled doses today (2 Vitamin C + 1 Iron), 0 taken.
        final initial = await feature.getDailyAdherence();
        expect(initial.scheduledDoses, 3);
        expect(initial.takenDoses, 0);
        expect(initial.adherenceRatio, 0.0);
        expect(initial.takenIndicesFor(vitamin.id), isEmpty);

        // Next dose for Vitamin C at 08:10 is today 20:00.
        expect(feature.nextDoseAt(vitamin), DateTime(2026, 11, 23, 20, 0));

        // Mark dose #0 (08:00) taken via markDoseTaken -> 1/3 taken, 08:00 no longer due!
        await feature.markDoseTaken(vitamin.id, 0);
        expect(await feature.getDue(), isEmpty);

        final afterDose0 = await feature.getDailyAdherence();
        expect(afterDose0.scheduledDoses, 3);
        expect(afterDose0.takenDoses, 1);
        expect(afterDose0.adherenceRatio, closeTo(1 / 3, 1e-6));
        expect(afterDose0.takenIndicesFor(vitamin.id), {0});

        // Advance to 12:15 -> Iron dose #0 is due; markTaken(id) logs dose #0 too!
        clock.advance(const Duration(hours: 4, minutes: 5)); // 12:15
        expect((await feature.getDue()).map((d) => d.medication.id), [
          mondayMed.id,
        ]);
        await feature.markTaken(mondayMed.id);

        final afterIron = await feature.getDailyAdherence();
        expect(afterIron.takenDoses, 2);
        expect(afterIron.takenIndicesFor(mondayMed.id), {0});

        // Advance to 20:05 -> Vitamin C dose #1 IS due; marking it taken reaches 100%!
        clock.advance(const Duration(hours: 7, minutes: 50)); // 20:05
        final dueEvening = await feature.getDue();
        expect(dueEvening, hasLength(1));
        expect(dueEvening.first.medication.id, vitamin.id);
        expect(dueEvening.first.doseIndex, 1);

        await feature.markDoseTaken(vitamin.id, 1);
        final endOfDay = await feature.getDailyAdherence();
        expect(endOfDay.scheduledDoses, 3);
        expect(endOfDay.takenDoses, 3);
        expect(endOfDay.adherenceRatio, 1.0);
        expect(endOfDay.takenIndicesFor(vitamin.id), {0, 1});

        // Duplicate markDoseTaken on the same dose does not inflate takenDoses past scheduledDoses
        await feature.markDoseTaken(vitamin.id, 1);
        final afterDup = await feature.getDailyAdherence();
        expect(afterDup.takenDoses, 3);
        expect(afterDup.adherenceRatio, 1.0);

        // Next day (Tuesday, weekday 2) -> Iron not scheduled, only Vitamin C's 2 doses count.
        final tuesday = await feature.getDailyAdherence(
          day: DateTime(2026, 11, 24),
        );
        expect(tuesday.scheduledDoses, 2);
        expect(tuesday.takenDoses, 0);
      },
    );
  });
}

void main() {
  _runMedAdherenceSuite(
    'InMemoryMedRepository adherence',
    () async => InMemoryMedRepository(),
  );

  _runMedAdherenceSuite('DriftMedRepository adherence', () async {
    final db = WijitDatabase.inMemory();
    addTearDown(db.close);
    return DriftMedRepository(db);
  });
}
