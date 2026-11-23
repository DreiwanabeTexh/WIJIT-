import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Constitution II: all data models, repository interfaces, and in-memory fakes
/// under `lib/data/` must stay pure Dart so `lib/domain/` can import them
/// without pulling in Flutter or `dart:ui`.
void main() {
  final dartFiles = [
    File('lib/data/data.dart'),
    File('lib/data/wijit_data.dart'),
    ...Directory(
      'lib/data/models',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
    ...Directory(
      'lib/data/repositories',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
    ...Directory(
      'lib/data/fakes',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
    ...Directory(
      'lib/data/features',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
    ...Directory('lib/data/db').listSync().whereType<File>().where(
      (f) =>
          f.path.endsWith('.dart') &&
          !f.path.endsWith('.g.dart') &&
          !f.path.endsWith('local_database_opener.dart'),
    ),
  ];

  test('pure data contract directories are non-empty', () {
    expect(dartFiles.length, greaterThanOrEqualTo(43));
  });

  for (final file in dartFiles) {
    final normalized = file.path.replaceAll('\\', '/');
    test('$normalized has no Flutter or dart:ui import', () {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('package:flutter')));
      expect(source, isNot(contains('dart:ui')));
    });
  }
}
