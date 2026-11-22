import 'package:flutter/services.dart';

import 'installed_app.dart';
import 'installed_apps.dart';

/// Talks to the Kotlin side over `com.wijit/apps`. The only file of this feature that imports
/// Flutter (constitution II). Never crashes: a native failure or a missing native side gives an
/// empty list, and malformed items are skipped.
class MethodChannelInstalledApps implements InstalledApps {
  MethodChannelInstalledApps([MethodChannel? channel])
      : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'com.wijit/apps';

  final MethodChannel _channel;

  @override
  Future<List<InstalledApp>> launchableApps() async {
    try {
      final reply = await _channel.invokeListMethod<Object?>('launchableApps');
      final apps = <InstalledApp>[];
      for (final item in reply ?? const <Object?>[]) {
        if (item is Map && item['packageName'] is String) {
          apps.add(InstalledApp.fromMap(item));
        }
      }
      return apps;
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }
}
