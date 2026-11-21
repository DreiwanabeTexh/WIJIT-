String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

/// User-configured app blocklist entry during which soft nudges are suppressed
/// (maps to `quiet_apps`). Pure Dart (constitution II).
class QuietApp {
  QuietApp({
    required String packageName,
    required String displayName,
    required this.addedAt,
  }) : packageName = _requireNonEmpty(packageName, 'packageName'),
       displayName = _requireNonEmpty(displayName, 'displayName');

  final String packageName;
  final String displayName;
  final DateTime addedAt;

  QuietApp copyWith({
    String? packageName,
    String? displayName,
    DateTime? addedAt,
  }) {
    return QuietApp(
      packageName: packageName ?? this.packageName,
      displayName: displayName ?? this.displayName,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is QuietApp &&
      other.packageName == packageName &&
      other.displayName == displayName &&
      other.addedAt == addedAt;

  @override
  int get hashCode => Object.hash(packageName, displayName, addedAt);

  @override
  String toString() => 'QuietApp($packageName, $displayName)';
}
