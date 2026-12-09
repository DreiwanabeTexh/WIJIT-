import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/ui/app/app_controller.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/app/ui_prefs.dart';

class _PrefsStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};

  @override
  Future<void> write(Map<String, Object?> json) async {}
}

void main() {
  Future<(AppController, FakeContextGate)> build({int? retractSeconds}) async {
    final gate = FakeContextGate(const [], hasOverlay: true);
    final app = AppController(
      gate: gate,
      prefs: await UiPrefs.load(_PrefsStore()),
      alarmScheduler: FakeAlarmScheduler(const SystemClock()),
      installedApps: FakeInstalledApps(const []),
    );
    addTearDown(app.dispose);
    await app.permissions.refresh();
    final data = WijitData.inMemory();
    if (retractSeconds != null) {
      await data.settings.saveSettings(
        (await data.settings.getSettings()).copyWith(
          retractSeconds: retractSeconds,
        ),
      );
    }
    await app.attach(data);
    return (app, gate);
  }

  test('Test a peek asks for the retract time saved in Settings', () async {
    final (app, gate) = await build(retractSeconds: 12);
    expect(await app.testPeek(WjType.water), isNull);
    expect(gate.shownRequests.single.retractSeconds, 12);
  });

  test('Test a peek follows the slider after it moves', () async {
    final (app, gate) = await build(retractSeconds: 8);
    await app.models!.hub.updateSettings(
      app.models!.hub.settings.copyWith(retractSeconds: 11),
    );
    await app.testPeek(WjType.water);
    expect(gate.shownRequests.single.retractSeconds, 11);
  });

  test('with no saved choice the peek carries the 10 s default', () async {
    final (app, gate) = await build();
    await app.testPeek(WjType.water);
    expect(gate.shownRequests.single.retractSeconds, 10);
  });
}
