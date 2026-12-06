import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/time_zones.dart';

/// Activity seasons and the repeating events their schedules make.
///
/// Each weekly time in a season's schedule is one repeating event, linked
/// back with linked_type "activity". Its id is worked out from the season
/// and the slot ([eventIdFor]), so saving a season again, or on two
/// devices, updates the same events instead of making more. Changing the
/// season rewrites those events (keeping days that were skipped or changed
/// one at a time); removing a time, or the season, deletes its events.
class ActivityRepository {
  ActivityRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  $ActivitiesTable get _activities => _db.activities;
  $CalendarEventsTable get _events => _db.calendarEvents;

  // Queries

  Future<ActivityRecord?> find(String id) => (_db.select(
    _activities,
  )..where((a) => a.id.equals(id) & a.deleted.equals(false))).getSingleOrNull();

  /// One person's seasons, latest first.
  Stream<List<ActivityRecord>> watchForPerson(String personId) =>
      (_db.select(_activities)
            ..where(
              (a) => a.personId.equals(personId) & a.deleted.equals(false),
            )
            ..orderBy([
              (a) => OrderingTerm.desc(a.seasonStart),
              (a) => OrderingTerm.asc(a.name),
              (a) => OrderingTerm.asc(a.id),
            ]))
          .watch();

  Stream<List<ActivityRecord>> watchAll() =>
      (_db.select(_activities)
            ..where((a) => a.deleted.equals(false))
            ..orderBy([
              (a) => OrderingTerm.desc(a.seasonStart),
              (a) => OrderingTerm.asc(a.id),
            ]))
          .watch();

  /// The events made from [activityId]'s schedule (series only, not
  /// single changed days), by start date.
  Future<List<EventRecord>> eventsOf(String activityId) =>
      (_db.select(_events)
            ..where(
              (e) =>
                  e.deleted.equals(false) &
                  e.linkedType.equals(LinkedType.activity.wire) &
                  e.linkedId.equals(activityId) &
                  e.seriesId.isNull(),
            )
            ..orderBy([
              (e) => OrderingTerm.asc(e.startDate),
              (e) => OrderingTerm.asc(e.id),
            ]))
          .get();

  // Changes

  /// Adds a season and makes its events. Needs a name and a season that
  /// doesn't end before it starts. Timed events get [timeZone] (the
  /// planner's setting).
  Future<String> add(ActivitiesCompanion values, {String? timeZone}) =>
      _writer.transaction(() async {
        _check(values);
        final id = await _writer.insert(
          _activities,
          values.copyWith(name: Value(values.name.value.trim())),
        );
        await syncEvents(id, timeZone: timeZone);
        return id;
      });

  /// Changes a season and brings its events in step.
  Future<void> edit(
    String id,
    ActivitiesCompanion changes, {
    String? timeZone,
  }) => _writer.transaction(() async {
    final current = await find(id);
    if (current == null) throw StateError('No activity $id.');
    final merged = current.copyWithCompanion(changes);
    _check(merged.toCompanion(false));
    await _writer.update(
      _activities,
      id,
      changes.name.present
          ? changes.copyWith(name: Value(changes.name.value.trim()))
          : changes,
    );
    await syncEvents(id, timeZone: timeZone);
  });

  /// Deletes a season and every event made from it.
  Future<void> delete(String id) => _writer.transaction(() async {
    for (final e in await _linkedEvents(id)) {
      await _writer.delete(_events, e.id);
    }
    await _writer.delete(_activities, id);
  });

  /// The event a slot of an activity becomes.
  static String eventIdFor(String activityId, String slotId) =>
      derivedId('activity-event:$activityId:$slotId');

  /// A new slot id.
  static String newSlotId() => newLocalId();

  /// Makes or updates the events of [activityId]'s schedule and deletes
  /// events of times no longer in it. Safe to run any number of times.
  Future<void> syncEvents(String activityId, {String? timeZone}) =>
      _writer.transaction(() async {
        final activity = await find(activityId);
        if (activity == null) return;
        final wanted = <String>{};
        var schedule = activity.schedule;
        for (final slot in activity.schedule) {
          final eventId = eventIdFor(activity.id, slot.id);
          final values = eventValues(activity, slot, timeZone: timeZone);
          if (values == null) continue; // No such weekday in the season.
          wanted.add(eventId);
          final existing =
              await (_db.select(_events)..where(
                    (e) => e.id.equals(eventId) & e.deleted.equals(false),
                  ))
                  .getSingleOrNull();
          if (existing == null) {
            await _writer.put(_events, eventId, values);
          } else if (_differs(existing, values)) {
            await _writer.update(
              _events,
              eventId,
              values.copyWith(
                // Days skipped one at a time stay skipped, while in season.
                exceptionDates: Value([
                  for (final d in existing.exceptionDates)
                    if (!d.isBefore(activity.seasonStart) &&
                        !d.isAfter(activity.seasonEnd))
                      d,
                ]),
              ),
            );
          }
          if (slot.eventId != eventId) {
            schedule = [
              for (final s in schedule)
                s.id == slot.id ? s.copyWith(eventId: () => eventId) : s,
            ];
          }
        }
        for (final e in await _linkedEvents(activity.id)) {
          // Changed single days of a kept series stay; anything else that
          // is no longer in the schedule (a removed time, or a series
          // split off by "this and following") goes.
          final keep =
              wanted.contains(e.id) ||
              (e.seriesId != null && wanted.contains(e.seriesId));
          if (!keep) await _writer.delete(_events, e.id);
        }
        if (schedule != activity.schedule) {
          await _writer.update(
            _activities,
            activity.id,
            ActivitiesCompanion(schedule: Value(schedule)),
          );
        }
      });

  /// Every field of the event [slot] of [activity] becomes, or null when
  /// none of its weekdays falls in the season.
  static CalendarEventsCompanion? eventValues(
    ActivityRecord activity,
    ScheduleSlot slot, {
    String? timeZone,
  }) {
    final first = firstDay(activity.seasonStart, activity.seasonEnd, slot.days);
    if (first == null) return null;
    final timed = slot.startTime != null;
    final location = slot.location.trim().isNotEmpty
        ? slot.location.trim()
        : activity.location;
    return CalendarEventsCompanion(
      title: Value(titleFor(activity.name, slot.kind)),
      startDate: Value(first),
      endDate: const Value(null),
      allDay: Value(!timed),
      startTime: Value(slot.startTime),
      endTime: Value(timed ? slot.endTime : null),
      timeZone: Value(timed ? (timeZone ?? TimeZones.defaultZone) : null),
      category: Value(activity.category),
      personId: Value(activity.personId),
      location: Value(location == null || location.isEmpty ? null : location),
      reminderMinutes: Value(activity.reminderMinutes),
      recurrence: Value(ruleFor(slot.days, activity.seasonEnd)),
      exceptionDates: const Value([]),
      linkedType: const Value(LinkedType.activity),
      linkedId: Value(activity.id),
      eventType: Value(slot.kind.eventType),
      seriesId: const Value(null),
      originalDate: const Value(null),
    );
  }

  /// "Baseball practice", "Baseball game"; just "Baseball" for other.
  static String titleFor(String name, SlotKind kind) => kind == SlotKind.other
      ? name.trim()
      : '${name.trim()} ${kind.label.toLowerCase()}';

  /// "RRULE:FREQ=WEEKLY;BYDAY=TU,TH;UNTIL=20270531T000000Z".
  static String ruleFor(List<int> weekdays, LocalDate until) =>
      'RRULE:FREQ=WEEKLY;BYDAY=${[for (final d in weekdays) weekdayCodes[d - 1]].join(',')};'
      'UNTIL=${until.year.toString().padLeft(4, '0')}'
      '${until.month.toString().padLeft(2, '0')}'
      '${until.day.toString().padLeft(2, '0')}T000000Z';

  /// The first day from [start] to [end] on one of [weekdays], or null.
  static LocalDate? firstDay(
    LocalDate start,
    LocalDate end,
    List<int> weekdays,
  ) {
    for (
      var d = start, i = 0;
      i < 7 && !d.isAfter(end);
      d = d.addDays(1), i++
    ) {
      if (weekdays.contains(d.weekday)) return d;
    }
    return null;
  }

  // Helpers

  static void _check(ActivitiesCompanion values) {
    if (!values.name.present || values.name.value.trim().isEmpty) {
      throw ArgumentError('An activity needs a name.');
    }
    if (!values.seasonStart.present || !values.seasonEnd.present) {
      throw ArgumentError('An activity needs a season.');
    }
    if (values.seasonEnd.value.isBefore(values.seasonStart.value)) {
      throw ArgumentError('The season ends before it starts.');
    }
  }

  /// Whether [existing] differs from [values] in anything they set (other
  /// than the skipped days, which are kept).
  static bool _differs(EventRecord existing, CalendarEventsCompanion values) {
    final updated = existing.copyWithCompanion(
      values.copyWith(exceptionDates: Value(existing.exceptionDates)),
    );
    return updated != existing;
  }

  /// Every live event linked to [activityId], changed single days too.
  Future<List<EventRecord>> _linkedEvents(String activityId) =>
      (_db.select(_events)..where(
            (e) =>
                e.deleted.equals(false) &
                e.linkedType.equals(LinkedType.activity.wire) &
                e.linkedId.equals(activityId),
          ))
          .get();
}
