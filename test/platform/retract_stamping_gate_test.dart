import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';
import 'package:wijit/platform/overlay_request.dart';
import 'package:wijit/platform/retract_stamping_gate.dart';

void main() {
  const req = OverlayRequest(
    pose: 'peek',
    text: 'Water time.',
    actionLabel: 'On it!',
    corner: OverlayCorner.bottomRight,
  );

  test("stamps the user's retract time on every bubble it shows", () async {
    final inner = FakeContextGate(const [], hasOverlay: true);
    var seconds = 9;
    final gate = RetractStampingGate(inner, () async => seconds);

    await gate.showOverlay(req);
    seconds = 12; // the slider moved: the next bubble follows it
    await gate.showOverlay(req);

    expect(inner.shownRequests.map((r) => r.retractSeconds), [9, 12]);
    expect(inner.shownRequests.first.text, 'Water time.');
  });

  test('keeps a retract time the request already has', () async {
    final inner = FakeContextGate(const [], hasOverlay: true);
    final gate = RetractStampingGate(inner, () async => 9);
    await gate.showOverlay(req.copyWith(retractSeconds: 11));
    expect(inner.shownRequests.single.retractSeconds, 11);
  });

  test('still shows the bubble when the setting cannot be read', () async {
    final inner = FakeContextGate(const [], hasOverlay: true);
    final gate = RetractStampingGate(inner, () async => throw StateError('x'));
    await gate.showOverlay(req);
    expect(inner.shownRequests.single.retractSeconds, isNull);
  });

  test('everything else goes straight to the real gate', () async {
    final inner = FakeContextGate(const [], hasOverlay: true);
    final gate = RetractStampingGate(inner, () async => 10);
    expect(await gate.hasOverlayPermission(), isTrue);
    await gate.hideOverlay();
    expect(inner.hideCount, 1);
    await gate.startBackground();
    expect(inner.backgroundRunning, isTrue);
    final events = gate.overlayEvents.first;
    inner.emitOverlayEvent(OverlayEvent.actionTapped);
    expect(await events, OverlayEvent.actionTapped);
  });
}
