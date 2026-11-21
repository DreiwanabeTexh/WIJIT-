import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/background/background_entrypoint.dart';
import 'package:wijit/platform/fake_context_gate.dart';

class _RefusingGate extends FakeContextGate {
  _RefusingGate() : super(const []);

  @override
  Future<void> showOverlay(request) async =>
      throw PlatformException(code: 'no_overlay_permission');
}

void main() {
  testWidgets('requests exactly one bubble after the delay, none before',
      (tester) async {
    final gate = FakeContextGate(const []);
    DemoNudger(gate).nudgeIn(const Duration(seconds: 5));

    await tester.pump(const Duration(seconds: 4));
    expect(gate.shownRequests, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    expect(gate.shownRequests, hasLength(1));

    await tester.pump(const Duration(seconds: 30));
    expect(gate.shownRequests, hasLength(1), reason: 'one-shot, not repeating');
  });

  testWidgets('without a nudge request nothing is shown', (tester) async {
    final gate = FakeContextGate(const []);
    DemoNudger(gate);
    await tester.pump(const Duration(minutes: 1));
    expect(gate.shownRequests, isEmpty);
  });

  testWidgets('a refused request (no overlay permission) does not crash',
      (tester) async {
    final gate = _RefusingGate();
    DemoNudger(gate).nudgeIn(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel stops a pending nudge', (tester) async {
    final gate = FakeContextGate(const []);
    final nudger = DemoNudger(gate)..nudgeIn(const Duration(seconds: 5));
    nudger.cancel();
    await tester.pump(const Duration(seconds: 10));
    expect(gate.shownRequests, isEmpty);
  });

  testWidgets('a new nudge request replaces the pending one', (tester) async {
    final gate = FakeContextGate(const []);
    final nudger = DemoNudger(gate)
      ..nudgeIn(const Duration(seconds: 5))
      ..nudgeIn(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 6));
    expect(gate.shownRequests, isEmpty);
    await tester.pump(const Duration(seconds: 2));
    expect(gate.shownRequests, hasLength(1));
    nudger.cancel();
  });
}
