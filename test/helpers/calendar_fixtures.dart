import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';

/// An event record for domain tests (not saved anywhere).
EventRecord testEvent({
  String id = 'eventaaaaaaaaa1',
  String title = 'Event',
  required LocalDate start,
  LocalDate? end,
  String? startTime,
  String? endTime,
  bool allDay = false,
  String? rule,
  List<LocalDate> exceptions = const [],
  String? timeZone = 'America/Denver',
  String? seriesId,
  LocalDate? originalDate,
}) => EventRecord(
  id: id,
  owner: 'user00000000001',
  deleted: false,
  clientUpdated: DateTime.utc(2026, 12, 4),
  syncState: SyncState.synced,
  title: title,
  startDate: start,
  endDate: end,
  startTime: startTime,
  endTime: endTime,
  allDay: allDay,
  reminderMinutes: const [],
  recurrence: rule,
  exceptionDates: exceptions,
  timeZone: timeZone,
  seriesId: seriesId,
  originalDate: originalDate,
);

/// A task record for domain tests.
TaskRecord testTask({
  String id = 'taskaaaaaaaaaa1',
  String title = 'Task',
  LocalDate? due,
  String? dueTime,
  TaskStatus status = TaskStatus.notStarted,
}) => TaskRecord(
  id: id,
  owner: 'user00000000001',
  deleted: false,
  clientUpdated: DateTime.utc(2026, 12, 4),
  syncState: SyncState.synced,
  title: title,
  dueDate: due,
  dueTime: dueTime,
  priority: TaskPriority.none,
  status: status,
  tags: const [],
  estimatedMinutes: 0,
  sortOrder: 0,
  reminderMinutes: const [],
);
