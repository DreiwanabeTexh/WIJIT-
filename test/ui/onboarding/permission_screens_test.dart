import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/ui/onboarding/permission_screens.dart';
import 'package:wijit/ui/onboarding/permission_view_model.dart';

void main() {
  late FakeContextGate gate;
  late PermissionViewModel vm;

  setUp(() {
    gate = FakeContextGate(const []);
    vm = PermissionViewModel(gate);
  });

  Future<void> pump(WidgetTester tester) async {
    await vm.refresh();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(
        child: PermissionsSection(viewModel: vm),
      )),
    ));
  }

  testWidgets('lists both permissions with their state, requesting nothing',
      (tester) async {
    gate.hasOverlay = true;
    await pump(tester);
    expect(find.text('Display over other apps'), findsOneWidget);
    expect(find.text('Usage access'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Granted'), findsOneWidget);
    expect(find.text('Not granted'), findsNWidgets(2));
    expect(gate.overlayPermissionRequests, 0);
    expect(gate.usageAccessRequests, 0);
  });

  testWidgets('tapping a permission shows its explanation, still no request',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('Display over other apps'));
    await tester.pump();
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(find.textContaining('peeks in'), findsOneWidget);
    expect(gate.overlayPermissionRequests, 0);
  });

  testWidgets('Continue opens settings for that permission only',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('Usage access'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(gate.usageAccessRequests, 1);
    expect(gate.overlayPermissionRequests, 0);
    expect(find.text('Continue'), findsNothing);
  });

  testWidgets('Notifications explains the keep-watch notice, then Continue asks',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('Notifications'));
    await tester.pump();
    expect(find.textContaining('notification'), findsWidgets);
    expect(gate.notificationPermissionRequests, 0);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(gate.notificationPermissionRequests, 1);
  });

  testWidgets('Not now closes the explanation and requests nothing',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('Display over other apps'));
    await tester.pump();
    await tester.tap(find.text('Not now'));
    await tester.pump();
    expect(find.text('Continue'), findsNothing);
    expect(gate.overlayPermissionRequests, 0);
  });

  testWidgets('the explanation says what happens if the user refuses',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('Usage access'));
    await tester.pump();
    expect(find.textContaining('Without it'), findsOneWidget);
  });
}
