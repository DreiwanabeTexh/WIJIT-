import 'dart:async';

import 'package:flutter/services.dart';

import 'alarm_event.dart';
import 'alarm_request.dart';
import 'alarm_scheduler.dart';

/// Talks to the Kotlin alarm code over `com.wijit/alarms`. The only alarm file that imports
/// Flutter (constitution II). Failures never crash the app: scheduling reports
/// [AlarmRefused], listing returns an empty list.
class MethodChannelAlarmScheduler implements AlarmScheduler {
  MethodChannelAlarmScheduler([MethodChannel? channel])
      : _channel = channel ?? const MethodChannel(channelName) {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  static const channelName = 'com.wijit/alarms';

  final MethodChannel _channel;
  final _events = StreamController<AlarmEvent>.broadcast();

  @override
  Stream<AlarmEvent> get events => _events.stream;

  /// Native to Dart: `alarmEvent` with {id, type}. Unknown events and methods are ignored.
  Future<Object?> _onNativeCall(MethodCall call) async {
    if (call.method != 'alarmEvent') return null;
    final args = call.arguments;
    if (args is Map) {
      final event = AlarmEvent.tryParse(args);
      if (event != null) _events.add(event);
    }
    return null;
  }

  @override
  Future<void> schedule(AlarmRequest request) async {
    try {
      await _channel.invokeMethod<void>('schedule', request.toMap());
    } on PlatformException catch (e) {
      throw AlarmRefused(e.code);
    } on MissingPluginException {
      throw const AlarmRefused('not_available');
    }
  }

  @override
  Future<void> cancel(int id) =>
      _channel.invokeMethod<void>('cancel', {'id': id});

  @override
  Future<List<AlarmRequest>> pending() async {
    try {
      final reply = await _channel.invokeListMethod<Object?>('pending');
      return [
        for (final item in reply ?? const <Object?>[])
          if (item is Map) AlarmRequest.fromMap(item),
      ];
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }
}
