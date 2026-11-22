import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Constitution II: the contract types must stay pure Dart so `lib/domain/`
/// can import them. Only the MethodChannel client may import Flutter.
void main() {
  const pureFiles = [
    'lib/platform/context_snapshot.dart',
    'lib/platform/overlay_request.dart',
    'lib/platform/overlay_event.dart',
    'lib/platform/alarm_request.dart',
    'lib/platform/alarm_event.dart',
    'lib/platform/alarm_scheduler.dart',
    'lib/platform/fake_alarm_scheduler.dart',
    'lib/platform/installed_app.dart',
    'lib/platform/installed_apps.dart',
    'lib/platform/fake_installed_apps.dart',
    'lib/platform/context_gate.dart',
    'lib/platform/fake_context_gate.dart',
  ];

  for (final path in pureFiles) {
    test('$path has no Flutter import', () {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('package:flutter')));
      expect(source, isNot(contains('dart:ui')));
    });
  }
}
