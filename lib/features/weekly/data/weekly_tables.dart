import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// One of a week's top priorities.
class WeeklyPriority {
  const WeeklyPriority(this.title, {this.done = false});

  /// Reads one entry of the server's JSON list; anything unexpected becomes
  /// an empty priority.
  factory WeeklyPriority.fromJson(Object? json) {
    if (json is! Map) return const WeeklyPriority('');
    final title = json['title'];
    return WeeklyPriority(
      title is String ? title : '',
      done: json['done'] == true,
    );
  }

  final String title;
  final bool done;

  /// Nothing written in it yet.
  bool get isEmpty => title.trim().isEmpty;

  WeeklyPriority copyWith({String? title, bool? done}) =>
      WeeklyPriority(title ?? this.title, done: done ?? this.done);

  Map<String, Object?> toJson() => {'title': title, 'done': done};

  @override
  bool operator ==(Object other) =>
      other is WeeklyPriority && other.title == title && other.done == done;

  @override
  int get hashCode => Object.hash(title, done);

  @override
  String toString() => 'WeeklyPriority($title${done ? ', done' : ''})';
}

/// The top priorities as a JSON array of {"title", "done"} objects.
class WeeklyPriorityListConverter
    extends TypeConverter<List<WeeklyPriority>, String> {
  const WeeklyPriorityListConverter();

  @override
  List<WeeklyPriority> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    return decoded is List
        ? [for (final p in decoded) WeeklyPriority.fromJson(p)]
        : const [];
  }

  @override
  String toSql(List<WeeklyPriority> value) =>
      jsonEncode([for (final p in value) p.toJson()]);
}

/// A week's plan (the server's `weekly_plans` collection): top priorities,
/// focus statement, notes and reflection. Tasks and events are not copied
/// in; the Weekly page reads them by date.
@DataClassName('WeeklyPlanRecord')
class WeeklyPlans extends Table with OwnedRecord {
  /// The week's first day.
  TextColumn get weekStart => text().map(const LocalDateConverter())();

  /// Up to three, as a JSON array.
  TextColumn get topPriorities => text()
      .map(const WeeklyPriorityListConverter())
      .withDefault(const Constant('[]'))();

  TextColumn get focus => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get reflection => text().nullable()();
}
