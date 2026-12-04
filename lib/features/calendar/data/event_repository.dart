import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/domain/event_series.dart';

/// Which occurrences of a repeating event a change applies to.
enum EditScope {
  thisOne('This event'),
  thisAndFollowing('This and following events'),
  all('All events');

  const EditScope(this.label);

  final String label;
}

/// Reads and changes calendar events. Reads come only from the local
/// database; changes go through [LocalWriter], so they sync.
///
/// A repeating event is one record with an RRULE. Changing one occurrence
/// leaves it out of the series (an exception date) and saves the changed
/// copy as its own record pointing back at the series (series_id and
/// original_date). "This and following" ends the series the day before
/// and starts a new one. The ids of those records are worked out from the
/// series and the date, so making the same change on two devices doesn't
/// make two copies.
class EventRepository {
  EventRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  $CalendarEventsTable get _events => _db.calendarEvents;

  // Queries

  Future<EventRecord?> find(String id) => (_db.select(
    _events,
  )..where((e) => e.id.equals(id) & e.deleted.equals(false))).getSingleOrNull();

  /// Events that can have an occurrence from [from] to [to]: repeating
  /// ones that start by then, and single ones that overlap it. Two days
  /// either side allow for time zones moving dates.
  Stream<List<EventRecord>> watchForRange(LocalDate from, LocalDate to) {
    final last = to.addDays(2).toString();
    final first = from.addDays(-2).toString();
    return (_db.select(_events)
          ..where(
            (e) =>
                e.deleted.equals(false) &
                e.startDate.isSmallerOrEqualValue(last) &
                (e.recurrence.isNotNull() & e.recurrence.equals('').not() |
                    e.startDate.isBiggerOrEqualValue(first) |
                    e.endDate.isBiggerOrEqualValue(first)),
          )
          ..orderBy([(e) => OrderingTerm.asc(e.startDate), (e) => OrderingTerm.asc(e.id)]))
        .watch();
  }

  /// Every event, newest first (debug list).
  Stream<List<EventRecord>> watchAll() =>
      (_db.select(_events)
            ..where((e) => e.deleted.equals(false))
            ..orderBy([(e) => OrderingTerm.desc(e.clientUpdated), (e) => OrderingTerm.asc(e.id)]))
          .watch();

  // Changes

  /// Adds an event and returns its id. Needs a title and a start date. A
  /// timed event with no zone gets [defaultZone] (the planner's setting),
  /// so its times keep meaning the same moment if the setting changes.
  Future<String> add(CalendarEventsCompanion event, {String? defaultZone}) {
    final title = event.title;
    if (!title.present || title.value.trim().isEmpty) {
      throw ArgumentError('An event needs a title.');
    }
    if (!event.startDate.present) throw ArgumentError('An event needs a start date.');
    final timed = event.startTime.present && event.startTime.value != null;
    final zone = event.timeZone.present ? event.timeZone.value : null;
    return _writer.insert(
      _events,
      event.copyWith(
        title: Value(title.value.trim()),
        timeZone: Value(zone ?? (timed ? (defaultZone ?? TimeZones.defaultZone) : null)),
      ),
    );
  }

  /// Changes an event that doesn't repeat (or every occurrence of one).
  Future<void> edit(String id, CalendarEventsCompanion changes) =>
      _writer.update(_events, id, changes);

  /// Changes the occurrence of [event] on [date] (its date in the series),
  /// or, by [scope], that one and the ones after it, or all of them.
  /// [changes] are written as for that occurrence: a new start date moves
  /// the occurrence (and, for "following" or "all", the rest with it).
  Future<void> editOccurrence(
    EventRecord event,
    LocalDate date,
    CalendarEventsCompanion changes,
    EditScope scope,
  ) => _writer.transaction(() async {
    if (!_repeats(event)) return edit(event.id, changes);
    switch (scope) {
      case EditScope.thisOne:
        await _editOne(event, date, changes);
      case EditScope.thisAndFollowing:
        if (EventSeries.countBefore(event.recurrence!, event.startDate, date) == 0) {
          await _editAll(event, date, changes);
        } else {
          await _editFollowing(event, date, changes);
        }
      case EditScope.all:
        await _editAll(event, date, changes);
    }
  });

  /// Deletes the occurrence of [event] on [date], or by [scope] that one
  /// and the ones after it, or the whole event.
  Future<void> deleteOccurrence(EventRecord event, LocalDate date, EditScope scope) =>
      _writer.transaction(() async {
        if (!_repeats(event)) return _writer.delete(_events, event.id);
        switch (scope) {
          case EditScope.thisOne:
            await _addException(event, date);
            final override = await find(overrideId(event.id, date));
            if (override != null) await _writer.delete(_events, override.id);
          case EditScope.thisAndFollowing:
            final rule = EventSeries.endBefore(event.recurrence!, event.startDate, date);
            if (rule == null ||
                EventSeries.countBefore(event.recurrence!, event.startDate, date) == 0) {
              await _deleteSeries(event);
              return;
            }
            await _writer.update(
              _events,
              event.id,
              CalendarEventsCompanion(
                recurrence: Value(rule),
                exceptionDates: Value([
                  for (final d in event.exceptionDates)
                    if (d.isBefore(date)) d,
                ]),
              ),
            );
            for (final o in await _overrides(event.id)) {
              if (!o.originalDate!.isBefore(date)) await _writer.delete(_events, o.id);
            }
          case EditScope.all:
            await _deleteSeries(event);
        }
      });

  /// A changed occurrence of [seriesId] on [date].
  static String overrideId(String seriesId, LocalDate date) =>
      derivedId('event-override:$seriesId:$date');

  /// The series that continues [seriesId] from [date] after a split.
  static String splitId(String seriesId, LocalDate date) =>
      derivedId('event-split:$seriesId:$date');

  // Helpers

  static bool _repeats(EventRecord e) => e.recurrence != null && e.recurrence!.trim().isNotEmpty;

  Future<void> _editOne(EventRecord event, LocalDate date, CalendarEventsCompanion changes) async {
    final id = overrideId(event.id, date);
    final existing = await find(id);
    if (existing != null) {
      await edit(id, changes);
    } else {
      final span = _span(event);
      final copy = event.copyWith(
        startDate: date,
        endDate: Value(span == null ? null : date.addDays(span)),
        recurrence: const Value(null),
        exceptionDates: const [],
        seriesId: Value(event.id),
        originalDate: Value(date),
      );
      final copy2 = _apply(copy, changes);
      await _writer.put(_events, id, copy2.toCompanion(false));
    }
    await _addException(event, date);
  }

  Future<void> _editFollowing(
    EventRecord event,
    LocalDate date,
    CalendarEventsCompanion changes,
  ) async {
    final rules = EventSeries.split(event.recurrence!, event.startDate, date);
    final newId = splitId(event.id, date);
    final span = _span(event);
    final rest = event.copyWith(
      startDate: date,
      endDate: Value(span == null ? null : date.addDays(span)),
      recurrence: Value(rules.after),
      exceptionDates: [
        for (final d in event.exceptionDates)
          if (!d.isBefore(date)) d,
      ],
      seriesId: const Value(null),
      originalDate: const Value(null),
    );
    final moved = _shifted(_apply(rest, changes), date, changes);
    await _writer.put(_events, newId, moved.toCompanion(false));
    await _writer.update(
      _events,
      event.id,
      CalendarEventsCompanion(
        recurrence: Value(rules.before),
        exceptionDates: Value([
          for (final d in event.exceptionDates)
            if (d.isBefore(date)) d,
        ]),
      ),
    );
    // Changed occurrences from the split on now belong to the new series.
    for (final o in await _overrides(event.id)) {
      if (!o.originalDate!.isBefore(date)) {
        await edit(o.id, CalendarEventsCompanion(seriesId: Value(newId)));
      }
    }
  }

  Future<void> _editAll(EventRecord event, LocalDate date, CalendarEventsCompanion changes) async {
    final newStart = changes.startDate.present ? changes.startDate.value : null;
    final delta = newStart == null
        ? 0
        : newStart.toUtcMidnight().difference(date.toUtcMidnight()).inDays;
    if (delta == 0) {
      await edit(event.id, changes.copyWith(startDate: const Value.absent()));
      return;
    }
    // Moving the occurrence moves the whole series by the same days.
    final span = _span(event);
    final start = event.startDate.addDays(delta);
    await edit(
      event.id,
      changes.copyWith(
        startDate: Value(start),
        endDate: Value(span == null ? null : start.addDays(span)),
        exceptionDates: Value([for (final d in event.exceptionDates) d.addDays(delta)]),
      ),
    );
    for (final o in await _overrides(event.id)) {
      await edit(
        o.id,
        CalendarEventsCompanion(originalDate: Value(o.originalDate!.addDays(delta))),
      );
    }
  }

  /// [base] with [changes]; a new start date with no new end date keeps
  /// the event's length.
  static EventRecord _apply(EventRecord base, CalendarEventsCompanion changes) {
    final changed = base.copyWithCompanion(changes);
    final span = _span(base);
    if (changes.startDate.present && !changes.endDate.present && span != null) {
      return changed.copyWith(endDate: Value(changed.startDate.addDays(span)));
    }
    return changed;
  }

  /// [record] (a series continuing from [date]) moved when [changes] give
  /// it another start date.
  static EventRecord _shifted(EventRecord record, LocalDate date, CalendarEventsCompanion changes) {
    if (!changes.startDate.present) return record;
    final delta = changes.startDate.value.toUtcMidnight().difference(date.toUtcMidnight()).inDays;
    if (delta == 0) return record;
    return record.copyWith(
      exceptionDates: [for (final d in record.exceptionDates) d.addDays(delta)],
    );
  }

  Future<void> _addException(EventRecord event, LocalDate date) async {
    final current = await find(event.id) ?? event;
    if (current.exceptionDates.contains(date)) return;
    await edit(
      event.id,
      CalendarEventsCompanion(exceptionDates: Value([...current.exceptionDates, date]..sort())),
    );
  }

  Future<void> _deleteSeries(EventRecord event) async {
    for (final o in await _overrides(event.id)) {
      await _writer.delete(_events, o.id);
    }
    await _writer.delete(_events, event.id);
  }

  Future<List<EventRecord>> _overrides(String seriesId) => (_db.select(
    _events,
  )..where((e) => e.seriesId.equals(seriesId) & e.deleted.equals(false))).get();

  /// Days after the start the event lasts, or null for a one-day event.
  static int? _span(EventRecord e) =>
      e.endDate?.toUtcMidnight().difference(e.startDate.toUtcMidnight()).inDays;
}
