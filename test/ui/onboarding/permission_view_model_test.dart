import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/ui/onboarding/permission_view_model.dart';

class _FailingGate extends FakeContextGate {
  _FailingGate() : super(const []);

  @override
  Future<void> requestOverlayPermission() async =>
      throw PlatformException(code: 'no_settings');
}

void main() {
  late FakeContextGate gate;
  late PermissionViewModel vm;

  setUp(() {
    gate = FakeContextGate(const []);
    vm = PermissionViewModel(gate);
  });

  test('refresh reflects the gate and requests nothing', () async {
    gate.hasOverlay = true;
    await vm.refresh();
    expect(vm.overlayGranted, isTrue);
    expect(vm.usageGranted, isFalse);
    expect(vm.canShowOverlay, isTrue);
    expect(vm.canDetectGames, isFalse);
    expect(gate.overlayPermissionRequests, 0);
    expect(gate.usageAccessRequests, 0);
  });

  test('notifications: refresh reflects the gate; confirm requests only that',
      () async {
    gate.hasNotifications = true;
    await vm.refresh();
    expect(vm.notificationsGranted, isTrue);
    expect(gate.notificationPermissionRequests, 0);

    gate.hasNotifications = false;
    vm.explain(AppPermission.notifications);
    await vm.confirm();
    expect(gate.notificationPermissionRequests, 1);
    expect(gate.overlayPermissionRequests, 0);
    expect(gate.usageAccessRequests, 0);
    gate.hasNotifications = true;
    await vm.onResumed();
    expect(vm.notificationsGranted, isTrue);
  });

  test('explain alone requests nothing (progressive permissions)', () async {
    vm.explain(AppPermission.overlay);
    expect(vm.explaining, AppPermission.overlay);
    expect(gate.overlayPermissionRequests, 0);
  });

  test('confirm after explaining requests exactly that permission once',
      () async {
    vm.explain(AppPermission.usageAccess);
    await vm.confirm();
    expect(gate.usageAccessRequests, 1);
    expect(gate.overlayPermissionRequests, 0);
    expect(vm.explaining, isNull);
    expect(vm.waitingForSettings, isTrue);
  });

  test('decline requests nothing and the app keeps working', () async {
    vm.explain(AppPermission.overlay);
    vm.decline();
    expect(vm.explaining, isNull);
    expect(vm.waitingForSettings, isFalse);
    expect(gate.overlayPermissionRequests, 0);
  });

  test('confirm without an explanation does nothing', () async {
    await vm.confirm();
    expect(gate.overlayPermissionRequests, 0);
    expect(gate.usageAccessRequests, 0);
  });

  test('pressing Continue twice opens settings once until the user returns',
      () async {
    vm.explain(AppPermission.overlay);
    await vm.confirm();
    vm.explain(AppPermission.overlay);
    await vm.confirm();
    expect(gate.overlayPermissionRequests, 1);
  });

  test('resume after granting shows granted', () async {
    vm.explain(AppPermission.overlay);
    await vm.confirm();
    gate.hasOverlay = true; // user granted it in settings
    await vm.onResumed();
    expect(vm.overlayGranted, isTrue);
    expect(vm.waitingForSettings, isFalse);
  });

  test('resume without granting shows not granted, no crash', () async {
    vm.explain(AppPermission.overlay);
    await vm.confirm();
    await vm.onResumed();
    expect(vm.overlayGranted, isFalse);
    expect(vm.waitingForSettings, isFalse);
    // The user can try again afterwards.
    vm.explain(AppPermission.overlay);
    await vm.confirm();
    expect(gate.overlayPermissionRequests, 2);
  });

  test('resume without a settings visit still re-checks (revoked meanwhile)',
      () async {
    gate.hasOverlay = true;
    await vm.refresh();
    gate.hasOverlay = false; // revoked in system settings
    await vm.onResumed();
    expect(vm.overlayGranted, isFalse);
  });

  test('a failing request does not crash and lets the user retry', () async {
    final failing = _FailingGate();
    final vm2 = PermissionViewModel(failing);
    vm2.explain(AppPermission.overlay);
    await vm2.confirm();
    expect(vm2.waitingForSettings, isFalse);
    expect(vm2.requestFailed, isTrue);
  });

  test('notifies listeners when state changes', () async {
    var notified = 0;
    vm.addListener(() => notified++);
    vm.explain(AppPermission.overlay);
    vm.decline();
    await vm.refresh();
    expect(notified, greaterThanOrEqualTo(3));
  });
}
