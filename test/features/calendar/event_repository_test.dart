import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/transaction_counter.dart';

/// One device with an event repository, syncing with [server].
class EventDevice {
  EventDevice(FakeSyncServer server, {TestClock? editClock}) : db = memoryDatabase() {
    context = TestWriteContext();
    writer = LocalWriter(db, context, clock: (editClock ?? TestClock()).call);
    repo = EventRepository(db, writer);
    service = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
  }

  final AppDatabase db;
  late final TestWriteContext context;
  late final LocalWriter writer;
  late final EventRepository repo;
  late final SyncService service;

  /// Every row, deleted ones included.
  Future<List<EventRecord>> rows() =>
      (db.select(db.calendarEvents)..orderBy([(e) => OrderingTerm.asc(e.id)])).get();

  Future<List<EventRecord>> live() async => [
    for (final e in await rows())
      if (!e.deleted) e,
  ];

  /// "date title" for each occurrence from [from] to [to].
  Future<List<String>> calendar(LocalDate from, LocalDate to) async => [
    for (final o in OccurrenceService().expand(from: from, to: to, events: await live()))
      '${o.firstDay} ${o.title}',
  ];
}

void main() {
  late FakeSyncServer server;
  late EventDevice device;
  late EventRepository repo;
  final extra = <EventDevice>[];
  LocalDate d(int y, int m, int day) => LocalDate(y, m, day);

  setUp(() {
    server = FakeSyncServer();
    device = EventDevice(server);
    repo = device.repo;
  });

  tearDown(() async {
    await device.db.close();
    for (final e in extra) {
      await e.db.close();
    }
    extra.clear();
  });

  EventDevice another({TestClock? editClock}) {
    final e = EventDevice(server, editClock: editClock);
    extra.add(e);
    return e;
  }

  /// A daily 07:00 "Swim" from 1 December (5 times unless [rule] says).
  Future<EventRecord> swim({String rule = 'RRULE:FREQ=DAILY;COUNT=5', EventRepository? on}) async {
    final r = on ?? repo;
    final id = await r.add(
      CalendarEventsCompanion(
        title: const Value('Swim'),
        startDate: Value(d(2026, 12, 1)),
        startTime: const Value('07:00'),
        endTime: const Value('08:00'),
        recurrence: Value(rule),
      ),
    );
    return (await r.find(id))!;
  }

  CalendarEventsCompanion titled(String title) => CalendarEventsCompanion(title: Value(title));

  group('adding', () {
    test('needs a title and a start date; the title is trimmed', () async {
      expect(
        () => repo.add(CalendarEventsCompanion(startDate: Value(d(2026, 12, 5)))),
        throwsArgumentError,
      );
      expect(
        () => repo.add(
          CalendarEventsCompanion(title: const Value('  '), startDate: Value(d(2026, 12, 5))),
        ),
        throwsArgumentError,
      );
      expect(() => repo.add(titled('No date')), throwsArgumentError);
      final id = await repo.add(
        CalendarEventsCompanion(title: const Value('  Dentist '), startDate: Value(d(2026, 12, 5))),
      );
      final event = (await repo.find(id))!;
      expect((event.title, event.allDay, event.timeZone), ('Dentist', false, null));
      expect(await device.db.outbox.count().getSingle(), 1);
    });

    test('a timed event takes the planner\'s zone unless it has its own', () async {
      final a = await repo.add(
        CalendarEventsCompanion(
          title: const Value('Call'),
          startDate: Value(d(2026, 12, 5)),
          startTime: const Value('09:00'),
        ),
        defaultZone: 'Europe/London',
      );
      final b = await repo.add(
        CalendarEventsCompanion(
          title: const Value('Flight'),
          startDate: Value(d(2026, 12, 5)),
          startTime: const Value('09:00'),
          timeZone: const Value('Asia/Tokyo'),
        ),
        defaultZone: 'Europe/London',
      );
      final c = await repo.add(
        CalendarEventsCompanion(
          title: const Value('Trip'),
          startDate: Value(d(2026, 12, 5)),
          allDay: const Value(true),
        ),
      );
      expect((await repo.find(a))!.timeZone, 'Europe/London');
      expect((await repo.find(b))!.timeZone, 'Asia/Tokyo');
      expect((await repo.find(c))!.timeZone, isNull);
    });

    test('the range query keeps repeating events and ones that overlap', () async {
      await swim(rule: 'RRULE:FREQ=WEEKLY');
      await repo.add(
        CalendarEventsCompanion(title: const Value('Long ago'), startDate: Value(d(2026, 1, 5))),
      );
      await repo.add(
        CalendarEventsCompanion(
          title: const Value('Holiday'),
          startDate: Value(d(2026, 12, 20)),
          endDate: Value(d(2027, 1, 3)),
        ),
      );
      await repo.add(
        CalendarEventsCompanion(title: const Value('Later'), startDate: Value(d(2027, 3, 1))),
      );
      final found = await repo.watchForRange(d(2027, 1, 1), d(2027, 1, 31)).first;
      expect(found.map((e) => e.title), ['Swim', 'Holiday']);
    });
  });

  group('editing one occurrence', () {
    test('only that day changes; the series leaves it out', () async {
      final series = await swim();
      await repo.editOccurrence(
        series,
        d(2026, 12, 3),
        titled('Swim (pool closed?)'),
        EditScope.thisOne,
      );

      expect(await device.calendar(d(2026, 12, 1), d(2026, 12, 5)), [
        '2026-12-01 Swim',
        '2026-12-02 Swim',
        '2026-12-03 Swim (pool closed?)',
        '2026-12-04 Swim',
        '2026-12-05 Swim',
      ]);
      final override = (await repo.find(EventRepository.overrideId(series.id, d(2026, 12, 3))))!;
      expect(
        (override.seriesId, override.originalDate, override.recurrence),
        (series.id, d(2026, 12, 3), null),
      );
      expect(override.startTime, '07:00');
      expect((await repo.find(series.id))!.exceptionDates, [d(2026, 12, 3)]);
    });

    test('changing it again edits the same copy', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 3), titled('First'), EditScope.thisOne);
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 3),
        const CalendarEventsCompanion(startTime: Value('18:00')),
        EditScope.thisOne,
      );
      final live = await device.live();
      expect(live, hasLength(2));
      final override = live.firstWhere((e) => e.seriesId != null);
      expect((override.title, override.startTime), ('First', '18:00'));
    });

    test('moving it to another day keeps its length', () async {
      final id = await repo.add(
        CalendarEventsCompanion(
          title: const Value('Camp'),
          startDate: Value(d(2026, 12, 4)),
          endDate: Value(d(2026, 12, 6)),
          allDay: const Value(true),
          recurrence: const Value('RRULE:FREQ=WEEKLY;COUNT=3'),
        ),
      );
      final series = (await repo.find(id))!;
      await repo.editOccurrence(
        series,
        d(2026, 12, 11),
        CalendarEventsCompanion(startDate: Value(d(2026, 12, 12))),
        EditScope.thisOne,
      );
      final moved = (await repo.find(EventRepository.overrideId(id, d(2026, 12, 11))))!;
      expect((moved.startDate, moved.endDate), (d(2026, 12, 12), d(2026, 12, 14)));
    });

    test('is one database transaction, with nothing nested', () async {
      final counter = TransactionCounter();
      final db = AppDatabase(NativeDatabase.memory().interceptWith(counter));
      addTearDown(db.close);
      final context = TestWriteContext();
      final r = EventRepository(db, LocalWriter(db, context, clock: TestClock().call));
      final series = await swim(on: r);
      counter.begun = 0;
      context.changes = 0;
      await r.editOccurrence(series, d(2026, 12, 2), titled('Changed'), EditScope.thisOne);
      expect(counter.begun, 1);
      expect(context.changes, 1);
    });

    test('two devices changing the same day offline make one copy between them', () async {
      final series = await swim();
      await device.service.sync();
      final other = another();
      await other.service.sync();

      await repo.editOccurrence(series, d(2026, 12, 2), titled('Here'), EditScope.thisOne);
      await other.repo.editOccurrence(
        (await other.repo.find(series.id))!,
        d(2026, 12, 2),
        titled('There'),
        EditScope.thisOne,
      );
      await device.service.sync();
      await other.service.sync();
      await device.service.sync();

      expect(server.live('events'), hasLength(2));
      for (final e in [device, other]) {
        final calendar = await e.calendar(d(2026, 12, 1), d(2026, 12, 5));
        expect(calendar, hasLength(5));
        expect(calendar[1], anyOf('2026-12-02 Here', '2026-12-02 There'));
      }
      expect(
        await device.calendar(d(2026, 12, 1), d(2026, 12, 5)),
        await other.calendar(d(2026, 12, 1), d(2026, 12, 5)),
      );
    });
  });

  group('editing this and following', () {
    test('ends the series the day before and starts a new one there', () async {
      final series = await swim(rule: 'RRULE:FREQ=DAILY');
      await repo.editOccurrence(
        series,
        d(2026, 12, 4),
        titled('Swim (new pool)'),
        EditScope.thisAndFollowing,
      );

      expect(await device.calendar(d(2026, 12, 1), d(2026, 12, 6)), [
        '2026-12-01 Swim',
        '2026-12-02 Swim',
        '2026-12-03 Swim',
        '2026-12-04 Swim (new pool)',
        '2026-12-05 Swim (new pool)',
        '2026-12-06 Swim (new pool)',
      ]);
      final rest = (await repo.find(EventRepository.splitId(series.id, d(2026, 12, 4))))!;
      expect(
        (rest.startDate, rest.recurrence, rest.seriesId),
        (d(2026, 12, 4), 'RRULE:FREQ=DAILY', null),
      );
    });

    test('a counted series shares its count, and exceptions go with their side', () async {
      final series = await swim(rule: 'RRULE:FREQ=DAILY;COUNT=6');
      await repo.deleteOccurrence(series, d(2026, 12, 2), EditScope.thisOne);
      await repo.deleteOccurrence((await repo.find(series.id))!, d(2026, 12, 5), EditScope.thisOne);
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 4),
        titled('Later swim'),
        EditScope.thisAndFollowing,
      );
      expect(await device.calendar(d(2026, 11, 1), d(2027, 1, 31)), [
        '2026-12-01 Swim',
        '2026-12-03 Swim',
        '2026-12-04 Later swim',
        '2026-12-06 Later swim',
      ]);
      final first = (await repo.find(series.id))!;
      final rest = (await repo.find(EventRepository.splitId(series.id, d(2026, 12, 4))))!;
      expect(first.exceptionDates, [d(2026, 12, 2)]);
      expect(rest.exceptionDates, [d(2026, 12, 5)]);
      expect(first.recurrence, contains('COUNT=3'));
      expect(rest.recurrence, contains('COUNT=3'));
    });

    test('changed occurrences after the split follow the new series', () async {
      final series = await swim(rule: 'RRULE:FREQ=DAILY');
      await repo.editOccurrence(series, d(2026, 12, 2), titled('Early change'), EditScope.thisOne);
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 6),
        titled('Late change'),
        EditScope.thisOne,
      );
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 4),
        const CalendarEventsCompanion(startTime: Value('06:00')),
        EditScope.thisAndFollowing,
      );
      final newId = EventRepository.splitId(series.id, d(2026, 12, 4));
      final early = (await repo.find(EventRepository.overrideId(series.id, d(2026, 12, 2))))!;
      final late = (await repo.find(EventRepository.overrideId(series.id, d(2026, 12, 6))))!;
      expect((early.seriesId, late.seriesId), (series.id, newId));
      expect(await device.calendar(d(2026, 12, 1), d(2026, 12, 7)), [
        '2026-12-01 Swim',
        '2026-12-02 Early change',
        '2026-12-03 Swim',
        '2026-12-04 Swim',
        '2026-12-05 Swim',
        '2026-12-06 Late change',
        '2026-12-07 Swim',
      ]);
      // The new part starts at 06:00.
      final rest = (await repo.find(newId))!;
      expect(rest.startTime, '06:00');
    });

    test('from the first occurrence it changes them all', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 1), titled('Laps'), EditScope.thisAndFollowing);
      final live = await device.live();
      expect(live.map((e) => (e.id, e.title)), [(series.id, 'Laps')]);
    });
  });

  group('editing all', () {
    test('changes every occurrence in place', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 3), titled('Laps'), EditScope.all);
      expect((await device.calendar(d(2026, 12, 1), d(2026, 12, 5))).toSet(), {
        for (var i = 1; i <= 5; i++) '2026-12-0$i Laps',
      });
    });

    test('moving one occurrence a day moves the whole series and its exceptions', () async {
      final series = await swim();
      await repo.deleteOccurrence(series, d(2026, 12, 2), EditScope.thisOne);
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 3),
        CalendarEventsCompanion(startDate: Value(d(2026, 12, 4))),
        EditScope.all,
      );
      final moved = (await repo.find(series.id))!;
      expect(moved.startDate, d(2026, 12, 2));
      expect(moved.exceptionDates, [d(2026, 12, 3)]);
      expect(await device.calendar(d(2026, 12, 1), d(2026, 12, 31)), [
        '2026-12-02 Swim',
        '2026-12-04 Swim',
        '2026-12-05 Swim',
        '2026-12-06 Swim',
      ]);
    });

    test('an event that doesn\'t repeat is just edited, whatever the scope', () async {
      final id = await repo.add(
        CalendarEventsCompanion(title: const Value('Once'), startDate: Value(d(2026, 12, 5))),
      );
      await repo.editOccurrence(
        (await repo.find(id))!,
        d(2026, 12, 5),
        titled('Still once'),
        EditScope.thisOne,
      );
      final live = await device.live();
      expect(live.map((e) => e.title), ['Still once']);
    });
  });

  group('deleting', () {
    test('this one: the day is left out and its changed copy goes', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 3), titled('Changed'), EditScope.thisOne);
      await repo.deleteOccurrence((await repo.find(series.id))!, d(2026, 12, 3), EditScope.thisOne);
      expect(await device.calendar(d(2026, 12, 1), d(2026, 12, 5)), [
        '2026-12-01 Swim',
        '2026-12-02 Swim',
        '2026-12-04 Swim',
        '2026-12-05 Swim',
      ]);
      final override = (await device.rows()).firstWhere((e) => e.seriesId != null);
      expect(override.deleted, isTrue);
    });

    test('this and following: the series stops, and later changed copies go', () async {
      final series = await swim(rule: 'RRULE:FREQ=DAILY');
      await repo.editOccurrence(series, d(2026, 12, 2), titled('Kept change'), EditScope.thisOne);
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 8),
        titled('Gone change'),
        EditScope.thisOne,
      );
      await repo.deleteOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 4),
        EditScope.thisAndFollowing,
      );
      expect(await device.calendar(d(2026, 12, 1), d(2026, 12, 31)), [
        '2026-12-01 Swim',
        '2026-12-02 Kept change',
        '2026-12-03 Swim',
      ]);
    });

    test('all (or following from the first): the series and its copies go', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 3), titled('Changed'), EditScope.thisOne);
      await repo.deleteOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 1),
        EditScope.thisAndFollowing,
      );
      expect(await device.live(), isEmpty);

      final again = await swim();
      await repo.deleteOccurrence(again, d(2026, 12, 4), EditScope.all);
      expect(await device.live(), isEmpty);
    });

    test('a day deleted and then changed comes back as the changed copy', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 3), titled('First'), EditScope.thisOne);
      await repo.deleteOccurrence((await repo.find(series.id))!, d(2026, 12, 3), EditScope.thisOne);
      await repo.editOccurrence(
        (await repo.find(series.id))!,
        d(2026, 12, 3),
        titled('Back'),
        EditScope.thisOne,
      );
      // The override is a deleted row until the deletion is sent; put
      // brings it back under the same id.
      expect((await device.calendar(d(2026, 12, 3), d(2026, 12, 3))), ['2026-12-03 Back']);
    });

    test('the series and copies reach the server, and deletions follow', () async {
      final series = await swim();
      await repo.editOccurrence(series, d(2026, 12, 3), titled('Changed'), EditScope.thisOne);
      await device.service.sync();
      expect(server.live('events'), hasLength(2));
      await repo.deleteOccurrence((await repo.find(series.id))!, d(2026, 12, 3), EditScope.all);
      await device.service.sync();
      expect(server.live('events'), isEmpty);
      expect(await device.rows(), isEmpty);
    });
  });
}
