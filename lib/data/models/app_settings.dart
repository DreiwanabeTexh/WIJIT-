import '../../platform/overlay_request.dart';

/// Typed local app preferences (maps to the key-value `settings` table).
/// Pure Dart (constitution II).
class AppSettings {
  static const int minRetractSeconds = 8;
  static const int maxRetractSeconds = 12;

  const AppSettings._validated({
    required this.overlayCorner,
    required this.retractSeconds,
    required this.defaultSnoozeMinutes,
    required this.hardRemindersBypassDnd,
    required this.backgroundModeEnabled,
  });

  /// Safe default preferences obeying constitution V (8-12 s retract) and
  /// spec 011 FR-008 (background mode opt-in).
  const AppSettings.defaults()
    : overlayCorner = OverlayCorner.bottomRight,
      retractSeconds = 10,
      defaultSnoozeMinutes = 10,
      hardRemindersBypassDnd = false,
      backgroundModeEnabled = false;

  factory AppSettings({
    OverlayCorner overlayCorner = OverlayCorner.bottomRight,
    int retractSeconds = 10,
    int defaultSnoozeMinutes = 10,
    bool hardRemindersBypassDnd = false,
    bool backgroundModeEnabled = false,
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
      hardRemindersBypassDnd: hardRemindersBypassDnd,
      backgroundModeEnabled: backgroundModeEnabled,
    );
  }

  final OverlayCorner overlayCorner;
  final int retractSeconds;
  final int defaultSnoozeMinutes;
  final bool hardRemindersBypassDnd;
  final bool backgroundModeEnabled;

  AppSettings copyWith({
    OverlayCorner? overlayCorner,
    int? retractSeconds,
    int? defaultSnoozeMinutes,
    bool? hardRemindersBypassDnd,
    bool? backgroundModeEnabled,
  }) {
    return AppSettings(
      overlayCorner: overlayCorner ?? this.overlayCorner,
      retractSeconds: retractSeconds ?? this.retractSeconds,
      defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
      hardRemindersBypassDnd:
          hardRemindersBypassDnd ?? this.hardRemindersBypassDnd,
      backgroundModeEnabled:
          backgroundModeEnabled ?? this.backgroundModeEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.overlayCorner == overlayCorner &&
      other.retractSeconds == retractSeconds &&
      other.defaultSnoozeMinutes == defaultSnoozeMinutes &&
      other.hardRemindersBypassDnd == hardRemindersBypassDnd &&
      other.backgroundModeEnabled == backgroundModeEnabled;

  @override
  int get hashCode => Object.hash(
    overlayCorner,
    retractSeconds,
    defaultSnoozeMinutes,
    hardRemindersBypassDnd,
    backgroundModeEnabled,
  );

  @override
  String toString() =>
      'AppSettings(corner: ${overlayCorner.name}, retract: ${retractSeconds}s, '
      'snooze: ${defaultSnoozeMinutes}m, bypassDnd: $hardRemindersBypassDnd, '
      'background: $backgroundModeEnabled)';
}
