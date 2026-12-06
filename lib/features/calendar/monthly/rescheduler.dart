import 'package:drift/drift.dart' show Value;
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';

/// Moves calendar items to another day (drag and drop).
class Rescheduler {
  Rescheduler({required this.tasks, required this.events});

  final TaskRepository tasks;
  final EventRepository events;

  /// Moves [o] so it starts on [to], keeping its length and times. A
  /// repeating event asks [askScope] which occurrences to move; null from
  /// it cancels. Returns whether anything moved.
  Future<bool> move(
    Occurrence o,
    LocalDate to, {
    required Future<EditScope?> Function() askScope,
  }) async {
    final delta = CalendarLayout.daysBetween(o.firstDay, to);
    if (delta == 0) return false;
    switch (o.kind) {
      case OccurrenceKind.holiday ||
          OccurrenceKind.birthday ||
          OccurrenceKind.maintenance:
        return false;
      case OccurrenceKind.task:
        final due = o.task!.dueDate;
        if (due == null) return false;
        await tasks.edit(
          o.task!.id,
          TasksCompanion(dueDate: Value(due.addDays(delta))),
        );
        return true;
      case OccurrenceKind.event:
        final event = o.event!;
        final start = o.occurrenceDate.addDays(delta);
        if (o.repeating) {
          final scope = await askScope();
          if (scope == null) return false;
          await events.editOccurrence(
            event,
            o.occurrenceDate,
            CalendarEventsCompanion(startDate: Value(start)),
            scope,
          );
        } else {
          await events.edit(
            event.id,
            CalendarEventsCompanion(
              startDate: Value(event.startDate.addDays(delta)),
              endDate: Value(event.endDate?.addDays(delta)),
            ),
          );
        }
        return true;
    }
  }
}
