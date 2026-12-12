import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/ui/app/app_controller.dart';
import 'package:wijit/ui/app/sample_data.dart';
import 'package:wijit/ui/app/ui_prefs.dart';

class _PrefsStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};

  @override
  Future<void> write(Map<String, Object?> json) async {}
}

void main() {
  late AppController app;
  final now = DateTime(2026, 12, 12, 10);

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

  test('fills meds, alarms, events, notes and timers for a demo', () async {
    final added = await fillSampleData(app, now);
    final m = app.models!;
    expect(m.meds.medications.map((x) => x.name), contains('Losartan'));
    expect(m.meds.medications, hasLength(3));
    expect(m.alarms.alarms, hasLength(2));
    expect(m.events.events, hasLength(3)); // birthdays included
    expect(m.notes.notes, hasLength(4));
    expect(m.timers.timers, hasLength(3));
    expect(added, 15);
  });

  test('the 8 PM meds dose is there for the script (Joy)', () async {
    await fillSampleData(app, now);
    final losartan = app.models!.meds.medications.firstWhere(
      (x) => x.name == 'Losartan',
    );
    expect(losartan.scheduleMinutesOfDay, [20 * 60]);
  });

  test('running it twice adds nothing new', () async {
    await fillSampleData(app, now);
    expect(await fillSampleData(app, now), 0);
    expect(app.models!.notes.notes, hasLength(4));
  });

  test('events are in the future', () async {
    await fillSampleData(app, now);
    final m = app.models!;
    for (final e in m.events.events) {
      expect(e.eventDate.isAfter(now), isTrue, reason: e.title);
    }
  });
}
