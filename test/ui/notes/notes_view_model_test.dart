import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_note_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/notes/notes_view_model.dart';

void _runNotesContractTests(
  String label,
  Future<NotesViewModel> Function(FakeClock clock) createEmptyVm,
) {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  group(label, () {
    test('adds, edits, pins, deletes notes and notifies listeners', () async {
      final clock = FakeClock(t0);
      final vm = await createEmptyVm(clock);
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
      final vm = await createEmptyVm(FakeClock(t0));
      await expectLater(
        () => vm.addNote(title: '  ', content: 'body'),
        throwsArgumentError,
      );
      expect(vm.errorMessage, isNotNull);
      vm.clearError();
      expect(vm.errorMessage, isNull);
    });

    test(
      'filters notes case-insensitively by title or content via setSearchQuery',
      () async {
        final vm = await createEmptyVm(FakeClock(t0));
        await vm.addNote(
          title: 'Lab checklist',
          content: 'USB cable',
          isPinned: true,
        );
        await vm.addNote(title: 'Groceries', content: 'Bring water bottle');

        expect(vm.searchQuery, '');
        expect(vm.filteredNotes, hasLength(2));

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.setSearchQuery('WATER');
        expect(vm.searchQuery, 'WATER');
        expect(vm.filteredNotes.map((n) => n.title), ['Groceries']);
        expect(notifications, 1);

        // No-op when setting same query
        vm.setSearchQuery('WATER');
        expect(notifications, 1);

        vm.setSearchQuery('');
        expect(vm.filteredNotes, hasLength(2));
      },
    );
  });
}

void main() {
  final t0 = DateTime(2026, 11, 22, 9, 0);

  test(
    'FakeNotesViewModel provides seeded notes by default and empty override',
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

  _runNotesContractTests(
    'FakeNotesViewModel (NotesViewModel contract)',
    (clock) async => FakeNotesViewModel(clock: clock, seeded: false),
  );

  _runNotesContractTests(
    'RepositoryNotesViewModel backed by Drift SQLite (NotesViewModel contract)',
    (clock) async {
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final vm = RepositoryNotesViewModel(
        DriftNoteRepository(db),
        clock: clock,
      );
      await vm.refresh();
      return vm;
    },
  );
}
