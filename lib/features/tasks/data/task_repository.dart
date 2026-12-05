import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/features/tasks/domain/recurrence.dart';

/// Reads and changes tasks. Reads come only from the local database;
/// changes go through [LocalWriter], so they sync like every other record.
///
/// Every query leaves out deleted tasks. Date queries also leave out
/// archived ones, but keep completed ones (screens show them ticked).
class TaskRepository {
  TaskRepository(this._db, this._writer, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalWriter _writer;
  final DateTime Function() _clock;

  $TasksTable get _tasks => _db.tasks;

  // Queries

  /// One task, or null.
  Future<TaskRecord?> find(String id) =>
      (_db.select(_tasks)..where((t) => t.id.equals(id) & t.deleted.equals(false)))
          .getSingleOrNull();

  Stream<TaskRecord?> watch(String id) =>
      (_db.select(_tasks)..where((t) => t.id.equals(id) & t.deleted.equals(false)))
          .watchSingleOrNull();

  /// Tasks due on [date]: timed ones first, by time; then the rest.
  Stream<List<TaskRecord>> watchDueOn(LocalDate date) => _watch(
    (t) => t.dueDate.equals(date.toString()) & _notArchived(t),
    _byDay,
  );

  /// Tasks due from [from] to [to], both included, by date then time.
  Stream<List<TaskRecord>> watchDueBetween(LocalDate from, LocalDate to) => _watch(
    (t) =>
        t.dueDate.isBiggerOrEqualValue(from.toString()) &
        t.dueDate.isSmallerOrEqualValue(to.toString()) &
        _notArchived(t),
    _byDay,
  );

  /// Open tasks (not started or in progress) due before [today], oldest
  /// first.
  Stream<List<TaskRecord>> watchOverdue(LocalDate today) => _watch(
    (t) => t.dueDate.isSmallerThanValue(today.toString()) & _open(t),
    _byDay,
  );

  /// Today's Focus for [date], in the order the person arranged it.
  Stream<List<TaskRecord>> watchFocus(LocalDate date) => _watch(
    (t) => t.focusDate.equals(date.toString()) & _notArchived(t),
    _bySortOrder,
  );

  /// Tasks in a planner section (work, home, family, personal).
  Stream<List<TaskRecord>> watchBySection(String section) =>
      _watch((t) => t.section.equals(section) & _notArchived(t), _bySortOrder);

  Stream<List<TaskRecord>> watchByProject(String projectId) =>
      _watch((t) => t.projectId.equals(projectId) & _notArchived(t), _bySortOrder);

  Stream<List<TaskRecord>> watchByPerson(String personId) =>
      _watch((t) => t.personId.equals(personId) & _notArchived(t), _bySortOrder);

  /// Open tasks due from [from] to [to], both included, by date then time.
  Stream<List<TaskRecord>> watchOpenBetween(LocalDate from, LocalDate to) => _watch(
    (t) =>
        t.dueDate.isBiggerOrEqualValue(from.toString()) &
        t.dueDate.isSmallerOrEqualValue(to.toString()) &
        _open(t),
    _byDay,
  );

  /// Tasks in a category that aren't archived: dated ones by date first,
  /// then undated ones.
  Stream<List<TaskRecord>> watchByCategory(String categoryId) =>
      _watch((t) => t.category.equals(categoryId) & _notArchived(t), (t) => [
        OrderingTerm.asc(t.dueDate.isNull()),
        ..._byDay(t),
      ]);

  /// Every task that isn't archived, newest first (debug list).
  Stream<List<TaskRecord>> watchAll() => _watch(
    _notArchived,
    (t) => [OrderingTerm.desc(t.clientUpdated), OrderingTerm.asc(t.id)],
  );

  // Changes

  /// Adds a task and returns its id. Only [title] is required.
  Future<String> add(TasksCompanion task) {
    final title = task.title;
    if (!title.present || title.value.trim().isEmpty) {
      throw ArgumentError('A task needs a title.');
    }
    return _writer.insert(_tasks, task.copyWith(title: Value(title.value.trim())));
  }

  /// Changes some fields of a task.
  Future<void> edit(String id, TasksCompanion changes) =>
      _writer.update(_tasks, id, changes);

  Future<void> delete(String id) => _writer.delete(_tasks, id);

  /// Moves a task to another day, keeping its time. When it was on Today's
  /// Focus for [leavingFocusOf] (the day it is moved away from), it comes
  /// off that day's focus.
  Future<void> moveTo(String id, LocalDate day, {LocalDate? leavingFocusOf}) =>
      _writer.transaction(() async {
        final task = await find(id);
        if (task == null) throw StateError('No task $id.');
        final leaves = leavingFocusOf != null &&
            task.focusDate == leavingFocusOf &&
            day != leavingFocusOf;
        await edit(
          id,
          TasksCompanion(
            dueDate: Value(day),
            focusDate: leaves ? const Value(null) : const Value.absent(),
          ),
        );
      });

  /// Puts a task in a time slot: due on [day] at [time] ("HH:MM").
  Future<void> schedule(String id, LocalDate day, String time) {
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
      throw ArgumentError.value(time, 'time', 'Not an HH:MM time');
    }
    return edit(id, TasksCompanion(dueDate: Value(day), dueTime: Value(time)));
  }

  /// Takes a task out of its time slot; it stays due on its day.
  Future<void> unschedule(String id) =>
      edit(id, const TasksCompanion(dueTime: Value(null)));

  /// Defers a task from [from] to the next day. It is carried, not copied:
  /// its due date changes and [TaskRecord.rolledFromDate] keeps the first
  /// day it was put off. If it was on [from]'s focus it stays on the focus,
  /// for the next day.
  Future<void> deferToTomorrow(String id, {required LocalDate from}) =>
      _writer.transaction(() async {
        final task = await find(id);
        if (task == null) throw StateError('No task $id.');
        final next = from.addDays(1);
        await edit(
          id,
          TasksCompanion(
            dueDate: Value(next),
            rolledFromDate: Value(task.rolledFromDate ?? task.dueDate ?? from),
            focusDate: task.focusDate == from ? Value(next) : const Value.absent(),
          ),
        );
      });

  /// Carries one unfinished task to [target] (see [carryForward]).
  Future<void> carry(String id, LocalDate target) => _writer.transaction(() async {
    final task = await find(id);
    if (task == null) throw StateError('No task $id.');
    if (task.dueDate == target) return;
    await edit(
      id,
      TasksCompanion(
        dueDate: Value(target),
        rolledFromDate: Value(task.rolledFromDate ?? task.dueDate),
      ),
    );
  });

  /// Carries unfinished work forward: every open task due from [from] to
  /// [to] moves to [target]. The task itself moves (its due date changes);
  /// nothing is copied, so running this twice moves nothing more.
  /// [TaskRecord.rolledFromDate] keeps the first date a task was carried
  /// from, so a task carried again still shows where it started. Returns
  /// the ids moved.
  Future<List<String>> carryForward({
    required LocalDate from,
    required LocalDate to,
    required LocalDate target,
  }) => _writer.transaction(() async {
    final open = await (_db.select(_tasks)
          ..where(
            (t) =>
                t.deleted.equals(false) &
                t.dueDate.isBiggerOrEqualValue(from.toString()) &
                t.dueDate.isSmallerOrEqualValue(to.toString()) &
                _open(t),
          )
          ..orderBy([for (final term in _byDay(_tasks)) (_) => term]))
        .get();
    final moved = <String>[];
    for (final task in open) {
      if (task.dueDate == target) continue;
      await carry(task.id, target);
      moved.add(task.id);
    }
    return moved;
  });

  /// Puts a task on (or, with null, takes it off) Today's Focus.
  Future<void> setFocus(String id, LocalDate? date) =>
      edit(id, TasksCompanion(focusDate: Value(date)));

  /// Sets a status other than completed (use [complete] for that). Leaving
  /// completed clears the completion time.
  Future<void> setStatus(String id, TaskStatus status) {
    if (status == TaskStatus.completed) return complete(id);
    return edit(
      id,
      TasksCompanion(status: Value(status), completedAt: const Value(null)),
    );
  }

  /// Marks a task completed. For a repeating task this also makes the next
  /// occurrence, once: its id is worked out from this task's id, so
  /// completing again (or on another device) finds the same next task
  /// instead of making a second one. Returns the next task's id, if any.
  Future<String?> complete(String id) => _writer.transaction(() async {
    final task = await find(id);
    if (task == null) throw StateError('No task $id.');
    if (task.status != TaskStatus.completed) {
      await edit(
        id,
        TasksCompanion(
          status: const Value(TaskStatus.completed),
          completedAt: Value(_clock().toUtc()),
        ),
      );
    }
    final rule = task.recurrence;
    if (rule == null) return null;
    final next = Recurrence.next(rule, task.dueDate ?? LocalDate.today(_clock));
    if (next == null) return null;

    final nextId = nextOccurrenceId(task.id);
    // Any row, deleted or not: a next task that was deleted stays deleted.
    final existing = await (_db.select(_tasks)..where((t) => t.id.equals(nextId)))
        .getSingleOrNull();
    if (existing != null) return nextId;
    await _writer.insert(
      _tasks,
      TasksCompanion(
        title: Value(task.title),
        notes: Value(task.notes),
        dueDate: Value(next.date),
        dueTime: Value(task.dueTime),
        priority: Value(task.priority),
        category: Value(task.category),
        tags: Value(task.tags),
        recurrence: Value(next.rule),
        section: Value(task.section),
        projectId: Value(task.projectId),
        personId: Value(task.personId),
        estimatedMinutes: Value(task.estimatedMinutes),
        sortOrder: Value(task.sortOrder),
      ),
      id: nextId,
      // Made by rule: identical on every device that makes it, and any
      // edit a person makes to it wins.
      clientUpdated: generatedRecordTime,
    );
    return nextId;
  });

  /// Back to not started (undoing a completion). A next occurrence that was
  /// already made stays.
  Future<void> reopen(String id) => setStatus(id, TaskStatus.notStarted);

  /// The id of the occurrence that follows task [id].
  static String nextOccurrenceId(String id) => derivedId('next-occurrence:$id');

  // Helpers

  Stream<List<TaskRecord>> _watch(
    Expression<bool> Function($TasksTable t) filter,
    List<OrderingTerm> Function($TasksTable t) order,
  ) =>
      (_db.select(_tasks)
            ..where((t) => t.deleted.equals(false) & filter(t))
            ..orderBy([for (final term in order(_tasks)) (_) => term]))
          .watch();

  static Expression<bool> _notArchived($TasksTable t) =>
      t.status.equalsValue(TaskStatus.archived).not();

  static Expression<bool> _open($TasksTable t) => t.status.isInValues([
    TaskStatus.notStarted,
    TaskStatus.inProgress,
  ]);

  static List<OrderingTerm> _byDay($TasksTable t) => [
    OrderingTerm.asc(t.dueDate),
    // Timed tasks first, by time.
    OrderingTerm.asc(t.dueTime.isNull()),
    OrderingTerm.asc(t.dueTime),
    OrderingTerm.asc(t.sortOrder),
    OrderingTerm.asc(t.title),
    OrderingTerm.asc(t.id),
  ];

  static List<OrderingTerm> _bySortOrder($TasksTable t) => [
    OrderingTerm.asc(t.sortOrder),
    OrderingTerm.asc(t.dueDate.isNull()),
    OrderingTerm.asc(t.dueDate),
    OrderingTerm.asc(t.title),
    OrderingTerm.asc(t.id),
  ];
}
