import 'package:flutter/foundation.dart';
import 'package:life_hub/core/database/app_database.dart';

/// How far along a project is, from its tasks.
@immutable
class ProjectProgress {
  const ProjectProgress(this.done, this.total);

  /// Tasks counted as done, and all counted.
  final int done;
  final int total;

  /// 0 to 1; 0 when there are no tasks.
  double get fraction => total == 0 ? 0 : done / total;

  /// Whole percent, rounded down so 99.6% doesn't read as done.
  int get percent => total == 0 ? 0 : (done * 100) ~/ total;

  bool get hasTasks => total > 0;

  /// "3 of 8 tasks done", "No tasks yet".
  String get label =>
      total == 0 ? 'No tasks yet' : '$done of $total ${total == 1 ? 'task' : 'tasks'} done';

  /// Progress from [tasks] (a project's tasks and subtasks).
  ///
  /// Only tasks with no subtasks of their own are counted, so a task split
  /// into three steps counts as three. One counts as done when it, or a
  /// task it belongs to, is completed: ticking off a whole task finishes
  /// its steps. Archived tasks don't count. A subtask whose parent is gone
  /// counts on its own.
  factory ProjectProgress.of(Iterable<TaskRecord> tasks) {
    final live = {
      for (final t in tasks)
        if (t.status != TaskStatus.archived) t.id: t,
    };
    final hasChildren = {
      for (final t in live.values)
        if (t.parentTaskId case final parent? when live.containsKey(parent)) parent,
    };
    bool doneOrAncestorDone(TaskRecord t) {
      final seen = <String>{};
      TaskRecord? current = t;
      while (current != null && seen.add(current.id)) {
        if (current.status == TaskStatus.completed) return true;
        current = live[current.parentTaskId];
      }
      return false;
    }

    var done = 0;
    var total = 0;
    for (final t in live.values) {
      if (hasChildren.contains(t.id)) continue;
      total++;
      if (doneOrAncestorDone(t)) done++;
    }
    return ProjectProgress(done, total);
  }

  @override
  bool operator ==(Object other) =>
      other is ProjectProgress && other.done == done && other.total == total;

  @override
  int get hashCode => Object.hash(done, total);

  @override
  String toString() => 'ProjectProgress($done/$total)';
}

/// A task with its subtasks, for the project's task list.
@immutable
class TaskNode {
  const TaskNode(this.task, this.children);

  final TaskRecord task;
  final List<TaskNode> children;
}

/// [tasks] as a tree, keeping their order: top-level tasks with their
/// subtasks beneath. A subtask whose parent is missing shows at the top.
List<TaskNode> taskTree(List<TaskRecord> tasks) {
  final ids = {for (final t in tasks) t.id};
  final byParent = <String?, List<TaskRecord>>{};
  for (final t in tasks) {
    final parent = ids.contains(t.parentTaskId) && t.parentTaskId != t.id ? t.parentTaskId : null;
    byParent.putIfAbsent(parent, () => []).add(t);
  }
  final placed = <String>{};
  List<TaskNode> build(String? parent) => [
    for (final t in byParent[parent] ?? const <TaskRecord>[])
      if (placed.add(t.id)) TaskNode(t, build(t.id)),
  ];
  return build(null);
}

/// How the project list is grouped.
enum ProjectGrouping {
  area('Room'),
  status('Status');

  const ProjectGrouping(this.label);

  final String label;
}

/// The heading for projects with no room or area.
const noArea = 'No room set';

/// [projects] in groups: by room (A to Z, with "No room set" last) or by
/// status (board order). Empty groups are left out.
List<(String, List<HomeProjectRecord>)> groupProjects(
  List<HomeProjectRecord> projects,
  ProjectGrouping by,
) {
  switch (by) {
    case ProjectGrouping.status:
      final columns = boardColumns(projects);
      return [
        for (final s in ProjectStatus.values)
          if (columns[s]!.isNotEmpty) (s.label, columns[s]!),
      ];
    case ProjectGrouping.area:
      final groups = <String, List<HomeProjectRecord>>{};
      final keys = <String, String>{};
      for (final p in projects) {
        final area = (p.area ?? '').trim();
        // "kitchen" and "Kitchen" are one group, named as first typed.
        final key = area.toLowerCase();
        keys.putIfAbsent(key, () => area.isEmpty ? noArea : area);
        groups.putIfAbsent(key, () => []).add(p);
      }
      final order = groups.keys.toList()
        ..sort((a, b) {
          if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
          return a.compareTo(b);
        });
      return [for (final k in order) (keys[k]!, groups[k]!..sort(_byOrder))];
  }
}

/// Every status's projects (empty ones included), each column by its
/// order, then name.
Map<ProjectStatus, List<HomeProjectRecord>> boardColumns(List<HomeProjectRecord> projects) => {
  for (final s in ProjectStatus.values)
    s: [
      for (final p in projects)
        if (p.status == s) p,
    ]..sort(_byOrder),
};

int _byOrder(HomeProjectRecord a, HomeProjectRecord b) {
  final byOrder = a.sortOrder.compareTo(b.sortOrder);
  if (byOrder != 0) return byOrder;
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.id.compareTo(b.id);
}

/// "$1,250" for whole dollars, "$1,250.50" otherwise.
String formatCents(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final dollars = (abs ~/ 100).toString();
  final grouped = StringBuffer();
  for (var i = 0; i < dollars.length; i++) {
    if (i > 0 && (dollars.length - i) % 3 == 0) grouped.write(',');
    grouped.write(dollars[i]);
  }
  final rest = abs % 100;
  final text = rest == 0 ? '\$$grouped' : '\$$grouped.${rest.toString().padLeft(2, '0')}';
  return negative ? '-$text' : text;
}

/// Reads a typed amount ("1250", "\$1,250.50", "12.5") as cents; null when
/// it isn't an amount or is negative. Empty text is null too.
int? parseCents(String text) {
  final clean = text.trim().replaceAll(',', '').replaceAll('\$', '');
  if (clean.isEmpty) return null;
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(clean);
  if (match == null) return null;
  final dollars = int.parse(match.group(1)!);
  final cents = (match.group(2) ?? '').padRight(2, '0');
  return dollars * 100 + int.parse(cents);
}
