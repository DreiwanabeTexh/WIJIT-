import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/drift_deferred_queue_repository.dart';
import 'package:wijit/data/db/drift_reminder_repository.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/fakes/in_memory_deferred_queue_repository.dart';
import 'package:wijit/data/fakes/in_memory_reminder_repository.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/repositories/deferred_queue_repository.dart';
import 'package:wijit/data/repositories/reminder_repository.dart';

void _runStreamSuite(
  String label,
  Future<({ReminderRepository reminders, DeferredQueueRepository deferred})>
  Function()
  createRepos,
) {
  final t0 = DateTime(2026, 11, 25, 10, 0);

  group(label, () {
    test(
      'ReminderRepository.watchAll emits initial snapshot and live mutations',
      () async {
        final repos = await createRepos();
        final snapshots = <List<Reminder>>[];
        final sub = repos.reminders.watchAll().listen(snapshots.add);
        addTearDown(sub.cancel);

        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots, isNotEmpty);
        expect(snapshots.last, isEmpty);

        final created = await repos.reminders.create(
          ReminderDraft(
            title: 'Water',
            kind: ReminderKind.water,
            priority: ReminderPriority.soft,
            scheduleType: ReminderScheduleType.interval,
            intervalMinutes: 60,
            createdAt: t0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots.last.map((r) => r.id), [created.id]);
        expect(snapshots.last.first.enabled, isTrue);

        await repos.reminders.setEnabled(
          created.id,
          false,
          updatedAt: t0.add(const Duration(minutes: 1)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots.last.first.enabled, isFalse);

        await repos.reminders.delete(created.id);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots.last, isEmpty);
      },
    );

    test(
      'DeferredQueueRepository.watchPending emits live enqueue and dismiss updates',
      () async {
        final repos = await createRepos();
        final snapshots = <List<DeferredNudge>>[];
        final sub = repos.deferred.watchPending(now: t0).listen(snapshots.add);
        addTearDown(sub.cancel);

        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots, isNotEmpty);
        expect(snapshots.last, isEmpty);

        final nudge = await repos.deferred.enqueue(
          DeferredNudgeDraft(
            reminderId: 1,
            title: 'Water',
            reason: SuppressionReason.game,
            queuedAt: t0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots.last.map((n) => n.id), [nudge.id]);

        await repos.deferred.dismiss(nudge.id);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(snapshots.last, isEmpty);
      },
    );
  });
}

void main() {
  _runStreamSuite(
    'In-memory reactive repository streams',
    () async => (
      reminders: InMemoryReminderRepository(),
      deferred: InMemoryDeferredQueueRepository(),
    ),
  );

  _runStreamSuite('Drift SQLite reactive repository streams', () async {
    final db = WijitDatabase.inMemory();
    addTearDown(db.close);
    return (
      reminders: DriftReminderRepository(db),
      deferred: DriftDeferredQueueRepository(db),
    );
  });
}
