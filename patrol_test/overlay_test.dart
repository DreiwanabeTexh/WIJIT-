// Patrol deprecated `$.native` in favour of `platformAutomator`; this test was
// verified with `$.native` (2026-11-21). Migrate when upgrading Patrol.
// ignore_for_file: deprecated_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';
import 'package:wijit/ui/app/ui_prefs.dart';

/// End-to-end check on a real device or emulator (specs 005 and 009):
/// the user grants "Display over other apps" through the app's own onboarding
/// explainer, then a test peek shows and retracts by itself after 8 to 12 s.
///
/// Run on a fresh install (so onboarding shows):
/// `patrol test --target patrol_test/overlay_test.dart --device <id>`.
///
/// The system settings screen is driven with native automation, so the text of
/// the settings toggle can differ between Android versions and manufacturers;
/// adjust [_overlayToggleText] if a device words it differently.
const _overlayToggleText = 'Allow display over other apps';

/// The app's name in Android's lists (android:label).
const _appLabel = 'wijit';

/// Fresh preferences every run, so the onboarding flow always shows.
class _MemStore implements PrefsStore {
  Map<String, Object?> data = {};
  @override
  Future<Map<String, Object?>> read() async => data;
  @override
  Future<void> write(Map<String, Object?> json) async => data = Map.of(json);
}

Future<void> _tap(PatrolIntegrationTester $, String text) async {
  await $(text).scrollTo();
  await $(text).tap(settlePolicy: SettlePolicy.noSettle);
  await $.pump(const Duration(milliseconds: 900));
}

void main() {
  patrolTest(
    'grant the overlay permission through onboarding, then a test peek '
    'retracts on its own after 8 to 12 seconds and the app is told',
    ($) async {
      final gate = MethodChannelContextGate();
      await $.pumpWidget(MyApp(gate: gate, prefsStore: _MemStore()));
      await $.pump(const Duration(seconds: 3));

      // 1. Onboarding up to the overlay explainer. Nothing was requested yet.
      await _tap($, 'Get started');
      await _tap($, 'Continue as guest');
      await _tap($, 'Nice to meet you, OJO');
      await _tap($, 'Continue with 4');

      // 2. Explanation first, then the system settings screen.
      await _tap($, 'Allow peeking');
      // Some Android versions list all apps first; others open the app's page.
      try {
        await $.native.tap(
          Selector(text: _appLabel),
          timeout: const Duration(seconds: 3),
        );
      } catch (_) {
        // Already on the app's own page.
      }
      await $.native.tap(Selector(textContains: _overlayToggleText));
      await $.native.openApp();
      await $.pump(const Duration(seconds: 1));

      // 3. The app re-checked on return.
      await $('Granted').waitUntilVisible(timeout: const Duration(seconds: 10));

      // 4. Finish onboarding, then Settings > OJO & peek > Test a peek.
      await _tap($, 'Next');
      await _tap($, 'Not now'); // usage access is optional
      await _tap($, 'Sounds good');
      await _tap($, "Let's go");
      await $.tester.tap(find.bySemanticsLabel('Settings').last);
      await $.pump(const Duration(seconds: 1));
      await _tap($, 'OJO & peek');

      final retracted = gate.overlayEvents.firstWhere(
        (e) => e == OverlayEvent.retracted,
      );
      await _tap($, 'Test a peek');
      final shownAt = DateTime.now();
      await retracted.timeout(const Duration(seconds: 15));
      final seconds =
          DateTime.now().difference(shownAt).inMilliseconds / 1000.0;

      expect(
        seconds,
        inInclusiveRange(7.0, 12.0),
        reason:
            'constitution V: retract after 8-12 s, never longer than 12 s '
            '(lower bound allows for the 900 ms test pump after the tap)',
      );
    },
  );
}
