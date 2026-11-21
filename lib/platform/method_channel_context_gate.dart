import 'dart:async';

import 'package:flutter/services.dart';

import 'context_gate.dart';
import 'context_snapshot.dart';
import 'overlay_event.dart';
import 'overlay_request.dart';

/// Talks to the Kotlin side over `com.wijit/context_gate`. The only file in
/// `lib/platform/` that imports Flutter (constitution II).
///
/// The app must never crash because of the gate: if the native side fails or is
/// missing, facts are reported as unavailable and permissions as not granted.
class MethodChannelContextGate implements ContextGate {
  MethodChannelContextGate([MethodChannel? channel])
      : _channel = channel ?? const MethodChannel(channelName) {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  static const channelName = 'com.wijit/context_gate';

  final MethodChannel _channel;
  final _events = StreamController<OverlayEvent>.broadcast();

  @override
  Stream<OverlayEvent> get overlayEvents => _events.stream;

  /// Native to Dart: `overlayEvent` with the event name. Unknown names and
  /// methods are ignored so a newer native side cannot crash an older app.
  Future<Object?> _onNativeCall(MethodCall call) async {
    if (call.method != 'overlayEvent') return null;
    for (final e in OverlayEvent.values) {
      if (e.name == call.arguments) _events.add(e);
    }
    return null;
  }

  @override
  Future<ContextSnapshot> snapshot() async {
    try {
      final reply = await _channel.invokeMapMethod<Object?, Object?>('snapshot');
      if (reply == null) return const ContextSnapshot.unavailable();
      return ContextSnapshot.fromMap(reply);
    } on PlatformException {
      return const ContextSnapshot.unavailable();
    } on MissingPluginException {
      return const ContextSnapshot.unavailable();
    }
  }

  @override
  Future<bool> hasOverlayPermission() => _bool('hasOverlayPermission');

  @override
  Future<bool> hasUsageAccess() => _bool('hasUsageAccess');

  @override
  Future<bool> hasNotificationPermission() => _bool('hasNotificationPermission');

  @override
  Future<void> requestNotificationPermission() =>
      _channel.invokeMethod<void>('requestNotificationPermission');

  @override
  Future<void> requestOverlayPermission() =>
      _channel.invokeMethod<void>('requestOverlayPermission');

  @override
  Future<void> requestUsageAccess() =>
      _channel.invokeMethod<void>('requestUsageAccess');

  @override
  Future<void> showOverlay(OverlayRequest request) =>
      _channel.invokeMethod<void>('showOverlay', request.toMap());

  @override
  Future<void> hideOverlay() => _channel.invokeMethod<void>('hideOverlay');

  @override
  Future<void> startBackground() =>
      _channel.invokeMethod<void>('startBackground');

  @override
  Future<void> stopBackground() => _channel.invokeMethod<void>('stopBackground');

  @override
  Future<bool> isBackgroundRunning() => _bool('isBackgroundRunning');

  Future<bool> _bool(String method) async {
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
