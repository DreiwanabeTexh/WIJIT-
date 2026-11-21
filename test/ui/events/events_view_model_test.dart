import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/events/events_view_model.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  group('FakeEventsViewModel (EventsViewModel contract)', () {
    test('provides seeded events including at least one birthday', () {
      final EventsViewModel vm = FakeEventsViewModel(clock: FakeClock(t0));
      expect(vm.events, isNotEmpty);
      expect(vm.birthdays, isNotEmpty);
      expect(vm.birthdaysOnly, isFalse);
      expect(vm.visibleEvents, vm.events);
    });

    test(
      'adds, filters birthdays, edits and deletes events with notifications',
      () async {
        final clock = FakeClock(t0);
        final EventsViewModel vm = FakeEventsViewModel(
          clock: clock,
          seeded: false,
        );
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
  });
}
