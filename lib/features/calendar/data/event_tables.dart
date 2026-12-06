import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// What an event can be tied to. [wire] is the stored value.
enum LinkedType {
  task('task'),
  appointment('appointment'),
  bill('bill'),
  meal('meal'),
  workout('workout'),
  memory('memory'),

  /// Made from an activity season's schedule (Step 2.2).
  activity('activity');

  const LinkedType(this.wire);

  final String wire;
}

String _linkedWire(LinkedType t) => t.wire;

const linkedTypeConverter = WireEnumConverter<LinkedType>(LinkedType.values, _linkedWire);

/// What kind of event it is, for the Family Calendar's type filters.
enum EventType {
  school('school', 'School'),
  practice('practice', 'Practice'),
  game('game', 'Game'),
  performance('performance', 'Performance'),
  competition('competition', 'Competition'),
  appointment('appointment', 'Appointment'),
  trip('trip', 'Trip');

  const EventType(this.wire, this.label);

  final String wire;
  final String label;
}

String _eventTypeWire(EventType t) => t.wire;

const eventTypeConverter = WireEnumConverter<EventType>(EventType.values, _eventTypeWire);

/// A list of plain dates stored as a JSON array of "YYYY-MM-DD".
class DateListConverter extends TypeConverter<List<LocalDate>, String> {
  const DateListConverter();

  @override
  List<LocalDate> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    if (decoded is! List) return const [];
    final dates = <LocalDate>[];
    for (final text in decoded) {
      try {
        dates.add(LocalDate.parse(text.toString()));
      } on FormatException {
        // An unreadable date can't match an occurrence; skip it.
      }
    }
    return dates;
  }

  @override
  String toSql(List<LocalDate> value) => jsonEncode([for (final d in value) d.toString()]);
}

/// Calendar events (the server's `events` collection).
///
/// Dates are plain dates and times are wall-clock "HH:MM" in [timeZone].
/// A repeating event is one row with an RRULE; see OccurrenceService.
@DataClassName('EventRecord')
class CalendarEvents extends Table with OwnedRecord {
  @override
  String get tableName => 'events';

  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get startDate => text().map(const LocalDateConverter())();

  /// The last day (inclusive) of an event spanning days; null for one day.
  TextColumn get endDate => text().map(const LocalDateConverter()).nullable()();

  TextColumn get startTime => text().nullable()();
  TextColumn get endTime => text().nullable()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().nullable()();
  TextColumn get personId => text().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// Minutes before the start, such as [10, 60].
  TextColumn get reminderMinutes =>
      text().map(const IntListConverter()).withDefault(const Constant('[]'))();

  TextColumn get recurrence => text().nullable()();

  /// Occurrence dates left out of the repeat.
  TextColumn get exceptionDates =>
      text().map(const DateListConverter()).withDefault(const Constant('[]'))();

  TextColumn get linkedType => text().map(linkedTypeConverter).nullable()();
  TextColumn get linkedId => text().nullable()();

  /// The IANA zone the times are written in, such as "America/Denver".
  /// Null means the planner's time zone setting.
  TextColumn get timeZone => text().nullable()();

  /// For a changed occurrence: the repeating event it belongs to...
  TextColumn get seriesId => text().nullable()();

  /// ...and the occurrence date it replaces.
  TextColumn get originalDate => text().map(const LocalDateConverter()).nullable()();

  /// School, practice, game... (Step 2.2); null for none.
  TextColumn get eventType => text().map(eventTypeConverter).nullable()();
}

/// The planner's settings: one row per owner (see UserSettingsRepository).
@DataClassName('UserSettingsRecord')
class UserSettings extends Table with OwnedRecord {
  /// The IANA zone the calendar shows; null means America/Denver.
  TextColumn get timeZone => text().nullable()();

  BoolColumn get showUsHolidays => boolean().withDefault(const Constant(false))();

  /// "sunday", "monday" or "saturday"; null means Sunday.
  TextColumn get weekStart => text().nullable()();

  /// The hours the Daily schedule shows, as "HH:00" ("24:00" is the end of
  /// the day); null means 06:00 and 22:00.
  TextColumn get dayStart => text().nullable()();
  TextColumn get dayEnd => text().nullable()();

  // Step 1.9. Null or empty text means the default (see PlannerSettings).
  TextColumn get displayName => text().nullable()();

  /// The profile photo's stored file name (a file field; empty for none).
  TextColumn get avatar => text().withDefault(const Constant(''))();
  TextColumn get dateFormat => text().nullable()();
  TextColumn get defaultCalendarView => text().nullable()();

  /// Minutes before, as a JSON array, that new tasks and events start with.
  TextColumn get defaultReminderMinutes =>
      text().map(const IntListConverter()).withDefault(const Constant('[]'))();
  TextColumn get themeMode => text().nullable()();
  TextColumn get fontSize => text().nullable()();
  TextColumn get weatherCity => text().nullable()();
  RealColumn get weatherLat => real().nullable()();
  RealColumn get weatherLon => real().nullable()();

  /// Which reminders are on, as a JSON object of kind → bool.
  TextColumn get notifications => text().withDefault(const Constant('{}'))();

  /// The dashboard's cards and Quick Links (JSON; Step 1.10).
  TextColumn get dashboardLayout => text().withDefault(const Constant('{}'))();
  BoolColumn get privacyMode => boolean().withDefault(const Constant(false))();

  /// The line at the foot of the Dashboard; empty means the default.
  TextColumn get dashboardQuote => text().withDefault(const Constant(''))();

  /// Whether the home inventory shows (it is hidden until turned on).
  BoolColumn get showInventory => boolean().withDefault(const Constant(false))();
}
