import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/ui/app/app_controller.dart';
import 'package:wijit/ui/app/reminder_drafts.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/screens/reminder_editor.dart';
import 'package:wijit/ui/theme/wj_theme.dart';

class _PrefsStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};

  @override
  Future<void> write(Map<String, Object?> json) async {}
}

/// The dose ("500 mg") shows in the list and in OJO's heads-up, so it must be
/// something you can type and change, not only sample data.
void main() {
  late AppController app;

  setUp(() async {
    app = AppController(
      gate: FakeContextGate(const [], hasOverlay: true),
      prefs: await UiPrefs.load(_PrefsStore()),
      alarmScheduler: FakeAlarmScheduler(const SystemClock()),
      installedApps: FakeInstalledApps(const []),
    );
    await app.attach(WijitData.inMemory());
  });

  tearDown(() => app.dispose());

  test('a new med keeps its dosage', () async {
    final d = EditDraft.blank(WjType.meds)
      ..title = 'Iron'
      ..dosage = ' 65 mg ';
    expect(await saveDraft(app, d), isNull);
    expect(app.models!.meds.medications.single.dosage, '65 mg');
  });

  test('editing a med saves a changed dosage', () async {
    await saveDraft(
      app,
      EditDraft.blank(WjType.meds)
        ..title = 'Iron'
        ..dosage = '65 mg',
    );
    final d = EditDraft.fromMed(app.models!.meds.medications.single)
      ..dosage = '130 mg';
    expect(await saveDraft(app, d), isNull);
    expect(app.models!.meds.medications.single.dosage, '130 mg');
  });

  testWidgets('DosageField writes what you type into the draft', (
    tester,
  ) async {
    final d = EditDraft.blank(WjType.meds)..dosage = '500 mg';
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWjTheme(WjColors.light),
        home: Scaffold(body: DosageField(d: d)),
      ),
    );
    expect(find.text('500 mg'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2 tablets');
    expect(d.dosage, '2 tablets');
  });

  group('event heads-up lead', () {
    Future<EditDraft> saved(int minutes) async {
      final d = EditDraft.blank(WjType.event)
        ..title = 'Group call'
        ..date = DateTime(2026, 12, 13)
        ..time = 19 * 60
        ..headsUpMinutes = minutes;
      expect(await saveDraft(app, d), isNull);
      return EditDraft.fromEvent(app.models!.events.events.single);
    }

    test('a new event is 1 h by default', () async {
      expect(EditDraft.blank(WjType.event).headsUpMinutes, 60);
      expect((await saved(60)).headsUpMinutes, 60);
    });

    test('a picked lead is saved, edited and read back', () async {
      final d = await saved(30);
      expect(d.headsUpMinutes, 30);
      d.headsUpMinutes = 0; // Off
      expect(await saveDraft(app, d), isNull);
      expect(app.models!.events.events.single.remindBeforeMinutes, 0);
    });

    testWidgets('TimingFields offers the lead for events, not birthdays', (
      tester,
    ) async {
      Future<void> show(EditDraft d) => tester.pumpWidget(
        MaterialApp(
          theme: buildWjTheme(WjColors.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) =>
                    TimingFields(d: d, onChanged: () => setState(() {})),
              ),
            ),
          ),
        ),
      );
      final event = EditDraft.blank(WjType.event);
      await show(event);
      expect(find.text('OJO GIVES A HEADS-UP'), findsOneWidget);
      expect(
        find.text('STARTS AT'),
        findsOneWidget,
        reason: "an event's time is when it starts, not a reminder time",
      );
      await tester.tap(find.text('30 min before'));
      await tester.pump();
      expect(event.headsUpMinutes, 30);
      await tester.tap(find.text('Off'));
      await tester.pump();
      expect(event.headsUpMinutes, 0);

      await show(EditDraft.blank(WjType.birthday));
      expect(find.text('OJO GIVES A HEADS-UP'), findsNothing);
    });
  });
}
