/// Non-fatal native alarm sync refusal reported by [AlarmScheduler] (Spec 012).
///
/// Pure Dart (Constitution II). Never stores user-entered message text so it is
/// safe to surface or log without leaking personal reminder contents.
class AlarmSyncIssue {
  const AlarmSyncIssue({
    required this.nativeAlarmId,
    required this.reason,
    this.itemId,
  });

  final int nativeAlarmId;
  final String reason;
  final int? itemId;

  String get userMessage => describeAlarmRefusal(reason);

  @override
  bool operator ==(Object other) =>
      other is AlarmSyncIssue &&
      other.nativeAlarmId == nativeAlarmId &&
      other.reason == reason &&
      other.itemId == itemId;

  @override
  int get hashCode => Object.hash(nativeAlarmId, reason, itemId);

  @override
  String toString() =>
      'AlarmSyncIssue(nativeAlarmId: $nativeAlarmId, reason: $reason, itemId: $itemId)';
}

/// Translates a native [AlarmRefused.reason] code into a concise, privacy-safe
/// message for UI banners.
String describeAlarmRefusal(String reason) {
  switch (reason) {
    case 'exact_alarm_not_allowed':
      return 'Saved locally, but exact alarm permission is disabled. Enable exact alarms in Android settings so it can ring while the app is closed.';
    case 'time_in_past':
      return 'Saved locally, but the scheduled alarm time has already passed.';
    case 'not_available':
      return 'Saved locally, but native alarm scheduling is not available on this device.';
    case 'schedule_failed':
      return 'Saved locally, but Android could not schedule the alarm. Reopen WIJIT to retry.';
    default:
      return 'Saved locally, but the native alarm could not be scheduled ($reason).';
  }
}
