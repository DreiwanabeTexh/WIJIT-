import '../../platform/overlay_request.dart';

/// Typed local app preferences (maps to the key-value `settings` table).
/// Pure Dart (constitution II).
///
/// Every field has a known consumer (Dev 2's brain): [overlayCorner] and
/// [retractSeconds] feed the `OverlayRequest`; [defaultSnoozeMinutes] feeds the
/// soft-nudge "In a bit" action. Background mode lives natively
/// (`ContextGate.startBackground()`), and hard reminders always bypass DND
/// (D9), so neither is stored here (schema v3).
class AppSettings {
  static const int minRetractSeconds = 8;
  static const int maxRetractSeconds = 12;

  const AppSettings._validated({
    required this.overlayCorner,
    required this.retractSeconds,
    required this.defaultSnoozeMinutes,
  });

  /// Safe default preferences obeying constitution V (8-12 s retract).
  const AppSettings.defaults()
    : overlayCorner = OverlayCorner.bottomRight,
      retractSeconds = 10,
      defaultSnoozeMinutes = 10;

  factory AppSettings({
    OverlayCorner overlayCorner = OverlayCorner.bottomRight,
    int retractSeconds = 10,
    int defaultSnoozeMinutes = 10,
  }) {
    if (retractSeconds < minRetractSeconds ||
        retractSeconds > maxRetractSeconds) {
      throw ArgumentError.value(
        retractSeconds,
        'retractSeconds',
        'must be between $minRetractSeconds and $maxRetractSeconds seconds',
      );
    }
    if (defaultSnoozeMinutes <= 0) {
      throw ArgumentError.value(
        defaultSnoozeMinutes,
        'defaultSnoozeMinutes',
        'must be positive',
      );
    }
    return AppSettings._validated(
      overlayCorner: overlayCorner,
      retractSeconds: retractSeconds,
      defaultSnoozeMinutes: defaultSnoozeMinutes,
    );
  }

  final OverlayCorner overlayCorner;
  final int retractSeconds;
  final int defaultSnoozeMinutes;

  AppSettings copyWith({
    OverlayCorner? overlayCorner,
    int? retractSeconds,
    int? defaultSnoozeMinutes,
  }) {
    return AppSettings(
      overlayCorner: overlayCorner ?? this.overlayCorner,
      retractSeconds: retractSeconds ?? this.retractSeconds,
      defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.overlayCorner == overlayCorner &&
      other.retractSeconds == retractSeconds &&
      other.defaultSnoozeMinutes == defaultSnoozeMinutes;

  @override
  int get hashCode =>
      Object.hash(overlayCorner, retractSeconds, defaultSnoozeMinutes);

  @override
  String toString() =>
      'AppSettings(corner: ${overlayCorner.name}, retract: ${retractSeconds}s, '
      'snooze: ${defaultSnoozeMinutes}m)';
}
