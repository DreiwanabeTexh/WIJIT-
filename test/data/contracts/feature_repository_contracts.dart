import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/medication.dart';
import 'package:wijit/data/models/note.dart';
import 'package:wijit/data/models/schedule_event.dart';
import 'package:wijit/data/models/timer_entry.dart';
import 'package:wijit/data/repositories/event_repository.dart';
import 'package:wijit/data/repositories/med_repository.dart';
import 'package:wijit/data/repositories/note_repository.dart';
import 'package:wijit/data/repositories/timer_repository.dart';

/// Shared contract suite for `NoteRepository`.
void runNoteRepositoryContractTests(
  Future<NoteRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 8, 0);
  final t1 = DateTime(2026, 11, 22, 9, 0);
  final t2 = DateTime(2026, 11, 22, 10, 0);

  group('NoteRepository contract', () {
    test('orders pinned first then updatedAt desc, supports CRUD', () async {
      final repo = await createRepo();

      final n1 = await repo.create(
        NoteDraft(title: 'Older unpinned', content: 'a', createdAt: t0),
      );
      final n2 = await repo.create(
        NoteDraft(title: 'Newer unpinned', content: 'b', createdAt: t1),
      );
      final n3 = await repo.create(
        NoteDraft(
          title: 'Pinned note',
          content: 'c',
          isPinned: true,
          createdAt: t0,
        ),
      );

      expect(await repo.getById(n1.id), n1);
      expect(await repo.getById(9999), isNull);
      expect((await repo.getAll()).map((n) => n.id).toList(), [
        n3.id,
        n2.id,
        n1.id,
      ]);

      final edited = n1.copyWith(title: 'Edited', updatedAt: t2);
      await repo.update(edited);
      expect((await repo.getAll()).map((n) => n.id).toList(), [
        n3.id,
        n1.id,
        n2.id,
      ]);
      expect(() => repo.update(edited.copyWith(id: 9999)), throwsStateError);

      await repo.delete(n2.id);
      await repo.delete(9999);
      expect(await repo.getById(n2.id), isNull);
    });
  });
}

/// Shared contract suite for `TimerRepository`.
void runTimerRepositoryContractTests(
  Future<TimerRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 8, 0);
  final t1 = DateTime(2026, 11, 22, 8, 10);
  final t2 = DateTime(2026, 11, 22, 8, 20);

  group('TimerRepository contract', () {
    test(
      'supports CRUD and returns only running timers with endsAt <= now',
      () async {
        final repo = await createRepo();

        final idle = await repo.create(
          TimerEntryDraft(
            label: 'Idle timer',
            durationSeconds: 300,
            createdAt: t0,
          ),
        );
        final runningSoon = await repo.create(
          TimerEntryDraft(
            label: 'Tea',
            durationSeconds: 600,
            status: TimerStatus.running,
            startedAt: t0,
            endsAt: t1,
            createdAt: t0,
          ),
        );
        final runningLater = await repo.create(
          TimerEntryDraft(
            label: 'Study',
            durationSeconds: 1200,
            status: TimerStatus.running,
            startedAt: t0,
            endsAt: t2,
            createdAt: t0,
          ),
        );

        expect(await repo.getAll(), hasLength(3));
        expect(await repo.getById(idle.id), idle);
        expect(await repo.getDue(t0), isEmpty);
        expect(await repo.getDue(t1), [runningSoon]);
        expect(await repo.getDue(t2), [runningSoon, runningLater]);

        // Pausing runningSoon removes it from due timers
        await repo.update(
          runningSoon.copyWith(
            status: TimerStatus.paused,
            remainingSeconds: 120,
            endsAt: null,
            updatedAt: t1,
          ),
        );
        expect(await repo.getDue(t2), [runningLater]);
        expect(() => repo.update(idle.copyWith(id: 9999)), throwsStateError);

        await repo.delete(idle.id);
        await repo.delete(9999);
        expect(await repo.getAll(), hasLength(2));
      },
    );
  });
}

/// Shared contract suite for `MedRepository`.
void runMedRepositoryContractTests(
  Future<MedRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 8, 0);
  final t1 = DateTime(2026, 11, 22, 8, 5);

  group('MedRepository contract', () {
    test('supports CRUD, sorting, enable toggle and markTaken', () async {
      final repo = await createRepo();

      final evening = await repo.create(
        MedicationDraft(
          name: 'Zinc',
          dosage: '1 tablet',
          scheduleMinutesOfDay: const [1200],
          createdAt: t0,
        ),
      );
      final morning = await repo.create(
        MedicationDraft(
          name: 'Vitamin C',
          dosage: '500 mg',
          scheduleMinutesOfDay: const [480, 1200],
          createdAt: t0,
        ),
      );

      expect((await repo.getAll()).map((m) => m.id).toList(), [
        morning.id,
        evening.id,
      ]);
      expect(await repo.getEnabled(), hasLength(2));

      await repo.setEnabled(evening.id, false, updatedAt: t1);
      expect(await repo.getEnabled(), [morning]);

      await repo.markTaken(morning.id, t1);
      final taken = await repo.getById(morning.id);
      expect(taken?.lastTakenAt, t1);
      expect(taken?.updatedAt, t1);

      await repo.update(morning.copyWith(dosage: '1000 mg', updatedAt: t1));
      expect((await repo.getById(morning.id))?.dosage, '1000 mg');
      expect(() => repo.update(morning.copyWith(id: 9999)), throwsStateError);

      await repo.delete(evening.id);
      await repo.delete(9999);
      expect(await repo.getAll(), hasLength(1));
    });
  });
}

/// Shared contract suite for `EventRepository`.
void runEventRepositoryContractTests(
  Future<EventRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 8, 0);

  group('EventRepository contract', () {
    test(
      'supports CRUD, upcoming window with yearly/leap birthdays, and getDue',
      () async {
        final repo = await createRepo();

        final defense = await repo.create(
          ScheduleEventDraft(
            title: 'Final Defense',
            eventDate: DateTime(2026, 12, 10, 14, 0),
            remindBeforeMinutes: 60,
            createdAt: t0,
          ),
        );
        final leapBday = await repo.create(
          ScheduleEventDraft(
            title: 'Leap Birthday',
            eventDate: DateTime(2000, 2, 29, 9, 0),
            isBirthday: true,
            remindBeforeMinutes: 30,
            createdAt: t0,
          ),
        );
        final disabled = await repo.create(
          ScheduleEventDraft(
            title: 'Muted Event',
            eventDate: DateTime(2026, 12, 10, 15, 0),
            enabled: false,
            createdAt: t0,
          ),
        );

        expect(await repo.getAll(), hasLength(3));
        expect(await repo.getById(defense.id), defense);
        expect(disabled.enabled, isFalse);

        // Upcoming window in Dec 2026 includes defense only (excludes disabled)
        final decUpcoming = await repo.getUpcoming(
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 31),
        );
        expect(decUpcoming, [defense]);

        // Upcoming window in Feb 2027 (non-leap year) includes Feb 29 birthday on Feb 28
        final febUpcoming = await repo.getUpcoming(
          DateTime(2027, 2, 1),
          DateTime(2027, 2, 28, 23, 59),
        );
        expect(febUpcoming, [leapBday]);

        // getDue checks the active [occ - remindBeforeMinutes, occ] window
        expect(await repo.getDue(DateTime(2026, 12, 10, 12, 59)), isEmpty);
        expect(await repo.getDue(DateTime(2026, 12, 10, 13, 0)), [defense]);
        expect(await repo.getDue(DateTime(2026, 12, 10, 14, 1)), isEmpty);

        // Leap birthday due 30 min before 09:00 on Feb 28, 2027
        expect(await repo.getDue(DateTime(2027, 2, 28, 8, 30)), [leapBday]);

        final edited = defense.copyWith(title: 'Capstone Defense');
        await repo.update(edited);
        expect((await repo.getById(defense.id))?.title, 'Capstone Defense');
        expect(() => repo.update(edited.copyWith(id: 9999)), throwsStateError);

        await repo.delete(disabled.id);
        await repo.delete(9999);
        expect(await repo.getAll(), hasLength(2));
      },
    );
  });
}
