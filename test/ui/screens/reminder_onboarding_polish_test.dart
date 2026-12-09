import 'package:flutter/material.dart';
import 'package:wijit/ui/screens/onboarding/profile_screen.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/ui/app/app_controller.dart';
import 'package:wijit/ui/app/reminder_drafts.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/app/ui_prefs.dart';
import 'package:wijit/ui/screens/add_reminder_screen.dart';
import 'package:wijit/ui/screens/reminder_editor.dart';
import 'package:wijit/ui/theme/wj_theme.dart';

import 'beta_audit_polish_test.dart' show loadAppFonts, settle;

class _PrefsStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};

  @override
  Future<void> write(Map<String, Object?> json) async {}
}

void main() {
  setUpAll(loadAppFonts);

  void useNarrowPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpScreen(WidgetTester tester, Widget home) async {
    useNarrowPhone(tester);
    final app = AppController(
      gate: FakeContextGate(const []),
      prefs: await UiPrefs.load(_PrefsStore()),
      alarmScheduler: FakeAlarmScheduler(const SystemClock()),
      installedApps: FakeInstalledApps(const []),
      clock: const SystemClock(),
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      AppScope(
        controller: app,
        child: MaterialApp(theme: buildWjTheme(WjColors.light), home: home),
      ),
    );
    await settle(tester);
  }

  test('body text uses Barlow Semi Condensed', () {
    expect(WjText.body.fontFamily, 'Barlow Semi Condensed');
  });

  testWidgets('all eight reminder descriptions fit at 360 dp', (tester) async {
    await pumpScreen(tester, const AddReminderScreen());

    for (final type in [...softTypes, ...hardTypes]) {
      final description = find.text(switch (type) {
        WjType.meds => 'A reminder for your dose',
        WjType.birthday => 'A yearly birthday reminder',
        _ => type.info.blurb,
      });
      await tester.ensureVisible(description);
      expect(
        tester.renderObject<RenderParagraph>(description).didExceedMaxLines,
        isFalse,
        reason: type.name,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit sheets fit at 360 dp for all reminder types', (
    tester,
  ) async {
    final types = [...softTypes, ...hardTypes];
    await pumpScreen(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              for (final type in types)
                TextButton(
                  onPressed: () => showEditSheet(
                    context,
                    EditDraft(type: type, title: type.info.long),
                  ),
                  child: Text(type.info.long),
                ),
            ],
          ),
        ),
      ),
    );
    for (final type in types) {
      await tester.tap(find.widgetWithText(TextButton, type.info.long));
      await settle(tester);
      expect(find.text('Edit reminder'), findsOneWidget);
      if (type == WjType.alarm) {
        expect(
          find.text('No days picked. This alarm rings once.'),
          findsOneWidget,
        );
      }
      if (type == WjType.meds) {
        expect(
          find.text('No days picked. This reminder repeats daily.'),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull, reason: type.name);
      Navigator.of(tester.element(find.text('Edit reminder'))).pop();
      await settle(tester);
    }
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('the name screen subtitle stays above the white sheet at '
        '360 dp, text x$scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(tester, ProfileScreen(onDone: (_) {}));
      final subtitle = tester.getRect(
        find.text('Tell me what to call you, or continue as a guest.'),
      );
      final sheet = tester.getRect(find.byType(ListView).first);
      expect(subtitle.bottom, lessThanOrEqualTo(sheet.top));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('onboarding explains skipping permissions and data removal', (
    tester,
  ) async {
    useNarrowPhone(tester);
    final gate = FakeContextGate(const []);
    await tester.pumpWidget(
      MyApp(
        gate: gate,
        prefsStore: _PrefsStore(),
        openData: () async => null,
        alarmScheduler: FakeAlarmScheduler(const SystemClock()),
        installedApps: FakeInstalledApps(const []),
      ),
    );
    await settle(tester);

    Future<void> tap(String label) async {
      final button = find.text(label).first;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle(tester);
    }

    await tap('Get started');
    await tap('Continue as guest');
    await tap('Nice to meet you, OJO');
    await tap('Continue with 4');
    expect(
      find.textContaining("Without it, I can't peek over other apps."),
      findsOneWidget,
    );
    await tap('Not now');
    expect(
      find.textContaining('Without it, I might peek during a game.'),
      findsOneWidget,
    );
    await tap('Not now');
    expect(
      find.textContaining('Uninstalling WIJIT removes its local data.'),
      findsOneWidget,
    );
    expect(find.text('Delete anytime'), findsNothing);
    expect(gate.overlayPermissionRequests, 0);
    expect(gate.usageAccessRequests, 0);
    expect(tester.takeException(), isNull);
  });
}
