import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/main.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';

class _FailingBackgroundGate extends FakeContextGate {
  _FailingBackgroundGate() : super(const []);

  @override
  Future<void> startBackground() async =>
      throw PlatformException(code: 'service_failed');
}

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
    // The mascot and the debug chips made the list taller, so scroll down to the status line.
    await tester.scrollUntilVisible(find.textContaining('tapped'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('tapped'), findsOneWidget);
  });

  group('background mode switch', () {
    const label = 'Keep OJO running in the background';

    testWidgets('is off by default and starting is opt-in', (tester) async {
      await pump(tester);
      expect(find.text(label), findsOneWidget);
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isFalse);
      expect(gate.backgroundStarts, 0, reason: 'nothing starts by itself');
    });

    testWidgets('reflects a service that is already running', (tester) async {
      gate.backgroundRunning = true;
      await pump(tester);
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isTrue);
    });

    testWidgets('turning it on starts, turning it off stops', (tester) async {
      await pump(tester);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(gate.backgroundStarts, 1);
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isTrue);

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(gate.backgroundStops, 1);
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isFalse);
    });

    testWidgets('a failure to start leaves it off and says so',
        (tester) async {
      final failing = _FailingBackgroundGate();
      await tester.pumpWidget(MyApp(gate: failing));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isFalse);
      expect(find.textContaining('Could not start'), findsOneWidget);
    });
  });

  group('mascot', () {
    Finder ojo(String pose) => find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == 'assets/ojo/ojo_$pose.png');

    testWidgets('OJO rests at the top of the home screen', (tester) async {
      await pump(tester);
      expect(ojo('idle'), findsOneWidget);
    });

    testWidgets('Show OJO uses the peek pose by default', (tester) async {
      gate.hasOverlay = true;
      await pump(tester);
      await tester.tap(find.text('Show OJO'));
      await tester.pump();
      expect(gate.shownRequests.single.pose, 'peek');
    });

    testWidgets('in debug builds you can pick a pose: the header and the bubble use it',
        (tester) async {
      gate.hasOverlay = true;
      await pump(tester);
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'talk'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'talk'));
      await tester.pumpAndSettle();
      expect(ojo('talk'), findsOneWidget);

      await tester.tap(find.text('Show OJO'));
      await tester.pump();
      expect(gate.shownRequests.single.pose, 'talk');
    });

    testWidgets('picking the same pose again goes back to the default', (tester) async {
      await pump(tester);
      final chip = find.widgetWithText(ChoiceChip, 'happy');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(ojo('happy'), findsOneWidget);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(ojo('idle'), findsOneWidget);
    });
  });
}
