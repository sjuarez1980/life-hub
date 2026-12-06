import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/domain/us_holidays.dart';
import 'package:life_hub/features/family/domain/family_logic.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';
import 'package:rrule/rrule.dart';
import 'package:timezone/timezone.dart' as tz;

enum OccurrenceKind { event, task, holiday, birthday, maintenance }

/// One appearance of an event, task, holiday, family birthday or home
/// maintenance due day on the calendar.
class Occurrence {
  const Occurrence({
    required this.kind,
    required this.sourceId,
    required this.title,
    required this.occurrenceDate,
    required this.allDay,
    required this.firstDay,
    required this.lastDay,
    this.start,
    this.end,
    this.repeating = false,
    this.event,
    this.task,
    this.holiday,
    this.member,
    this.maintenance,
  });

  final OccurrenceKind kind;

  /// The event id, task id, holiday key, family member id or maintenance
  /// item id.
  final String sourceId;
  final String title;

  /// Which occurrence of the series this is: its date in the event's own
  /// dates. Edits and exceptions refer to it.
  final LocalDate occurrenceDate;

  final bool allDay;

  /// The first and last calendar day it touches, in the display zone.
  final LocalDate firstDay;
  final LocalDate lastDay;

  /// Start and end in the display zone; null when [allDay].
  final tz.TZDateTime? start;
  final tz.TZDateTime? end;

  /// Part of a repeating event (editing asks which occurrences to change).
  final bool repeating;

  final EventRecord? event;
  final TaskRecord? task;
  final Holiday? holiday;

  /// Whose birthday it is.
  final FamilyMemberRecord? member;

  /// The maintenance item due.
  final MaintenanceItemRecord? maintenance;

  String? get category => event?.category ?? task?.category;

  bool coversDay(LocalDate day) => !day.isBefore(firstDay) && !day.isAfter(lastDay);

  /// Unique within a calendar view.
  String get key => '${kind.name}:$sourceId:$occurrenceDate';

  @override
  String toString() =>
      '$kind "$title" $firstDay'
      '${allDay ? ' all day' : ' ${start!.toIso8601String()}–${end!.toIso8601String()}'}';
}

/// Two timed events that overlap on [day].
typedef Conflict = ({LocalDate day, Occurrence first, Occurrence second});

/// Expands events (repeats, exceptions, multi-day, time zones), dated tasks
/// and holidays into the occurrences that fall in a date range.
///
/// Times are wall-clock in each event's own zone: a 09:00 America/Denver
/// event stays at 09:00 Denver time on both sides of a daylight-saving
/// change. Occurrences are then shown in the display zone (the planner's
/// time zone setting). All-day events and tasks are plain dates and appear
/// on the same dates in every zone.
class OccurrenceService {
  OccurrenceService({String? displayZone}) : _display = TimeZones.location(displayZone);

  final tz.Location _display;

  tz.Location get displayZone => _display;

  /// Occurrences touching any day from [from] to [to] (both included),
  /// sorted by day, all-day first, then by start time and title.
  List<Occurrence> expand({
    required LocalDate from,
    required LocalDate to,
    Iterable<EventRecord> events = const [],
    Iterable<TaskRecord> tasks = const [],
    bool holidays = false,
    Iterable<FamilyMemberRecord> birthdays = const [],
    Iterable<MaintenanceItemRecord> maintenance = const [],
    LocalDate? today,
  }) {
    final out = <Occurrence>[
      for (final event in events)
        if (!event.deleted) ..._expandEvent(event, from, to),
      for (final task in tasks)
        if (_taskInRange(task, from, to)) _taskOccurrence(task),
      if (holidays)
        for (final holiday in UsHolidays.between(from, to)) _holidayOccurrence(holiday),
      for (final member in birthdays)
        if (!member.deleted && member.birthday != null) ...birthdaysOf(member, from, to),
      for (final item in maintenance) ...maintenanceOf(item, from, to, today: today ?? from),
    ];
    return out..sort(_compare);
  }

  /// Occurrences covering [day], in order.
  static List<Occurrence> onDay(List<Occurrence> occurrences, LocalDate day) => [
    for (final o in occurrences)
      if (o.coversDay(day)) o,
  ];

  /// Timed events that overlap in time, per day from [from] to [to]. Events
  /// that only touch (one ends as the other starts) don't conflict.
  static List<Conflict> conflicts(List<Occurrence> occurrences, LocalDate from, LocalDate to) {
    final timed = [
      for (final o in occurrences)
        if (o.kind == OccurrenceKind.event && !o.allDay) o,
    ];
    final found = <Conflict>[];
    for (var day = from; !day.isAfter(to); day = day.addDays(1)) {
      final today = [
        for (final o in timed)
          if (o.coversDay(day)) o,
      ];
      for (var i = 0; i < today.length; i++) {
        for (var j = i + 1; j < today.length; j++) {
          final a = today[i];
          final b = today[j];
          if (a.start!.isBefore(b.end!) && b.start!.isBefore(a.end!)) {
            found.add((day: day, first: a, second: b));
          }
        }
      }
    }
    return found;
  }

  // Events

  Iterable<Occurrence> _expandEvent(EventRecord event, LocalDate from, LocalDate to) sync* {
    final rule = event.recurrence;
    final span = _spanDays(event);
    if (rule == null || rule.trim().isEmpty) {
      final o = _eventOccurrence(event, event.startDate, repeating: false);
      if (_overlaps(o, from, to)) yield o;
      return;
    }
    final RecurrenceRule parsed;
    try {
      parsed = RecurrenceRule.fromString(
        rule.trim().toUpperCase().startsWith('RRULE:') ? rule.trim() : 'RRULE:${rule.trim()}',
      );
    } on Object {
      // An unreadable rule: show the first occurrence only.
      final o = _eventOccurrence(event, event.startDate, repeating: false);
      if (_overlaps(o, from, to)) yield o;
      return;
    }
    final exceptions = event.exceptionDates.toSet();
    // An occurrence can start before [from] and still reach into it, and
    // zones shift dates by up to a day either way.
    final windowStart = from.addDays(-span - 2).toUtcMidnight();
    final windowEnd = to.addDays(2).toUtcMidnight();
    final instances = parsed.getInstances(
      start: event.startDate.toUtcMidnight(),
      after: windowStart.isAfter(event.startDate.toUtcMidnight()) ? windowStart : null,
      includeAfter: true,
    );
    for (final instance in instances) {
      if (instance.isAfter(windowEnd)) break;
      final date = LocalDate.fromDateTime(instance);
      if (exceptions.contains(date)) continue;
      final o = _eventOccurrence(event, date, repeating: true);
      if (_overlaps(o, from, to)) yield o;
    }
  }

  /// Extra days an occurrence covers after its start date (0 for one day).
  static int _spanDays(EventRecord event) {
    final end = event.endDate;
    var days = end == null
        ? 0
        : end.toUtcMidnight().difference(event.startDate.toUtcMidnight()).inDays;
    if (days < 0) days = 0;
    if (!_isAllDay(event) && end == null) {
      final start = _minutes(event.startTime!);
      final finish = event.endTime == null ? null : _minutes(event.endTime!);
      if (finish != null && finish < start) days = 1; // crosses midnight
    }
    return days;
  }

  static bool _isAllDay(EventRecord event) => event.allDay || event.startTime == null;

  Occurrence _eventOccurrence(EventRecord event, LocalDate date, {required bool repeating}) {
    final span = _spanDays(event);
    if (_isAllDay(event)) {
      return Occurrence(
        kind: OccurrenceKind.event,
        sourceId: event.id,
        title: event.title,
        occurrenceDate: date,
        allDay: true,
        firstDay: date,
        lastDay: date.addDays(span),
        repeating: repeating,
        event: event,
      );
    }
    final zone = TimeZones.location(event.timeZone);
    final startMinutes = _minutes(event.startTime!);
    // No end time: one hour.
    final endMinutes = event.endTime == null ? startMinutes + 60 : _minutes(event.endTime!);
    final startLocal = _at(zone, date, startMinutes);
    var endLocal = _at(zone, date.addDays(span), endMinutes);
    if (endLocal.isBefore(startLocal)) endLocal = startLocal;
    final start = tz.TZDateTime.from(startLocal, _display);
    final end = tz.TZDateTime.from(endLocal, _display);
    // The last day it touches: an event ending exactly at midnight doesn't
    // reach the next day.
    final lastInstant = end.isAfter(start) ? end.subtract(const Duration(microseconds: 1)) : end;
    return Occurrence(
      kind: OccurrenceKind.event,
      sourceId: event.id,
      title: event.title,
      occurrenceDate: date,
      allDay: false,
      firstDay: LocalDate.fromDateTime(start),
      lastDay: LocalDate.fromDateTime(lastInstant),
      start: start,
      end: end,
      repeating: repeating,
      event: event,
    );
  }

  /// [date] at [minutes] past midnight, wall-clock in [zone]. A time that
  /// doesn't exist (skipped by a spring-forward change) moves forward.
  static tz.TZDateTime _at(tz.Location zone, LocalDate date, int minutes) =>
      tz.TZDateTime(zone, date.year, date.month, date.day, minutes ~/ 60, minutes % 60);

  static int _minutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  // Tasks and holidays

  static bool _taskInRange(TaskRecord task, LocalDate from, LocalDate to) {
    final due = task.dueDate;
    return !task.deleted &&
        task.status != TaskStatus.archived &&
        due != null &&
        !due.isBefore(from) &&
        !due.isAfter(to);
  }

  /// A task on its due date: all day, or at its time in the display zone
  /// (task times are local wall-clock times).
  Occurrence _taskOccurrence(TaskRecord task) {
    final due = task.dueDate!;
    final time = task.dueTime;
    final at = time == null ? null : _at(_display, due, _minutes(time));
    return Occurrence(
      kind: OccurrenceKind.task,
      sourceId: task.id,
      title: task.title,
      occurrenceDate: due,
      allDay: at == null,
      firstDay: due,
      lastDay: due,
      start: at,
      end: at,
      task: task,
    );
  }

  static Occurrence _holidayOccurrence(Holiday holiday) => Occurrence(
    kind: OccurrenceKind.holiday,
    sourceId: holiday.key,
    title: holiday.name,
    occurrenceDate: holiday.date,
    allDay: true,
    firstDay: holiday.date,
    lastDay: holiday.date,
    holiday: holiday,
  );

  /// [member]'s birthdays from [from] to [to], worked out from the stored
  /// birthday each year (never stored as events). Someone born on
  /// February 29 has theirs on March 1 in other years. Nothing shows
  /// before they were born.
  static List<Occurrence> birthdaysOf(FamilyMemberRecord member, LocalDate from, LocalDate to) {
    final born = member.birthday!;
    return [
      for (var year = from.year; year <= to.year; year++)
        if (FamilyDates.birthdayIn(born, year) case final day
            when !day.isBefore(from) && !day.isAfter(to) && !day.isBefore(born))
          Occurrence(
            kind: OccurrenceKind.birthday,
            sourceId: member.id,
            title: birthdayTitle(member, year),
            occurrenceDate: day,
            allDay: true,
            firstDay: day,
            lastDay: day,
            member: member,
          ),
    ];
  }

  /// "Corbin turns 10" when their age is shown, otherwise "Corbin's
  /// birthday" (and on the day they were born).
  static String birthdayTitle(FamilyMemberRecord member, int year) {
    final age = year - member.birthday!.year;
    return member.showAge && age > 0 ? '${member.name} turns $age' : "${member.name}'s birthday";
  }

  /// [item]'s due days from [from] to [to]: its next due day and the ones
  /// after it on its schedule (worked out, never stored as events).
  static List<Occurrence> maintenanceOf(
    MaintenanceItemRecord item,
    LocalDate from,
    LocalDate to, {
    required LocalDate today,
  }) => [
    for (final day in dueDatesBetween(item, from, to, today: today))
      Occurrence(
        kind: OccurrenceKind.maintenance,
        sourceId: item.id,
        title: item.name,
        occurrenceDate: day,
        allDay: true,
        firstDay: day,
        lastDay: day,
        maintenance: item,
      ),
  ];

  static bool _overlaps(Occurrence o, LocalDate from, LocalDate to) =>
      !o.lastDay.isBefore(from) && !o.firstDay.isAfter(to);

  static int _allDayRank(OccurrenceKind kind) => switch (kind) {
    OccurrenceKind.birthday => 0,
    OccurrenceKind.holiday => 1,
    OccurrenceKind.maintenance => 2,
    OccurrenceKind.task => 3,
    OccurrenceKind.event => 4,
  };

  static int _compare(Occurrence a, Occurrence b) {
    final byDay = a.firstDay.compareTo(b.firstDay);
    if (byDay != 0) return byDay;
    if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
    if (a.allDay) {
      // Birthdays first, then holidays, maintenance, tasks and events.
      final byKind = _allDayRank(a.kind).compareTo(_allDayRank(b.kind));
      if (byKind != 0) return byKind;
    } else {
      final byStart = a.start!.compareTo(b.start!);
      if (byStart != 0) return byStart;
    }
    final byTitle = a.title.compareTo(b.title);
    return byTitle != 0 ? byTitle : a.key.compareTo(b.key);
  }
}
