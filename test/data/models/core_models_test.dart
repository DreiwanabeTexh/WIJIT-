import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/app_settings.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/quiet_app.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 8, 0);
  final t1 = DateTime(2026, 11, 22, 9, 0);

  group('Reminder & ReminderDraft', () {
    test('supports interval schedule, value equality and copyWith', () {
      final a = Reminder(
        id: 1,
        title: 'Drink water',
        message: 'Had some water lately?',
        kind: ReminderKind.water,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.interval,
        intervalMinutes: 45,
        enabled: true,
        createdAt: t0,
        updatedAt: t0,
      );
      final b = a.copyWith();
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));

      final updated = a.copyWith(intervalMinutes: 60, enabled: false);
      expect(updated.intervalMinutes, 60);
      expect(updated.enabled, isFalse);
      expect(updated, isNot(equals(a)));
    });

    test('trims title and rejects blank title', () {
      final draft = ReminderDraft(
        title: '  Hydrate  ',
        kind: ReminderKind.water,
        priority: ReminderPriority.soft,
        scheduleType: ReminderScheduleType.interval,
        intervalMinutes: 30,
        createdAt: t0,
      );
      expect(draft.title, 'Hydrate');

      expect(
        () => ReminderDraft(
          title: '   ',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 30,
          createdAt: t0,
        ),
        throwsArgumentError,
      );
    });

    test('validates schedule-specific fields', () {
      // interval requires positive intervalMinutes
      expect(
        () => ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 0,
          createdAt: t0,
        ),
        throwsArgumentError,
      );

      // dailyTime requires 0..1439
      expect(
        () => ReminderDraft(
          title: 'Bedtime',
          kind: ReminderKind.bedtime,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.dailyTime,
          timeOfDayMinutes: 1440,
          createdAt: t0,
        ),
        throwsArgumentError,
      );

      // weeklyDays requires non-empty valid ISO weekdays 1..7
      expect(
        () => ReminderDraft(
          title: 'Weekday alarm',
          kind: ReminderKind.alarm,
          priority: ReminderPriority.hard,
          scheduleType: ReminderScheduleType.weeklyDays,
          timeOfDayMinutes: 420,
          repeatDays: const {},
          createdAt: t0,
        ),
        throwsArgumentError,
      );
      expect(
        () => ReminderDraft(
          title: 'Bad day alarm',
          kind: ReminderKind.alarm,
          priority: ReminderPriority.hard,
          scheduleType: ReminderScheduleType.weeklyDays,
          timeOfDayMinutes: 420,
          repeatDays: const {0, 8},
          createdAt: t0,
        ),
        throwsArgumentError,
      );

      // oneOff requires scheduledAt
      expect(
        () => ReminderDraft(
          title: 'One-off',
          kind: ReminderKind.custom,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.oneOff,
          createdAt: t0,
        ),
        throwsArgumentError,
      );
    });

    test('ReminderInstance validates snoozedUntil when snoozed', () {
      expect(
        () => ReminderInstanceDraft(
          reminderId: 1,
          scheduledFor: t0,
          status: ReminderInstanceStatus.snoozed,
          updatedAt: t0,
        ),
        throwsArgumentError,
      );

      final instance = ReminderInstance(
        id: 2,
        reminderId: 1,
        scheduledFor: t0,
        status: ReminderInstanceStatus.snoozed,
        snoozedUntil: t1,
        updatedAt: t0,
      );
      expect(instance.effectiveDueAt, t1);
      expect(
        instance
            .copyWith(status: ReminderInstanceStatus.acted, actedAt: t1)
            .actedAt,
        t1,
      );
    });
  });

  group('DeferredNudge & DeferredNudgeDraft', () {
    test(
      'stores suppression reason enum and validates expiry after queuedAt',
      () {
        final nudge = DeferredNudge(
          id: 1,
          reminderId: 4,
          title: 'Drink water',
          message: 'Take a quick sip!',
          reason: SuppressionReason.game,
          status: DeferredNudgeStatus.queued,
          queuedAt: t0,
          expiresAt: t1,
        );
        expect(nudge, equals(nudge.copyWith()));
        expect(nudge.isExpiredAt(t0), isFalse);
        expect(nudge.isExpiredAt(t1), isTrue);

        expect(
          () => DeferredNudgeDraft(
            reminderId: 4,
            title: 'Drink water',
            reason: SuppressionReason.game,
            queuedAt: t1,
            expiresAt: t0,
          ),
          throwsArgumentError,
        );

        expect(
          () => DeferredNudgeDraft(
            reminderId: 4,
            title: '   ',
            reason: SuppressionReason.dnd,
            queuedAt: t0,
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('QuietApp', () {
    test('trims values, enforces non-empty package and name, has equality', () {
      final app = QuietApp(
        packageName: '  com.mobile.legends  ',
        displayName: '  Mobile Legends  ',
        addedAt: t0,
      );
      expect(app.packageName, 'com.mobile.legends');
      expect(app.displayName, 'Mobile Legends');
      expect(
        app,
        equals(
          QuietApp(
            packageName: 'com.mobile.legends',
            displayName: 'Mobile Legends',
            addedAt: t0,
          ),
        ),
      );

      expect(
        () => QuietApp(packageName: ' ', displayName: 'Game', addedAt: t0),
        throwsArgumentError,
      );
      expect(
        () => QuietApp(packageName: 'com.game', displayName: '', addedAt: t0),
        throwsArgumentError,
      );
    });
  });

  group('AppSettings', () {
    test(
      'defaults obey constitution V (8-12s retract) and spec 011 (opt-in bg)',
      () {
        const defaults = AppSettings.defaults();
        expect(defaults.overlayCorner, OverlayCorner.bottomRight);
        expect(defaults.retractSeconds, inInclusiveRange(8, 12));
        expect(defaults.defaultSnoozeMinutes, greaterThan(0));
        expect(defaults.hardRemindersBypassDnd, isFalse);
        expect(defaults.backgroundModeEnabled, isFalse);
      },
    );

    test('rejects retractSeconds outside 8..12 and non-positive snooze', () {
      expect(() => AppSettings(retractSeconds: 7), throwsArgumentError);
      expect(() => AppSettings(retractSeconds: 13), throwsArgumentError);
      expect(() => AppSettings(defaultSnoozeMinutes: 0), throwsArgumentError);

      final ok = AppSettings(
        overlayCorner: OverlayCorner.bottomLeft,
        retractSeconds: 8,
        defaultSnoozeMinutes: 15,
        hardRemindersBypassDnd: true,
        backgroundModeEnabled: true,
      );
      expect(
        ok,
        equals(
          const AppSettings.defaults().copyWith(
            overlayCorner: OverlayCorner.bottomLeft,
            retractSeconds: 8,
            defaultSnoozeMinutes: 15,
            hardRemindersBypassDnd: true,
            backgroundModeEnabled: true,
          ),
        ),
      );
    });
  });
}
