// Regenerates docs/PROGRESS.md. Run from the repository root:  dart run tool/progress.dart
// Reads docs/roles/*.md and ROADMAP.md, asks git for unmerged branches (skipped if git is missing),
// and writes the page. Dev 1 runs it when merging; anyone can run it to see where the team stands.
import 'dart:io';

import 'progress/progress_report.dart';

Future<List<BranchActivity>> _unmergedBranches() async {
  try {
    final refs = await Process.run('git', [
      'for-each-ref',
      '--format=%(refname:short)|%(committerdate:short)',
      'refs/remotes/origin',
    ]);
    if (refs.exitCode != 0) return const [];
    final result = <BranchActivity>[];
    for (final line in (refs.stdout as String).split('\n')) {
      final parts = line.trim().split('|');
      if (parts.length != 2) continue;
      final name = parts[0];
      if (name == 'origin' || name == 'origin/HEAD' || name == 'origin/main' || name.startsWith('origin/spike/')) {
        continue;
      }
      final count = await Process.run('git', ['rev-list', '--count', 'origin/main..$name']);
      final n = int.tryParse((count.stdout as String).trim()) ?? 0;
      if (n > 0) result.add(BranchActivity(name, n, parts[1]));
    }
    return result;
  } on ProcessException {
    return const [];
  }
}

Future<void> main() async {
  final roleFiles = Directory('docs/roles')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.md'))
      .where((f) => !f.uri.pathSegments.last.toLowerCase().startsWith('readme'))
      .where((f) => !f.uri.pathSegments.last.contains('notes'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final roles = [
    for (final f in roleFiles) parseRole(f.path, f.readAsStringSync()),
  ].where((r) => r.checkpoints.isNotEmpty).toList();

  final roadmap = File('ROADMAP.md').readAsStringSync();
  final now = DateTime.now();
  final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  final report = renderReport(
    roles: roles,
    milestones: parseMilestones(roadmap),
    specs: parseSpecIndex(roadmap),
    branches: await _unmergedBranches(),
    generated: date,
  );
  File('docs/PROGRESS.md').writeAsStringSync(report);
  stdout.writeln('Wrote docs/PROGRESS.md (${roles.length} roles).');
}
