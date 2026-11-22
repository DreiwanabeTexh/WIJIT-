import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/fake_installed_apps.dart';
import 'package:wijit/platform/installed_app.dart';
import 'package:wijit/platform/installed_apps.dart';
import 'package:wijit/platform/method_channel_installed_apps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InstalledApp', () {
    test('parses a map with every field', () {
      final app = InstalledApp.fromMap({
        'packageName': 'com.example.game',
        'label': 'Example Game',
        'isGameLikely': true,
      });
      expect(app.packageName, 'com.example.game');
      expect(app.label, 'Example Game');
      expect(app.isGameLikely, isTrue);
    });

    test('a missing or empty name falls back to the package', () {
      expect(InstalledApp.fromMap({'packageName': 'com.a.b'}).label, 'com.a.b');
      expect(InstalledApp.fromMap({'packageName': 'com.a.b', 'label': ''}).label, 'com.a.b');
    });

    test('the game mark keeps true, false and unknown (null) apart', () {
      expect(InstalledApp.fromMap({'packageName': 'p', 'isGameLikely': true}).isGameLikely, isTrue);
      expect(InstalledApp.fromMap({'packageName': 'p', 'isGameLikely': false}).isGameLikely, isFalse);
      expect(InstalledApp.fromMap({'packageName': 'p'}).isGameLikely, isNull);
    });

    test('has value equality', () {
      const a = InstalledApp(packageName: 'p', label: 'P', isGameLikely: false);
      const b = InstalledApp(packageName: 'p', label: 'P', isGameLikely: false);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const InstalledApp(packageName: 'p', label: 'P', isGameLikely: true)));
    });
  });

  group('FakeInstalledApps', () {
    test('is an InstalledApps and returns its list', () async {
      const apps = [
        InstalledApp(packageName: 'a', label: 'A', isGameLikely: false),
        InstalledApp(packageName: 'g', label: 'G', isGameLikely: true),
      ];
      final fake = FakeInstalledApps(apps);
      expect(fake, isA<InstalledApps>());
      expect(await fake.launchableApps(), apps);
    });
  });

  group('MethodChannelInstalledApps', () {
    const channel = MethodChannel('com.wijit/apps');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final client = MethodChannelInstalledApps();

    void stub(Future<Object?> Function(MethodCall call)? handler) {
      messenger.setMockMethodCallHandler(channel, handler);
    }

    tearDown(() => stub(null));

    test('uses the agreed channel name', () {
      expect(MethodChannelInstalledApps.channelName, 'com.wijit/apps');
      expect(client, isA<InstalledApps>());
    });

    test('parses the native list and skips malformed items', () async {
      stub((call) async {
        expect(call.method, 'launchableApps');
        return [
          {'packageName': 'com.android.settings', 'label': 'Settings', 'isGameLikely': false},
          'garbage',
          {'label': 'no package'},
          {'packageName': 'com.game', 'label': 'A Game', 'isGameLikely': true},
        ];
      });
      final apps = await client.launchableApps();
      expect(apps.map((a) => a.packageName), ['com.android.settings', 'com.game']);
      expect(apps.last.isGameLikely, isTrue);
    });

    test('a native failure or a missing native side gives an empty list', () async {
      stub((call) async => throw PlatformException(code: 'boom'));
      expect(await client.launchableApps(), isEmpty);
      stub(null);
      expect(await client.launchableApps(), isEmpty);
    });

    test('a null reply gives an empty list', () async {
      stub((call) async => null);
      expect(await client.launchableApps(), isEmpty);
    });
  });
}
