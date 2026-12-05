import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// A day's own notes (the server's `daily_notes` collection): the day's
/// intention, free notes, and short reminders written for the next day.
/// Tasks and events are not copied in; the Daily page reads them by date.
@DataClassName('DailyNoteRecord')
class DailyNotes extends Table with OwnedRecord {
  TextColumn get date => text().map(const LocalDateConverter())();

  TextColumn get intention => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// Reminders for the next day, as a JSON array of short texts. The next
  /// day's page reads them from this record.
  TextColumn get tomorrowReminders =>
      text().map(const IdListConverter()).withDefault(const Constant('[]'))();
}
