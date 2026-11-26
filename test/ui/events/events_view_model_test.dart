import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_event_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/events/events_view_model.dart';

void _runEventsContractTests(
  String label,
  Future<EventsViewModel> Function(FakeClock clock) createEmptyVm,
) {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  group(label, () {
    test(
      'adds, filters birthdays, edits and deletes events with notifications',
      () async {
        final clock = FakeClock(t0);
        final vm = await createEmptyVm(clock);
        var notifications = 0;
        vm.addListener(() => notifications++);

        final defense = await vm.addEvent(
          title: 'Final Defense',
          eventDate: DateTime(2026, 12, 10, 14, 0),
          description: 'CICS panel',
        );
        final bday = await vm.addEvent(
          title: 'Teammate Birthday',
          eventDate: DateTime(2004, 12, 20, 9, 0),
          isBirthday: true,
        );

        expect(bday.recurYearly, isTrue);
        expect(bday.isAllDay, isTrue);
        expect(vm.events, hasLength(2));
        expect(vm.birthdays, [bday]);

        vm.setBirthdaysOnly(true);
        expect(vm.birthdaysOnly, isTrue);
        expect(vm.visibleEvents, [bday]);

        vm.setBirthdaysOnly(false);
        expect(vm.visibleEvents, hasLength(2));

        clock.advance(const Duration(minutes: 10));
        await vm.editEvent(
          defense.copyWith(
            title: 'Final Capstone Defense',
            updatedAt: clock.now(),
          ),
        );
        expect(
          vm.events.firstWhere((e) => e.id == defense.id).title,
          'Final Capstone Defense',
        );

        await vm.deleteEvent(bday.id);
        expect(vm.birthdays, isEmpty);
        expect(vm.events, hasLength(1));
        expect(notifications, greaterThanOrEqualTo(6));
      },
    );

    test('clearError clears validation errorMessage', () async {
      final vm = await createEmptyVm(FakeClock(t0));
      await expectLater(
        () => vm.addEvent(title: ' ', eventDate: t0),
        throwsArgumentError,
      );
      expect(vm.errorMessage, isNotNull);
      vm.clearError();
      expect(vm.errorMessage, isNull);
    });

    test(
      'acknowledgeEvent persists acknowledgedOccurrence and clears due state',
      () async {
        final clock = FakeClock(DateTime(2026, 12, 10, 13, 30));
        final vm = await createEmptyVm(clock);
        final defense = await vm.addEvent(
          title: 'Final Defense',
          eventDate: DateTime(2026, 12, 10, 14, 0),
          remindBeforeMinutes: 60,
        );
        expect(defense.isDueAt(clock.now()), isTrue);

        await vm.acknowledgeEvent(defense.id);
        final updated = vm.events.firstWhere((e) => e.id == defense.id);
        expect(updated.acknowledgedOccurrence, DateTime(2026, 12, 10, 14, 0));
        expect(updated.isDueAt(clock.now()), isFalse);
        expect(vm.isDueNow(updated), isFalse);
      },
    );

    test(
      'upcomingEvents returns enabled events and yearly birthdays within horizon',
      () async {
        final clock = FakeClock(DateTime(2026, 11, 25, 9, 0));
        final vm = await createEmptyVm(clock);

        final soonBday = await vm.addEvent(
          title: 'Friend Birthday',
          eventDate: DateTime(2004, 12, 1, 9, 0),
          isBirthday: true,
        );
        final farEvent = await vm.addEvent(
          title: 'Next semester',
          eventDate: DateTime(2027, 2, 1, 9, 0),
        );

        final upcoming = vm.upcomingEvents(horizon: const Duration(days: 14));
        expect(upcoming.map((e) => e.id), [soonBday.id]);
        expect(upcoming.map((e) => e.id), isNot(contains(farEvent.id)));
      },
    );
  });
}

void main() {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  test(
    'FakeEventsViewModel provides seeded events including at least one birthday',
    () {
      final EventsViewModel vm = FakeEventsViewModel(clock: FakeClock(t0));
      expect(vm.events, isNotEmpty);
      expect(vm.birthdays, isNotEmpty);
      expect(vm.birthdaysOnly, isFalse);
      expect(vm.visibleEvents, vm.events);
    },
  );

  _runEventsContractTests(
    'FakeEventsViewModel (EventsViewModel contract)',
    (clock) async => FakeEventsViewModel(clock: clock, seeded: false),
  );

  _runEventsContractTests(
    'RepositoryEventsViewModel backed by Drift SQLite (EventsViewModel contract)',
    (clock) async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryEventsViewModel(
        DriftEventRepository(db),
        clock: clock,
      );
      await vm.refresh();
      return vm;
    },
  );
}
