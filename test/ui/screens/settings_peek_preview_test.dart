import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/overlay_request.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/app/app_controller.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/screens/settings_screen.dart';
import 'package:wijit/ui/theme/wj_theme.dart';
import 'package:wijit/ui/widgets/peek_composition.dart';

class _PrefsStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};

  @override
  Future<void> write(Map<String, Object?> json) async {}
}

void main() {
  testWidgets('the OJO & peek preview draws the real peek composition', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppController(
      gate: FakeContextGate(const []),
      prefs: await UiPrefs.load(_PrefsStore()),
      alarmScheduler: FakeAlarmScheduler(const SystemClock()),
      installedApps: FakeInstalledApps(const []),
    );
    addTearDown(app.dispose);
    await app.attach(WijitData.inMemory());
    await tester.pumpWidget(
      AppScope(
        controller: app,
        child: MaterialApp(
          theme: buildWjTheme(WjColors.light),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    final preview = tester.widget<PeekComposition>(
      find.byType(PeekComposition),
    );
    expect(preview.left, app.corner == OverlayCorner.bottomLeft);
    expect(preview.ojoIn, closeTo(1, 1e-6), reason: 'it has played its enter');
    // Scaled down to fit the mini phone, in its corner.
    final size = tester.getSize(find.byType(PeekComposition));
    expect(size.width, PeekComposition.width, reason: 'drawn at full size...');
    final shown = tester.getSize(find.byType(FittedBox).last);
    expect(shown.width, closeTo(PeekComposition.width * .42, .01));
  });
}
