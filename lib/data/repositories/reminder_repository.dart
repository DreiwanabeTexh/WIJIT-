import '../models/reminder.dart';

/// Local storage contract for `reminders` and `reminder_instances`.
/// Pure Dart (constitution II): usable directly by `lib/domain/`.
abstract class ReminderRepository {
  Future<List<Reminder>> getAll();
  Stream<List<Reminder>> watchAll();
  Future<List<Reminder>> getEnabled();
  Future<List<Reminder>> getByKind(ReminderKind kind);
  Future<Reminder?> getById(int id);
  Future<Reminder> create(ReminderDraft draft);
  Future<void> update(Reminder reminder);
  Future<void> setEnabled(int id, bool enabled, {required DateTime updatedAt});

  /// Deletes the reminder and cascades deletion of its instances.
  /// Deleting a missing ID is a safe no-op.
  Future<void> delete(int id);

  /// Pending instances with `scheduledFor <= now` plus snoozed instances with
  /// `snoozedUntil <= now`, ordered ascending by effective due time then ID.
  Future<List<ReminderInstance>> getDueInstances(DateTime now);

  /// Most recent instance for [reminderId] by `scheduledFor` descending then
  /// ID descending, or `null` if none exists.
  Future<ReminderInstance?> getLatestInstance(int reminderId);

  /// Instances the user acted on (done) at or after [since], for OJO's
  /// nightly recap (D47).
  Future<List<ReminderInstance>> getActedSince(DateTime since);

  Future<ReminderInstance> createInstance(ReminderInstanceDraft draft);

  Future<void> updateInstanceStatus(
    int instanceId,
    ReminderInstanceStatus status, {
    DateTime? snoozedUntil,
    DateTime? actedAt,
    required DateTime updatedAt,
  });

  Future<void> deleteInstancesForReminder(int reminderId);
}
