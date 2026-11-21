import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';

void main() {
  late FakeContextGate gate;

  setUp(() => gate = FakeContextGate(const []));

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(MyApp(gate: gate));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the graded hierarchy MyApp -> MaterialApp -> MyHomePage -> Scaffold',
      (tester) async {
    await pump(tester);
    final app = find.byType(MyApp);
    final material = find.descendant(of: app, matching: find.byType(MaterialApp));
    final home = find.descendant(of: material, matching: find.byType(MyHomePage));
    final scaffold = find.descendant(of: home, matching: find.byType(Scaffold));
    expect(material, findsOneWidget);
    expect(home, findsOneWidget);
    expect(scaffold, findsOneWidget);
  });

  testWidgets('opening the app requests no permission', (tester) async {
    await pump(tester);
    expect(find.text('Display over other apps'), findsOneWidget);
    expect(find.text('Usage access'), findsOneWidget);
    expect(gate.overlayPermissionRequests, 0);
    expect(gate.usageAccessRequests, 0);
  });

  testWidgets('Show OJO with the overlay permission shows one bubble request',
      (tester) async {
    gate.hasOverlay = true;
    await pump(tester);
    await tester.tap(find.text('Show OJO'));
    await tester.pump();
    expect(gate.shownRequests, hasLength(1));
    expect(gate.shownRequests.single.text, isNotEmpty);
  });

  testWidgets('Show OJO without the permission explains instead of failing',
      (tester) async {
    await pump(tester);
    await tester.tap(find.text('Show OJO'));
    await tester.pump();
    expect(gate.shownRequests, isEmpty);
    expect(find.textContaining('Display over other apps'), findsWidgets);
    expect(find.textContaining('needs'), findsOneWidget);
    expect(gate.overlayPermissionRequests, 0, reason: 'never asks by itself');
  });

  testWidgets('returning to the app re-checks the permissions', (tester) async {
    await pump(tester);
    expect(find.text('Granted'), findsNothing);
    gate.hasOverlay = true; // granted in system settings
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Granted'), findsOneWidget);
  });

  testWidgets('shows what happened to the last bubble', (tester) async {
    gate.hasOverlay = true;
    await pump(tester);
    gate.emitOverlayEvent(OverlayEvent.actionTapped);
    await tester.pumpAndSettle();
    expect(find.textContaining('tapped'), findsOneWidget);
  });
}
