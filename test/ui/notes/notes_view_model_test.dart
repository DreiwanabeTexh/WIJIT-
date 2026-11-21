import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/notes/notes_view_model.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  group('FakeNotesViewModel (NotesViewModel contract)', () {
    test(
      'provides seeded sample notes by default and supports empty override',
      () {
        final NotesViewModel seeded = FakeNotesViewModel(clock: FakeClock(t0));
        expect(seeded.notes, isNotEmpty);

        final NotesViewModel empty = FakeNotesViewModel(
          clock: FakeClock(t0),
          seeded: false,
        );
        expect(empty.notes, isEmpty);
      },
    );

    test('adds, edits, pins, deletes notes and notifies listeners', () async {
      final clock = FakeClock(t0);
      final NotesViewModel vm = FakeNotesViewModel(clock: clock, seeded: false);
      var notifications = 0;
      vm.addListener(() => notifications++);

      final a = await vm.addNote(title: 'First note', content: 'Hello');
      clock.advance(const Duration(minutes: 5));
      final b = await vm.addNote(title: 'Second note', content: 'World');
      expect(vm.notes.map((n) => n.id).toList(), [b.id, a.id]);

      await vm.togglePin(a.id);
      expect(vm.notes.first.id, a.id);
      expect(vm.notes.first.isPinned, isTrue);

      clock.advance(const Duration(minutes: 5));
      await vm.editNote(
        b.copyWith(title: 'Second edited', updatedAt: clock.now()),
      );
      expect(vm.notes.firstWhere((n) => n.id == b.id).title, 'Second edited');

      await vm.deleteNote(a.id);
      expect(vm.notes.map((n) => n.id).toList(), [b.id]);

      await vm.refresh();
      expect(vm.notes, hasLength(1));
      expect(notifications, greaterThanOrEqualTo(5));
    });

    test('records errorMessage and throws on blank note title', () async {
      final NotesViewModel vm = FakeNotesViewModel(
        clock: FakeClock(t0),
        seeded: false,
      );
      await expectLater(
        () => vm.addNote(title: '  ', content: 'body'),
        throwsArgumentError,
      );
      expect(vm.errorMessage, isNotNull);
    });
  });
}
