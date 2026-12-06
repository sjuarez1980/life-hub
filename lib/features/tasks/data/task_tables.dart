import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/core/dates.dart';

/// A task's priority. [wire] is the value stored locally and on the server.
enum TaskPriority {
  none('none'),
  low('low'),
  medium('medium'),
  high('high');

  const TaskPriority(this.wire);

  final String wire;
}

/// Where a task stands. [wire] is the value stored locally and on the server.
enum TaskStatus {
  notStarted('not_started'),
  inProgress('in_progress'),
  completed('completed'),
  postponed('postponed'),
  archived('archived');

  const TaskStatus(this.wire);

  final String wire;

  /// Still to do: counts as overdue once its date has passed. Postponed
  /// tasks don't (they were put off on purpose), nor done or archived ones.
  bool get isOpen => this == notStarted || this == inProgress;
}

/// Stores an enum by its wire value ("not_started"), not its Dart name.
class WireEnumConverter<T extends Enum> extends TypeConverter<T, String> {
  const WireEnumConverter(this._values, this._wire);

  final List<T> _values;
  final String Function(T) _wire;

  @override
  T fromSql(String fromDb) => _values.firstWhere(
    (v) => _wire(v) == fromDb,
    orElse: () => _values.first,
  );

  @override
  String toSql(T value) => _wire(value);
}

String _priorityWire(TaskPriority p) => p.wire;
String _statusWire(TaskStatus s) => s.wire;

const priorityConverter = WireEnumConverter<TaskPriority>(
  TaskPriority.values,
  _priorityWire,
);
const statusConverter = WireEnumConverter<TaskStatus>(
  TaskStatus.values,
  _statusWire,
);

/// A plain date stored as "YYYY-MM-DD".
class LocalDateConverter extends TypeConverter<LocalDate, String> {
  const LocalDateConverter();

  @override
  LocalDate fromSql(String fromDb) => LocalDate.parse(fromDb);

  @override
  String toSql(LocalDate value) => value.toString();
}

/// A list of record ids (or other short texts) stored as a JSON array (the
/// server's JSON field).
class IdListConverter extends TypeConverter<List<String>, String> {
  const IdListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    return decoded is List ? [for (final id in decoded) id.toString()] : const [];
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// A list of whole numbers stored as a JSON array.
class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    return decoded is List
        ? [
            for (final n in decoded)
              if (n is num) n.toInt(),
          ]
        : const [];
  }

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

/// Task categories (Work, Family, ...). Default ones are added for a new
/// planner; see DefaultCategories.
@DataClassName('CategoryRecord')
class Categories extends Table with OwnedRecord {
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// A category color name from the theme (PlannerCategory.name), such as
  /// "work". Never a color value: colors come only from the theme.
  TextColumn get color => text()();

  /// A Material icon name, such as "work".
  TextColumn get icon => text().nullable()();

  /// The planner section it belongs to (work, home, family, personal).
  TextColumn get section => text().nullable()();

  IntColumn get sort => integer().withDefault(const Constant(0))();
}

/// Tags (the server's `tags` collection; the Dart name avoids clashing
/// with the test package's `Tags`).
@DataClassName('TagRecord')
class TaskTags extends Table with OwnedRecord {
  @override
  String get tableName => 'tags';

  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// A category color name from the theme, or null for the default.
  TextColumn get color => text().nullable()();
}

/// Tasks. Links to other records (category, tags, project, person) are ids;
/// an id with no matching record counts as "none".
@DataClassName('TaskRecord')
class Tasks extends Table with OwnedRecord {
  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get notes => text().nullable()();

  TextColumn get dueDate => text().map(const LocalDateConverter()).nullable()();

  /// Local wall-clock time "HH:MM" on [dueDate].
  TextColumn get dueTime => text().nullable()();

  TextColumn get priority => text()
      .map(priorityConverter)
      .withDefault(Constant(TaskPriority.none.wire))();

  TextColumn get status => text()
      .map(statusConverter)
      .withDefault(Constant(TaskStatus.notStarted.wire))();

  /// A category id.
  TextColumn get category => text().nullable()();

  /// Tag ids, as a JSON array.
  TextColumn get tags =>
      text().map(const IdListConverter()).withDefault(const Constant('[]'))();

  /// How it repeats: an RFC 5545 RRULE such as "RRULE:FREQ=WEEKLY;BYDAY=MO".
  TextColumn get recurrence => text().nullable()();

  /// The day it is on Today's Focus, if any.
  TextColumn get focusDate =>
      text().map(const LocalDateConverter()).nullable()();

  /// work, home, family, personal, ...
  TextColumn get section => text().nullable()();

  TextColumn get projectId => text().nullable()();
  TextColumn get personId => text().nullable()();

  /// The task this one is a subtask of (Step 2.4).
  TextColumn get parentTaskId => text().nullable()();

  /// 0 when there is no estimate.
  IntColumn get estimatedMinutes => integer().withDefault(const Constant(0))();

  /// When it was completed (UTC).
  DateTimeColumn get completedAt => dateTime().nullable()();

  RealColumn get sortOrder => real().withDefault(const Constant(0))();

  /// The date it was carried forward from, when unfinished work rolled over.
  TextColumn get rolledFromDate =>
      text().map(const LocalDateConverter()).nullable()();

  /// Reminders: minutes before the due time (0 = at the time), such as
  /// [0, 15]. Empty for no reminder. A quick-add Reminder is a task with
  /// [0].
  TextColumn get reminderMinutes =>
      text().map(const IntListConverter()).withDefault(const Constant('[]'))();
}
