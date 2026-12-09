import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/overlay_request.dart';
import 'package:wijit/ui/app/app_controller.dart';
import 'package:wijit/ui/app/ui_prefs.dart';

class _PrefsStore implements PrefsStore {
  @override
  Future<Map<String, Object?>> read() async => {};

  @override
  Future<void> write(Map<String, Object?> json) async {}
}

/// Its snapshot always fails; showing fails with [code] when [refuse] is set.
class _BrokenGate extends FakeContextGate {
  _BrokenGate({super.hasOverlay, this.refuse}) : super(const []);
  final String? refuse;

  _BrokenGate.refusing(String code) : this(hasOverlay: true, refuse: code);

  @override
  Future<ContextSnapshot> snapshot() async =>
      throw PlatformException(code: 'boom');

  @override
  Future<void> showOverlay(OverlayRequest request) async {
    final code = refuse;
    if (code != null) throw PlatformException(code: code);
    return super.showOverlay(request);
  }
}

void main() {
  Future<AppController> build(FakeContextGate gate, {int? retract}) async {
    final app = AppController(
      gate: gate,
      prefs: await UiPrefs.load(_PrefsStore()),
      alarmScheduler: FakeAlarmScheduler(const SystemClock()),
      installedApps: FakeInstalledApps(const []),
    );
    addTearDown(app.dispose);
    await app.permissions.refresh();
    final data = WijitData.inMemory();
    if (retract != null) {
      await data.settings.saveSettings(
        (await data.settings.getSettings()).copyWith(retractSeconds: retract),
      );
    }
    await app.attach(data);
    return app;
  }

  test(
    'Try a chat shows one chat bubble with the saved retract time',
    () async {
      final gate = FakeContextGate(const [], hasOverlay: true);
      final app = await build(gate, retract: 12);
      expect(await app.testChat(), isNull);
      final r = gate.shownRequests.single;
      expect(r.text, isNotEmpty);
      expect(r.actionLabel, isNotEmpty);
      expect(r.retractSeconds, 12);
      expect(r.corner, app.corner);
    },
  );

  test('Try a chat reads the phone screen facts once', () async {
    final gate = FakeContextGate(const [
      ContextSnapshot(
        foregroundPackage: null,
        isGameLikely: false,
        isFullscreenLandscapeVideo: false,
        isInCall: false,
        isDnd: false,
        screenOnToday: Duration(hours: 3),
      ),
    ], hasOverlay: true);
    final app = await build(gate);
    expect(await app.testChat(), isNull);
    expect(gate.snapshotCount, 1);
    expect(gate.shownRequests, hasLength(1));
  });

  test('without the permission it explains and shows nothing', () async {
    final gate = FakeContextGate(const []);
    final app = await build(gate);
    expect(await app.testChat(), contains('Display over other apps'));
    expect(gate.shownRequests, isEmpty);
  });

  test('a failing snapshot does not stop the chat', () async {
    final gate = _BrokenGate(hasOverlay: true);
    final app = await build(gate);
    expect(await app.testChat(), isNull);
    expect(gate.shownRequests, hasLength(1));
  });

  test(
    'a refused overlay says so; other failures say could not show',
    () async {
      final refused = _BrokenGate.refusing('no_overlay_permission');
      expect(
        await (await build(refused)).testChat(),
        contains('Display over other apps'),
      );
      final broken = _BrokenGate.refusing('boom');
      expect(await (await build(broken)).testChat(), 'Could not show OJO.');
    },
  );
  test('repeated tries vary: no repeats, at most one screen fact', () async {
    const busyDay = ContextSnapshot(
      foregroundPackage: null,
      isGameLikely: false,
      isFullscreenLandscapeVideo: false,
      isInCall: false,
      isDnd: false,
      screenOnToday: Duration(hours: 7),
    );
    final gate = FakeContextGate(List.filled(12, busyDay), hasOverlay: true);
    final app = await build(gate);
    for (var i = 0; i < 12; i++) {
      expect(await app.testChat(), isNull);
    }
    final texts = [for (final r in gate.shownRequests) r.text];
    expect(texts.toSet(), hasLength(12));
    expect(
      texts.where((t) => t.toLowerCase().contains('screen')),
      hasLength(lessThanOrEqualTo(1)),
    );
  });

  group('Try a move (spec 015)', () {
    test('shows one chat bubble in the chosen stage', () async {
      final gate = FakeContextGate(const [], hasOverlay: true);
      final app = await build(gate, retract: 10);
      expect(await app.testMove('trip'), isNull);
      final r = gate.shownRequests.single;
      expect(r.stage, 'trip');
      expect(r.text, isNotEmpty);
      expect(r.retractSeconds, 10);
      expect(r.corner, app.corner);
    });

    test('without the permission it explains and shows nothing', () async {
      final gate = FakeContextGate(const []);
      final app = await build(gate);
      expect(await app.testMove('walk'), contains('Display over other apps'));
      expect(gate.shownRequests, isEmpty);
    });

    test(
      'a refused overlay says so; other failures say could not show',
      () async {
        final refused = _BrokenGate.refusing('no_overlay_permission');
        expect(
          await (await build(refused)).testMove('edge'),
          contains('Display over other apps'),
        );
        final broken = _BrokenGate.refusing('boom');
        expect(
          await (await build(broken)).testMove('edge'),
          'Could not show OJO.',
        );
      },
    );

    test('repeated tries vary the line', () async {
      final gate = FakeContextGate(const [], hasOverlay: true);
      final app = await build(gate);
      for (var i = 0; i < 8; i++) {
        expect(await app.testMove('run'), isNull);
      }
      expect({for (final r in gate.shownRequests) r.text}, hasLength(8));
    });
  });
}
