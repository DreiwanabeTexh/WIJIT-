import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/fakes/in_memory_note_repository.dart';
import 'package:wijit/data/fakes/in_memory_timer_repository.dart';
import 'package:wijit/data/features/notes_feature.dart';
import 'package:wijit/data/features/timer_feature.dart';
import 'package:wijit/data/models/timer_entry.dart';
import 'package:wijit/domain/clock.dart';

void main() {
  final t0 = DateTime(2026, 11, 23, 10, 0);

  group('NotesFeature', () {
    test('supports create, edit, pin toggle, search and delete', () async {
      final clock = FakeClock(t0);
      final feature = NotesFeature(InMemoryNoteRepository(), clock);

      final n1 = await feature.create(
        title: 'Groceries',
        content: 'Buy bottled water',
      );
      clock.advance(const Duration(minutes: 5));
      final n2 = await feature.create(
        title: 'Lab slides',
        content: 'Add architecture diagram',
      );

      expect((await feature.listAll()).map((n) => n.id), [n2.id, n1.id]);

      // Toggle pin puts n1 at the top
      await feature.togglePin(n1.id);
      expect((await feature.listAll()).first.id, n1.id);

      // Case-insensitive search matches title or content
      expect((await feature.search('WATER')).map((n) => n.id), [n1.id]);
      expect((await feature.search('diagram')).map((n) => n.id), [n2.id]);
      expect((await feature.search('   ')).length, 2);

      // Edit updates content and updatedAt from clock
      clock.advance(const Duration(minutes: 5));
      final edited = await feature.edit(
        n2.id,
        title: 'Defense slides',
        content: 'Include privacy audit',
      );
      expect(edited.title, 'Defense slides');
      expect(edited.updatedAt, clock.now());

      // Delete removes note cleanly
      await feature.delete(n1.id);
      expect((await feature.listAll()).map((n) => n.id), [n2.id]);
    });
  });

  group('TimerFeature', () {
    test(
      'supports create, edit, start, pause, resume, live remaining, due and complete',
      () async {
        final clock = FakeClock(t0);
        final feature = TimerFeature(InMemoryTimerRepository(), clock);

        final created = await feature.create(
          label: 'Focus',
          durationSeconds: 300,
        );
        expect(feature.remainingSecondsFor(created), 300);

        final edited = await feature.edit(
          created.id,
          label: 'Study sprint',
          durationSeconds: 600,
        );
        expect(edited.label, 'Study sprint');
        expect(edited.durationSeconds, 600);
        expect(edited.remainingSeconds, 600);

        final started = await feature.start(edited.id);
        expect(started.status, TimerStatus.running);
        expect(started.endsAt, t0.add(const Duration(seconds: 600)));

        // Advance 2 min -> 480s remaining, not due yet
        clock.advance(const Duration(seconds: 120));
        expect(feature.remainingSecondsFor(started), 480);
        expect(await feature.getDue(), isEmpty);

        // Pause -> freezes at 480s remaining
        final paused = await feature.pause(edited.id);
        expect(paused.status, TimerStatus.paused);
        expect(paused.remainingSeconds, 480);
        expect(paused.endsAt, isNull);

        // Wait 5 min while paused -> remaining does not decay
        clock.advance(const Duration(minutes: 5));
        expect(feature.remainingSecondsFor(paused), 480);

        // Resume -> ends 480s after resumed timestamp
        final resumed = await feature.start(edited.id);
        expect(resumed.status, TimerStatus.running);
        expect(resumed.endsAt, clock.now().add(const Duration(seconds: 480)));

        // Advance past endsAt -> reported due, then completeDueTimers transitions it
        clock.advance(const Duration(seconds: 480));
        expect((await feature.getDue()).map((t) => t.id), [edited.id]);

        final completed = await feature.completeDueTimers();
        expect(completed, hasLength(1));
        expect(completed.first.status, TimerStatus.completed);
        expect(completed.first.remainingSeconds, 0);
        expect(await feature.getDue(), isEmpty);

        // Reset returns timer to idle full duration, then delete removes it
        final reset = await feature.reset(edited.id);
        expect(reset.status, TimerStatus.idle);
        expect(reset.remainingSeconds, 600);

        await feature.delete(edited.id);
        expect(await feature.listAll(), isEmpty);
      },
    );
  });
}
