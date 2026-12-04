import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/domain/event_series.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';

import '../../helpers/calendar_fixtures.dart';

void main() {
  final denver = OccurrenceService();
  LocalDate d(int y, int m, int day) => LocalDate(y, m, day);

  List<LocalDate> days(List<Occurrence> list) => [for (final o in list) o.firstDay];

  group('range expansion', () {
    test('a weekly event across a month boundary', () {
      final event = testEvent(start: d(2026, 11, 3), startTime: '18:00', rule: 'RRULE:FREQ=WEEKLY');
      final list = denver.expand(from: d(2026, 11, 20), to: d(2026, 12, 10), events: [event]);
      expect(days(list), [d(2026, 11, 24), d(2026, 12, 1), d(2026, 12, 8)]);
      expect(list.every((o) => o.repeating), isTrue);
    });

    test('a daily event over the end of February in a leap-free year', () {
      final event = testEvent(start: d(2027, 2, 26), allDay: true, rule: 'FREQ=DAILY;COUNT=5');
      final list = denver.expand(from: d(2027, 2, 1), to: d(2027, 3, 31), events: [event]);
      expect(days(list), [
        d(2027, 2, 26),
        d(2027, 2, 27),
        d(2027, 2, 28),
        d(2027, 3, 1),
        d(2027, 3, 2),
      ]);
    });

    test('monthly on the 31st skips months without one', () {
      final event = testEvent(
        start: d(2026, 1, 31),
        allDay: true,
        rule: 'RRULE:FREQ=MONTHLY;BYMONTHDAY=31',
      );
      final list = denver.expand(from: d(2026, 1, 1), to: d(2026, 6, 30), events: [event]);
      expect(days(list), [d(2026, 1, 31), d(2026, 3, 31), d(2026, 5, 31)]);
    });

    test('nothing before the start or after UNTIL', () {
      final event = testEvent(
        start: d(2026, 12, 7),
        startTime: '09:00',
        rule: 'RRULE:FREQ=DAILY;UNTIL=20261209T000000Z',
      );
      final list = denver.expand(from: d(2026, 12, 1), to: d(2026, 12, 31), events: [event]);
      expect(days(list), [d(2026, 12, 7), d(2026, 12, 8), d(2026, 12, 9)]);
    });

    test('a one-off event shows only when the range touches it', () {
      final event = testEvent(start: d(2026, 12, 5), startTime: '10:00', endTime: '11:00');
      expect(
        denver.expand(from: d(2026, 12, 5), to: d(2026, 12, 5), events: [event]),
        hasLength(1),
      );
      expect(denver.expand(from: d(2026, 12, 6), to: d(2026, 12, 9), events: [event]), isEmpty);
    });

    test('deleted events and an unreadable rule', () {
      final deleted = testEvent(start: d(2026, 12, 5), allDay: true).copyWith(deleted: true);
      final broken = testEvent(
        id: 'eventbbbbbbbbb2',
        start: d(2026, 12, 5),
        allDay: true,
        rule: 'nonsense',
      );
      final list = denver.expand(
        from: d(2026, 12, 1),
        to: d(2026, 12, 31),
        events: [deleted, broken],
      );
      expect(list.map((o) => (o.sourceId, o.repeating)), [('eventbbbbbbbbb2', false)]);
    });
  });

  group('daylight saving (America/Denver)', () {
    // 2026: clocks go forward on 8 March and back on 1 November.
    final weekly = testEvent(
      start: d(2026, 3, 1),
      startTime: '09:00',
      endTime: '10:00',
      rule: 'RRULE:FREQ=WEEKLY',
    );

    test('March: a 09:00 event stays at 09:00 local while its UTC time moves', () {
      final list = denver.expand(from: d(2026, 3, 1), to: d(2026, 3, 14), events: [weekly]);
      expect(list.map((o) => o.start!.hour), [9, 9]);
      expect(list.map((o) => o.start!.toUtc().hour), [16, 15]);
      expect(list.map((o) => o.end!.difference(o.start!)), everyElement(const Duration(hours: 1)));
    });

    test('November: back to 16:00 UTC after clocks go back', () {
      final list = denver.expand(from: d(2026, 10, 25), to: d(2026, 11, 7), events: [weekly]);
      expect(days(list), [d(2026, 10, 25), d(2026, 11, 1)]);
      expect(list.map((o) => o.start!.hour), [9, 9]);
      expect(list.map((o) => o.start!.toUtc().hour), [15, 16]);
    });

    test('an event over the November change lasts an hour longer in real time', () {
      final night = testEvent(start: d(2026, 10, 31), startTime: '23:00', endTime: '07:00');
      final o = denver.expand(from: d(2026, 10, 31), to: d(2026, 11, 1), events: [night]).single;
      expect(o.end!.difference(o.start!), const Duration(hours: 9));
      expect((o.firstDay, o.lastDay), (d(2026, 10, 31), d(2026, 11, 1)));
    });

    test('a time skipped in March moves forward instead of failing', () {
      final skipped = testEvent(start: d(2026, 3, 8), startTime: '02:30', endTime: '03:30');
      final o = denver.expand(from: d(2026, 3, 8), to: d(2026, 3, 8), events: [skipped]).single;
      expect(o.start!.hour, 3);
    });

    test('shown in another zone, the same moment moves with the zones\' rules', () {
      // New York changes on the same dates, so the gap stays two hours.
      final newYork = OccurrenceService(displayZone: 'America/New_York');
      final list = newYork.expand(from: d(2026, 3, 1), to: d(2026, 3, 14), events: [weekly]);
      expect(list.map((o) => o.start!.hour), [11, 11]);
      // London changes later (29 March), so 8–28 March is one hour closer.
      final london = OccurrenceService(displayZone: 'Europe/London');
      final inLondon = london.expand(from: d(2026, 3, 1), to: d(2026, 3, 14), events: [weekly]);
      expect(inLondon.map((o) => o.start!.hour), [16, 15]);
    });

    test('an evening event can land on the next day in a zone further east', () {
      final evening = testEvent(start: d(2026, 12, 5), startTime: '20:00', endTime: '21:00');
      final tokyo = OccurrenceService(displayZone: 'Asia/Tokyo');
      final o = tokyo.expand(from: d(2026, 12, 6), to: d(2026, 12, 6), events: [evening]).single;
      expect((o.firstDay, o.occurrenceDate, o.start!.hour), (d(2026, 12, 6), d(2026, 12, 5), 12));
    });

    test('unknown or missing zones mean America/Denver', () {
      expect(TimeZones.location(null).name, 'America/Denver');
      expect(TimeZones.location('Mars/Base').name, 'America/Denver');
      expect(OccurrenceService(displayZone: 'Nowhere').displayZone.name, 'America/Denver');
      final noZone = testEvent(start: d(2026, 12, 5), startTime: '09:00', timeZone: null);
      expect(
        denver
            .expand(from: d(2026, 12, 5), to: d(2026, 12, 5), events: [noZone])
            .single
            .start!
            .hour,
        9,
      );
    });
  });

  group('exceptions', () {
    test('left-out dates are skipped and the rest stay', () {
      final event = testEvent(
        start: d(2026, 12, 1),
        startTime: '07:00',
        rule: 'RRULE:FREQ=DAILY;COUNT=5',
        exceptions: [d(2026, 12, 2), d(2026, 12, 4)],
      );
      final list = denver.expand(from: d(2026, 11, 1), to: d(2026, 12, 31), events: [event]);
      expect(days(list), [d(2026, 12, 1), d(2026, 12, 3), d(2026, 12, 5)]);
    });

    test('a changed occurrence replaces the one it was cut from', () {
      final series = testEvent(
        title: 'Swim',
        start: d(2026, 12, 1),
        startTime: '07:00',
        rule: 'RRULE:FREQ=DAILY;COUNT=3',
        exceptions: [d(2026, 12, 2)],
      );
      final moved = testEvent(
        id: 'eventbbbbbbbbb2',
        title: 'Swim (late)',
        start: d(2026, 12, 2),
        startTime: '18:00',
        seriesId: series.id,
        originalDate: d(2026, 12, 2),
      );
      final list = denver.expand(from: d(2026, 12, 1), to: d(2026, 12, 3), events: [series, moved]);
      expect(list.map((o) => '${o.firstDay} ${o.title}'), [
        '2026-12-01 Swim',
        '2026-12-02 Swim (late)',
        '2026-12-03 Swim',
      ]);
    });
  });

  group('all-day and multi-day events', () {
    test('a three-day event covers each day and shows in ranges that touch it', () {
      final trip = testEvent(start: d(2026, 11, 30), end: d(2026, 12, 2), allDay: true);
      final o = denver.expand(from: d(2026, 12, 2), to: d(2026, 12, 9), events: [trip]).single;
      expect((o.firstDay, o.lastDay, o.allDay), (d(2026, 11, 30), d(2026, 12, 2), true));
      expect(
        [for (var i = 0; i < 4; i++) o.coversDay(d(2026, 11, 29).addDays(i))],
        [false, true, true, true],
      );
      expect(denver.expand(from: d(2026, 12, 3), to: d(2026, 12, 9), events: [trip]), isEmpty);
    });

    test('all-day dates are the same in every zone', () {
      final day = testEvent(start: d(2026, 12, 25), allDay: true);
      for (final zone in ['America/Denver', 'Asia/Tokyo', 'Pacific/Honolulu']) {
        final o = OccurrenceService(displayZone: zone)
            .expand(from: d(2026, 12, 1), to: d(2026, 12, 31), events: [day])
            .single;
        expect((o.firstDay, o.lastDay), (d(2026, 12, 25), d(2026, 12, 25)), reason: zone);
      }
    });

    test('a repeating weekend trip reaching into the range from before it', () {
      final weekend = testEvent(
        start: d(2026, 11, 27),
        end: d(2026, 11, 29),
        allDay: true,
        rule: 'RRULE:FREQ=WEEKLY',
      );
      final list = denver.expand(from: d(2026, 11, 29), to: d(2026, 12, 5), events: [weekend]);
      expect(list.map((o) => (o.firstDay, o.lastDay)), [
        (d(2026, 11, 27), d(2026, 11, 29)),
        (d(2026, 12, 4), d(2026, 12, 6)),
      ]);
    });

    test('no start time means all day; no end time means an hour', () {
      final noTime = testEvent(start: d(2026, 12, 5));
      expect(
        denver.expand(from: d(2026, 12, 5), to: d(2026, 12, 5), events: [noTime]).single.allDay,
        isTrue,
      );
      final noEnd = testEvent(start: d(2026, 12, 5), startTime: '09:15');
      final o = denver.expand(from: d(2026, 12, 5), to: d(2026, 12, 5), events: [noEnd]).single;
      expect(o.end!.difference(o.start!), const Duration(hours: 1));
    });

    test('ending at midnight does not reach the next day', () {
      final late = testEvent(start: d(2026, 12, 5), startTime: '22:00', endTime: '00:00');
      final o = denver.expand(from: d(2026, 12, 1), to: d(2026, 12, 31), events: [late]).single;
      expect((o.firstDay, o.lastDay), (d(2026, 12, 5), d(2026, 12, 5)));
    });
  });

  group('tasks and holidays', () {
    test('dated tasks appear on their day; archived and undated ones do not', () {
      final tasks = [
        testTask(id: 'taskaaaaaaaaaa1', title: 'Call', due: d(2026, 12, 5), dueTime: '08:30'),
        testTask(id: 'taskbbbbbbbbbb2', title: 'Shop', due: d(2026, 12, 5)),
        testTask(
          id: 'taskcccccccccc3',
          title: 'Old',
          due: d(2026, 12, 5),
          status: TaskStatus.archived,
        ),
        testTask(id: 'taskdddddddddd4', title: 'Someday'),
      ];
      final list = denver.expand(from: d(2026, 12, 5), to: d(2026, 12, 5), tasks: tasks);
      expect(list.map((o) => (o.title, o.allDay)), [('Shop', true), ('Call', false)]);
      expect(list.last.start!.hour, 8);
    });

    test('holidays only when asked for, before events on the same day', () {
      final party = testEvent(start: d(2026, 12, 25), allDay: true, title: 'Party');
      final off = denver.expand(from: d(2026, 12, 25), to: d(2026, 12, 25), events: [party]);
      expect(off.map((o) => o.title), ['Party']);
      final on = denver.expand(
        from: d(2026, 12, 25),
        to: d(2026, 12, 25),
        events: [party],
        holidays: true,
      );
      expect(on.map((o) => o.title), ['Christmas Day', 'Party']);
      expect(on.first.kind, OccurrenceKind.holiday);
    });

    test('one day: all-day items first, then by start time', () {
      final events = [
        testEvent(id: 'eventaaaaaaaaa1', title: 'Late', start: d(2026, 12, 5), startTime: '15:00'),
        testEvent(id: 'eventbbbbbbbbb2', title: 'Early', start: d(2026, 12, 5), startTime: '08:00'),
        testEvent(id: 'eventccccccccc3', title: 'All day', start: d(2026, 12, 5), allDay: true),
      ];
      final list = denver.expand(from: d(2026, 12, 4), to: d(2026, 12, 6), events: events);
      expect(OccurrenceService.onDay(list, d(2026, 12, 5)).map((o) => o.title), [
        'All day',
        'Early',
        'Late',
      ]);
    });
  });

  group('conflicts', () {
    List<Conflict> conflictsOf(List<dynamic> events, {LocalDate? from, LocalDate? to}) {
      final f = from ?? d(2026, 12, 5);
      final t = to ?? d(2026, 12, 5);
      return OccurrenceService.conflicts(
        denver.expand(from: f, to: t, events: events.cast()),
        f,
        t,
      );
    }

    test('overlapping timed events on the same day', () {
      final found = conflictsOf([
        testEvent(
          id: 'eventaaaaaaaaa1',
          title: 'Dentist',
          start: d(2026, 12, 5),
          startTime: '09:00',
          endTime: '10:00',
        ),
        testEvent(
          id: 'eventbbbbbbbbb2',
          title: 'Soccer',
          start: d(2026, 12, 5),
          startTime: '09:30',
          endTime: '11:00',
        ),
      ]);
      expect(found.map((c) => (c.day, c.first.title, c.second.title)), [
        (d(2026, 12, 5), 'Dentist', 'Soccer'),
      ]);
    });

    test('back-to-back events, all-day events and tasks do not conflict', () {
      final found = conflictsOf([
        testEvent(
          id: 'eventaaaaaaaaa1',
          start: d(2026, 12, 5),
          startTime: '09:00',
          endTime: '10:00',
        ),
        testEvent(
          id: 'eventbbbbbbbbb2',
          start: d(2026, 12, 5),
          startTime: '10:00',
          endTime: '11:00',
        ),
        testEvent(id: 'eventccccccccc3', start: d(2026, 12, 5), allDay: true),
      ]);
      expect(found, isEmpty);
    });

    test('three overlapping events make three pairs; other days are separate', () {
      final found = conflictsOf([
        testEvent(
          id: 'eventaaaaaaaaa1',
          title: 'A',
          start: d(2026, 12, 5),
          startTime: '09:00',
          endTime: '12:00',
        ),
        testEvent(
          id: 'eventbbbbbbbbb2',
          title: 'B',
          start: d(2026, 12, 5),
          startTime: '10:00',
          endTime: '11:00',
        ),
        testEvent(
          id: 'eventccccccccc3',
          title: 'C',
          start: d(2026, 12, 5),
          startTime: '10:30',
          endTime: '13:00',
        ),
        testEvent(
          id: 'eventddddddddd4',
          title: 'D',
          start: d(2026, 12, 6),
          startTime: '10:30',
          endTime: '13:00',
        ),
      ], to: d(2026, 12, 6));
      expect(found.map((c) => '${c.first.title}${c.second.title}'), ['AB', 'AC', 'BC']);
    });

    test('a repeating event that runs into a one-off on one of its days', () {
      final found = conflictsOf(
        [
          testEvent(
            id: 'eventaaaaaaaaa1',
            title: 'Standup',
            start: d(2026, 12, 1),
            startTime: '09:00',
            endTime: '09:15',
            rule: 'RRULE:FREQ=DAILY',
          ),
          testEvent(
            id: 'eventbbbbbbbbb2',
            title: 'Doctor',
            start: d(2026, 12, 3),
            startTime: '09:10',
            endTime: '10:00',
          ),
        ],
        from: d(2026, 12, 1),
        to: d(2026, 12, 7),
      );
      expect(found.map((c) => c.day), [d(2026, 12, 3)]);
    });
  });

  group('splitting a series ("this and following")', () {
    test('an open-ended rule: the first part ends the day before', () {
      final split = EventSeries.split('RRULE:FREQ=WEEKLY', d(2026, 12, 1), d(2026, 12, 15));
      expect(split.before, contains('UNTIL=20261214'));
      expect(split.after, 'RRULE:FREQ=WEEKLY');
      final before = testEvent(start: d(2026, 12, 1), allDay: true, rule: split.before);
      final after = testEvent(
        id: 'eventbbbbbbbbb2',
        start: d(2026, 12, 15),
        allDay: true,
        rule: split.after,
      );
      final list = denver.expand(
        from: d(2026, 12, 1),
        to: d(2026, 12, 31),
        events: [before, after],
      );
      expect(list.map((o) => (o.firstDay, o.sourceId)), [
        (d(2026, 12, 1), before.id),
        (d(2026, 12, 8), before.id),
        (d(2026, 12, 15), after.id),
        (d(2026, 12, 22), after.id),
        (d(2026, 12, 29), after.id),
      ]);
    });

    test('a rule with COUNT shares the count', () {
      const rule = 'RRULE:FREQ=DAILY;COUNT=10';
      expect(EventSeries.countBefore(rule, d(2026, 12, 1), d(2026, 12, 4)), 3);
      final split = EventSeries.split(rule, d(2026, 12, 1), d(2026, 12, 4));
      expect(split.before, contains('COUNT=3'));
      expect(split.after, contains('COUNT=7'));
    });

    test('occursOn knows the series\' dates', () {
      const rule = 'RRULE:FREQ=WEEKLY;BYDAY=TU,TH';
      expect(EventSeries.occursOn(rule, d(2026, 12, 1), d(2026, 12, 3)), isTrue);
      expect(EventSeries.occursOn(rule, d(2026, 12, 1), d(2026, 12, 4)), isFalse);
      expect(EventSeries.occursOn(rule, d(2026, 12, 1), d(2026, 11, 26)), isFalse);
    });

    test('splitting at the start is refused (that is "all")', () {
      expect(
        () => EventSeries.split('RRULE:FREQ=DAILY', d(2026, 12, 1), d(2026, 12, 1)),
        throwsArgumentError,
      );
      expect(EventSeries.endBefore('RRULE:FREQ=DAILY', d(2026, 12, 1), d(2026, 12, 1)), isNull);
    });
  });
}
