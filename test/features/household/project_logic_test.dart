import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';

import '../../helpers/calendar_fixtures.dart';

void main() {
  TaskRecord task(String id, {String? parent, TaskStatus status = TaskStatus.notStarted}) =>
      testTask(
        id: id.padRight(15, 'x'),
        title: id,
        status: status,
      ).copyWith(parentTaskId: Value(parent?.padRight(15, 'x')));

  const done = TaskStatus.completed;

  group('progress', () {
    test('no tasks: nothing to count', () {
      final p = ProjectProgress.of(const []);
      expect((p.done, p.total, p.fraction, p.percent, p.hasTasks), (0, 0, 0.0, 0, false));
      expect(p.label, 'No tasks yet');
    });

    test('done tasks over all tasks', () {
      final p = ProjectProgress.of([
        task('a', status: done),
        task('b'),
        task('c', status: TaskStatus.inProgress),
        task('d', status: done),
      ]);
      expect(p, const ProjectProgress(2, 4));
      expect((p.fraction, p.percent, p.label), (0.5, 50, '2 of 4 tasks done'));
    });

    test('a task with subtasks counts as its subtasks', () {
      final p = ProjectProgress.of([
        task('paint'),
        task('tape', parent: 'paint', status: done),
        task('prime', parent: 'paint'),
        task('coat', parent: 'paint'),
        task('hang'),
      ]);
      // tape, prime, coat and hang: one of four.
      expect(p, const ProjectProgress(1, 4));
      expect(p.percent, 25);
    });

    test('finishing a whole task finishes its subtasks', () {
      final p = ProjectProgress.of([
        task('paint', status: done),
        task('tape', parent: 'paint'),
        task('prime', parent: 'paint'),
        task('hang'),
      ]);
      expect(p, const ProjectProgress(2, 3));
    });

    test('subtasks of subtasks count once each', () {
      final p = ProjectProgress.of([
        task('floor'),
        task('remove', parent: 'floor', status: done),
        task('lay', parent: 'floor'),
        task('glue', parent: 'lay', status: done),
        task('boards', parent: 'lay'),
      ]);
      // remove, glue, boards.
      expect(p, const ProjectProgress(2, 3));
    });

    test('archived tasks are left out; a subtask whose parent is gone counts alone', () {
      final p = ProjectProgress.of([
        task('a', status: done),
        task('b', status: TaskStatus.archived),
        task('c', parent: 'missing', status: done),
        task('d', status: TaskStatus.postponed),
      ]);
      expect(p, const ProjectProgress(2, 3));
    });

    test('an archived parent no longer holds its subtasks', () {
      final p = ProjectProgress.of([
        task('a', status: TaskStatus.archived),
        task('b', parent: 'a'),
        task('c', parent: 'a', status: done),
      ]);
      expect(p, const ProjectProgress(1, 2));
    });

    test('percent rounds down so a nearly finished project is not 100%', () {
      final tasks = [
        for (var i = 0; i < 300; i++) task('t$i', status: i == 0 ? TaskStatus.notStarted : done),
      ];
      final p = ProjectProgress.of(tasks);
      expect((p.done, p.total, p.percent), (299, 300, 99));
      expect(ProjectProgress.of([task('only')]).label, '0 of 1 task done');
    });

    test('a loop of parents does not hang', () {
      final p = ProjectProgress.of([
        task('a', parent: 'b'),
        task('b', parent: 'a'),
        task('c', status: done),
      ]);
      expect(p.total, greaterThanOrEqualTo(1));
      expect(p.done, 1);
    });
  });

  test('the task tree keeps order and puts subtasks under their task', () {
    final tree = taskTree([
      task('paint'),
      task('hang'),
      task('tape', parent: 'paint'),
      task('prime', parent: 'paint'),
      task('orphan', parent: 'gone'),
    ]);
    expect([for (final n in tree) n.task.title], ['paint', 'hang', 'orphan']);
    expect([for (final n in tree.first.children) n.task.title], ['tape', 'prime']);
    expect(tree[1].children, isEmpty);
  });

  group('grouping', () {
    HomeProjectRecord project(
      String name, {
      String? area,
      ProjectStatus status = ProjectStatus.idea,
      double order = 0,
    }) => HomeProjectRecord(
      id: 'proj${name.padRight(11, 'x').substring(0, 11).toLowerCase()}',
      owner: 'user00000000001',
      deleted: false,
      clientUpdated: DateTime.utc(2026, 12, 4),
      syncState: SyncState.synced,
      name: name,
      area: area,
      priority: TaskPriority.none,
      status: status,
      sortOrder: order,
    );

    final projects = [
      project('Deck', area: 'Yard', status: ProjectStatus.planned),
      project('Backsplash', area: 'kitchen', status: ProjectStatus.inProgress),
      project('Cabinets', area: 'Kitchen', status: ProjectStatus.idea),
      project('Smoke alarms'),
      project('Shed', area: '  ', status: ProjectStatus.done),
    ];

    test('by room: A to Z, one group per room whatever the case, no room last', () {
      final groups = groupProjects(projects, ProjectGrouping.area);
      expect([for (final (t, _) in groups) t], ['kitchen', 'Yard', noArea]);
      expect([for (final p in groups.first.$2) p.name], ['Backsplash', 'Cabinets']);
      expect([for (final p in groups.last.$2) p.name], ['Shed', 'Smoke alarms']);
    });

    test('by status: board order, empty statuses left out', () {
      final groups = groupProjects(projects, ProjectGrouping.status);
      expect([for (final (t, _) in groups) t], ['Idea', 'Planned', 'In progress', 'Done']);
      expect([for (final p in groups.first.$2) p.name], ['Cabinets', 'Smoke alarms']);
    });

    test('board columns: every status, each by its order then name', () {
      final columns = boardColumns([
        project('B', status: ProjectStatus.planned, order: 2),
        project('A', status: ProjectStatus.planned, order: 2),
        project('C', status: ProjectStatus.planned, order: 1),
      ]);
      expect(columns.keys, ProjectStatus.values);
      expect([for (final p in columns[ProjectStatus.planned]!) p.name], ['C', 'A', 'B']);
      expect(columns[ProjectStatus.onHold], isEmpty);
    });
  });

  test('money: cents to text and back', () {
    expect(
      [
        for (final c in [0, 5, 125000, 125050, 100000000]) formatCents(c),
      ],
      [r'$0', r'$0.05', r'$1,250', r'$1,250.50', r'$1,000,000'],
    );
    expect(formatCents(-1999), r'-$19.99');
    expect(
      [
        for (final t in ['1250', r'$1,250.50', '12.5', '0.07', ' 40 ']) parseCents(t),
      ],
      [125000, 125050, 1250, 7, 4000],
    );
    for (final bad in ['', 'abc', '-5', '1.234', '1.2.3']) {
      expect(parseCents(bad), isNull, reason: bad);
    }
  });
}
