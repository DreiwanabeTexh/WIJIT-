/// Coarse reason why a soft nudge was suppressed. Pure Dart (constitution II).
///
/// Privacy rule (constitution IV): never persist a foreground app package name
/// in the deferred queue — only this coarse reason category.
enum SuppressionReason { game, fullscreenVideo, call, dnd, quietApp }

/// Lifecycle status of a deferred nudge in `deferred_queue`.
enum DeferredNudgeStatus { queued, resurfaced, dismissed }

const Object _sentinel = Object();

String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

/// Input used to enqueue a suppressed soft nudge.
class DeferredNudgeDraft {
  DeferredNudgeDraft({
    required this.reminderId,
    this.instanceId,
    required String title,
    this.message = '',
    required this.reason,
    required this.queuedAt,
    this.expiresAt,
  }) : title = _requireNonEmpty(title, 'title') {
    if (reminderId <= 0) {
      throw ArgumentError.value(reminderId, 'reminderId', 'must be positive');
    }
    if (instanceId != null && instanceId! <= 0) {
      throw ArgumentError.value(instanceId, 'instanceId', 'must be positive');
    }
    if (expiresAt != null && !expiresAt!.isAfter(queuedAt)) {
      throw ArgumentError.value(
        expiresAt,
        'expiresAt',
        'must be after queuedAt',
      );
    }
  }

  final int reminderId;
  final int? instanceId;
  final String title;
  final String message;
  final SuppressionReason reason;
  final DateTime queuedAt;
  final DateTime? expiresAt;
}

/// Persisted deferred soft nudge (maps to `deferred_queue`).
class DeferredNudge {
  DeferredNudge({
    required this.id,
    required this.reminderId,
    this.instanceId,
    required String title,
    this.message = '',
    required this.reason,
    this.status = DeferredNudgeStatus.queued,
    required this.queuedAt,
    this.expiresAt,
    this.resurfacedAt,
  }) : title = _requireNonEmpty(title, 'title') {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
    if (reminderId <= 0) {
      throw ArgumentError.value(reminderId, 'reminderId', 'must be positive');
    }
    if (instanceId != null && instanceId! <= 0) {
      throw ArgumentError.value(instanceId, 'instanceId', 'must be positive');
    }
    if (expiresAt != null && !expiresAt!.isAfter(queuedAt)) {
      throw ArgumentError.value(
        expiresAt,
        'expiresAt',
        'must be after queuedAt',
      );
    }
  }

  final int id;
  final int reminderId;
  final int? instanceId;
  final String title;
  final String message;
  final SuppressionReason reason;
  final DeferredNudgeStatus status;
  final DateTime queuedAt;
  final DateTime? expiresAt;
  final DateTime? resurfacedAt;

  /// True when [expiresAt] is set and at or before [now].
  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !expiresAt!.isAfter(now);

  DeferredNudge copyWith({
    int? id,
    int? reminderId,
    Object? instanceId = _sentinel,
    String? title,
    String? message,
    SuppressionReason? reason,
    DeferredNudgeStatus? status,
    DateTime? queuedAt,
    Object? expiresAt = _sentinel,
    Object? resurfacedAt = _sentinel,
  }) {
    return DeferredNudge(
      id: id ?? this.id,
      reminderId: reminderId ?? this.reminderId,
      instanceId: identical(instanceId, _sentinel)
          ? this.instanceId
          : instanceId as int?,
      title: title ?? this.title,
      message: message ?? this.message,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      queuedAt: queuedAt ?? this.queuedAt,
      expiresAt: identical(expiresAt, _sentinel)
          ? this.expiresAt
          : expiresAt as DateTime?,
      resurfacedAt: identical(resurfacedAt, _sentinel)
          ? this.resurfacedAt
          : resurfacedAt as DateTime?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DeferredNudge &&
      other.id == id &&
      other.reminderId == reminderId &&
      other.instanceId == instanceId &&
      other.title == title &&
      other.message == message &&
      other.reason == reason &&
      other.status == status &&
      other.queuedAt == queuedAt &&
      other.expiresAt == expiresAt &&
      other.resurfacedAt == resurfacedAt;

  @override
  int get hashCode => Object.hash(
    id,
    reminderId,
    instanceId,
    title,
    message,
    reason,
    status,
    queuedAt,
    expiresAt,
    resurfacedAt,
  );

  @override
  String toString() =>
      'DeferredNudge(id: $id, title: $title, reason: ${reason.name}, '
      'status: ${status.name})';
}
