/// One app the user can open (it has a launcher icon). Pure Dart.
class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.label,
    required this.isGameLikely,
  });

  /// Reads a native map. A missing or empty name falls back to the package so the screen always
  /// has something to show.
  factory InstalledApp.fromMap(Map<Object?, Object?> map) {
    final package = map['packageName'] as String;
    final label = map['label'];
    final game = map['isGameLikely'];
    return InstalledApp(
      packageName: package,
      label: label is String && label.isNotEmpty ? label : package,
      isGameLikely: game is bool ? game : null,
    );
  }

  /// Android's app identifier, for example `com.android.settings`. This is what a Quiet Apps
  /// blocklist stores.
  final String packageName;

  /// The name the user knows the app by.
  final String label;

  /// Likely a game (Android's game category or the curated list). `null` = could not be
  /// determined; never the same as `false`.
  final bool? isGameLikely;

  @override
  bool operator ==(Object other) =>
      other is InstalledApp &&
      other.packageName == packageName &&
      other.label == label &&
      other.isGameLikely == isGameLikely;

  @override
  int get hashCode => Object.hash(packageName, label, isGameLikely);

  @override
  String toString() => 'InstalledApp($packageName, $label, game: $isGameLikely)';
}
