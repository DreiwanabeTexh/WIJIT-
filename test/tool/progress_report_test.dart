import 'package:flutter_test/flutter_test.dart';

import '../../tool/progress/progress_report.dart';

const roleMarkdown = '''
# Dev 3: Data + Features + View-models

**Assigned to:** Dev 3

## Checkpoints
- [x] **1. Fakes first (week 1).** Repository interfaces with in-memory fakes. *Done when:* ok.
- [ ] **2. drift schema.** Tables for reminders. *Done when:* tests pass.
- [ ] **3. Real view-models.** Replace the fake data.

## Hand-offs
- [ ] this line is not a checkpoint
''';

const roadmap = '''
# ROADMAP

## Milestone 0: Foundations *(current)*
- [x] Spec Kit initialised
- [~] Project scaffolding
- [ ] Something not started

## Milestone 1: Core Engine
- [x] 004 context gate
- [ ] 001 data model
- **Exit:** a plain line that is not a task

## Spec index
| ID | Name | Depends on | Owner | Status |
|---|---|---|---|---|
| 001 | drift data model | none | Dev 3 | todo |
| 004 | context_gate bridge | none | Dev 1 | done |
| 008 | notes/alarm | 001, 002 | Dev 3 (logic) + Assets 1 (screens) | todo |
''';

void main() {
  group('role checkpoints', () {
    final role = parseRole('docs/roles/dev3-data-features.md', roleMarkdown);

    test('reads the role name from the heading', () {
      expect(role.name, 'Dev 3: Data + Features + View-models');
    });

    test('counts only the lines under "## Checkpoints"', () {
      expect(role.checkpoints, hasLength(3));
      expect(role.done, 1);
    });

    test('titles come from the bold text', () {
      expect(role.checkpoints.map((c) => c.title),
          ['1. Fakes first (week 1).', '2. drift schema.', '3. Real view-models.']);
    });

    test('the next checkpoint is the first unchecked one', () {
      expect(role.next?.title, '2. drift schema.');
    });

    test('a finished role has no next checkpoint', () {
      final finished = parseRole('x.md', '# Dev 1: X\n\n## Checkpoints\n- [x] **1. A.** done\n');
      expect(finished.next, isNull);
      expect(finished.done, finished.checkpoints.length);
    });

    test('a role file with no checkpoints section is empty, not a crash', () {
      final empty = parseRole('x.md', '# Something\n');
      expect(empty.checkpoints, isEmpty);
    });
  });

  group('roadmap', () {
    test('milestones list only task lines with their state', () {
      final milestones = parseMilestones(roadmap);
      expect(milestones.map((m) => m.title), ['Milestone 0: Foundations', 'Milestone 1: Core Engine']);
      expect(milestones[0].items.map((i) => i.state),
          [ItemState.done, ItemState.inProgress, ItemState.todo]);
      expect(milestones[1].items, hasLength(2));
    });

    test('spec index rows are parsed with owner and status', () {
      final specs = parseSpecIndex(roadmap);
      expect(specs.map((s) => s.id), ['001', '004', '008']);
      expect(specs[1].status, 'done');
      expect(specs[2].owner, 'Dev 3 (logic) + Assets 1 (screens)');
    });
  });

  group('report', () {
    final role = parseRole('docs/roles/dev3-data-features.md', roleMarkdown);
    final report = renderReport(
      roles: [role],
      milestones: parseMilestones(roadmap),
      specs: parseSpecIndex(roadmap),
      branches: const [BranchActivity('origin/feat/001-data-model', 7, '2026-11-22')],
      generated: '2026-11-22',
    );

    test('has a title, the date and a per-role line with the next step', () {
      expect(report, contains('# Project progress'));
      expect(report, contains('2026-11-22'));
      expect(report, contains('1/3'));
      expect(report, contains('2. drift schema.'));
    });

    test('shows milestones and the spec table', () {
      expect(report, contains('Milestone 1: Core Engine'));
      expect(report, contains('| 004 |'));
    });

    test('shows unmerged branches so activity that is not on main is visible', () {
      expect(report, contains('origin/feat/001-data-model'));
      expect(report, contains('7 commits'));
    });

    test('says so when there are no unmerged branches', () {
      final none = renderReport(
        roles: [role],
        milestones: const [],
        specs: const [],
        branches: const [],
        generated: '2026-11-22',
      );
      expect(none, contains('No unmerged branches'));
    });

    test('a progress bar reflects the fraction', () {
      expect(progressBar(0, 4), '░░░░░░░░░░');
      expect(progressBar(2, 4), '█████░░░░░');
      expect(progressBar(4, 4), '██████████');
      expect(progressBar(0, 0), '░░░░░░░░░░');
    });
  });
}
