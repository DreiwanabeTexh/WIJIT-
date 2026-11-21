// Patrol deprecated `$.native` in favour of `platformAutomator`; this test was
// verified with `$.native` (2026-11-21). Migrate when upgrading Patrol.
// ignore_for_file: deprecated_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:wijit/main.dart';

/// End-to-end check on a real device or emulator (specs 005 and 009):
/// the user grants "Display over other apps" through the app's own flow, then
/// the bubble shows and retracts by itself after 8 to 12 seconds.
///
/// Run: `patrol test --target patrol_test/overlay_test.dart --device <id>`.
///
/// The system settings screen is driven with native automation, so the text of
/// the settings toggle can differ between Android versions and manufacturers;
/// adjust [_overlayToggleText] if a device words it differently.
const _overlayToggleText = 'Allow display over other apps';

/// The app's name in Android's lists (android:label).
const _appLabel = 'wijit';

void main() {
  patrolTest(
    'grant the overlay permission through the app, then Show OJO retracts on '
    'its own after 8 to 12 seconds and the app is told',
    ($) async {
      await $.pumpWidgetAndSettle(const MyApp());

      // 1. Nothing is granted on a fresh install, and nothing was requested.
      expect($('Not granted'), findsWidgets);

      // 2. Explanation first, then the system settings screen.
      await $('Display over other apps').tap();
      await $('Continue').tap();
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

      // Return to WIJIT (the app's widgets still exist while Settings is in
      // front, so bring the app itself back to the foreground).
      await $.native.openApp();
      await $.pump(const Duration(seconds: 1));

      // 3. The app re-checked on return.
      await $('Granted').waitUntilVisible(timeout: const Duration(seconds: 10));

      // 4. Show the bubble and time how long it stays.
      await $('Show OJO').tap();
      final shownAt = DateTime.now();
      await $('Last bubble: it left on its own')
          .waitUntilVisible(timeout: const Duration(seconds: 15));
      final seconds =
          DateTime.now().difference(shownAt).inMilliseconds / 1000.0;

      expect(
        seconds,
        inInclusiveRange(8.0, 12.0),
        reason: 'constitution V: retract after 8-12 s, never longer than 12 s',
      );
    },
  );
}
