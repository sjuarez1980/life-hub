import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/family/data/activity_repository.dart';

import '../../helpers/fake_sync_backend.dart';

/// One device of an account.
class Device {
  Device(this.server) : db = memoryDatabase() {
    writer = LocalWriter(db, TestWriteContext(ownerId: 'user00000000001'), clock: TestClock().call);
    activities = ActivityRepository(db, writer);
    events = EventRepository(db, writer);
    service = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
  }

  final FakeSyncServer server;
  final AppDatabase db;
  late final LocalWriter writer;
  late final ActivityRepository activities;
  late final EventRepository events;
  late final SyncService service;

  Future<List<EventRecord>> liveEvents() =>
      (db.select(db.calendarEvents)..where((e) => e.deleted.equals(false))).get();

  /// Every occurrence from March to June 2027.
  Future<List<Occurrence>> occurrences() async => OccurrenceService(displayZone: 'America/Denver')
      .expand(from: LocalDate(2027, 2, 1), to: LocalDate(2027, 6, 30), events: await liveEvents());
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late ActivityRepository activities;

  // Season: Monday 1 March to Monday 31 May 2027.
  final start = LocalDate(2027, 3, 1);
  final end = LocalDate(2027, 5, 31);
  const practice = ScheduleSlot(
    id: 'slot1',
    kind: SlotKind.practice,
    days: [DateTime.tuesday, DateTime.thursday],
    startTime: '17:30',
    endTime: '19:00',
    location: 'Field 3',
  );
  const game = ScheduleSlot(
    id: 'slot2',
    kind: SlotKind.game,
    days: [DateTime.saturday],
    startTime: '09:00',
  );

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    activities = device.activities;
  });

  tearDown(() => device.db.close());

  Future<String> addSeason({List<ScheduleSlot> schedule = const [practice, game]}) =>
      activities.add(
        ActivitiesCompanion(
          name: const Value(' Baseball '),
          personId: const Value('person000000001'),
          seasonStart: Value(start),
          seasonEnd: Value(end),
          schedule: Value(schedule),
          location: const Value('Pine Park'),
          reminderMinutes: const Value([60]),
        ),
        timeZone: 'America/Denver',
      );

  List<LocalDate> datesOf(List<Occurrence> all, String title) => [
    for (final o in all)
      if (o.title == title) o.occurrenceDate,
  ];

  group('a new season', () {
    test('makes one repeating event per weekly time, linked back', () async {
      final id = await addSeason();
      final events = await device.liveEvents();
      expect(events, hasLength(2));
      final p = events.firstWhere((e) => e.eventType == EventType.practice);
      expect(
        (p.title, p.startDate, p.startTime, p.endTime, p.location, p.personId),
        (
          'Baseball practice',
          LocalDate(2027, 3, 2),
          '17:30',
          '19:00',
          'Field 3',
          'person000000001',
        ),
      );
      expect((p.linkedType, p.linkedId, p.timeZone), (LinkedType.activity, id, 'America/Denver'));
      expect(p.reminderMinutes, [60]);
      final g = events.firstWhere((e) => e.eventType == EventType.game);
      expect(
        (g.title, g.location, g.startDate),
        ('Baseball game', 'Pine Park', LocalDate(2027, 3, 6)),
      );
      // The schedule remembers its events.
      final season = (await activities.find(id))!;
      expect(
        [for (final s in season.schedule) s.eventId],
        [ActivityRepository.eventIdFor(id, 'slot1'), ActivityRepository.eventIdFor(id, 'slot2')],
      );
    });

    test('its events fall only on its days, within the season', () async {
      await addSeason();
      final all = await device.occurrences();
      final practices = datesOf(all, 'Baseball practice');
      expect(practices, hasLength(26), reason: '13 weeks of Tuesdays and Thursdays');
      expect(practices.first, LocalDate(2027, 3, 2));
      expect(practices.last, LocalDate(2027, 5, 27));
      expect(
        practices.every((d) => d.weekday == DateTime.tuesday || d.weekday == DateTime.thursday),
        isTrue,
      );
      final games = datesOf(all, 'Baseball game');
      expect(
        (games.first, games.last, games.length),
        (LocalDate(2027, 3, 6), LocalDate(2027, 5, 29), 13),
      );
    });

    test('a season ending on its first matching day still has that day', () async {
      final id = await activities.add(
        ActivitiesCompanion(
          name: const Value('Tryouts'),
          seasonStart: Value(LocalDate(2027, 3, 1)),
          seasonEnd: Value(LocalDate(2027, 3, 2)),
          schedule: const Value([practice]),
        ),
      );
      expect(datesOf(await device.occurrences(), 'Tryouts practice'), [LocalDate(2027, 3, 2)]);
      // A season with none of the days makes no event.
      await activities.edit(id, ActivitiesCompanion(seasonEnd: Value(LocalDate(2027, 3, 1))));
      expect(await device.liveEvents(), isEmpty);
    });

    test('needs a name and a season that does not end before it starts', () async {
      await expectLater(
        activities.add(
          ActivitiesCompanion(
            name: const Value(' '),
            seasonStart: Value(start),
            seasonEnd: Value(end),
          ),
        ),
        throwsArgumentError,
      );
      await expectLater(
        activities.add(
          ActivitiesCompanion(
            name: const Value('Swim'),
            seasonStart: Value(end),
            seasonEnd: Value(start),
          ),
        ),
        throwsArgumentError,
      );
      expect(await device.liveEvents(), isEmpty);
    });
  });

  group('editing a season', () {
    test('updates the same events, never adding copies', () async {
      final id = await addSeason();
      final before = {for (final e in await device.liveEvents()) e.id};
      await activities.edit(
        id,
        const ActivitiesCompanion(name: Value('Softball')),
        timeZone: 'America/Denver',
      );
      await activities.edit(
        id,
        ActivitiesCompanion(seasonEnd: Value(LocalDate(2027, 4, 30))),
        timeZone: 'America/Denver',
      );
      await activities.syncEvents(id, timeZone: 'America/Denver');
      await activities.syncEvents(id, timeZone: 'America/Denver');
      final after = await device.liveEvents();
      expect({for (final e in after) e.id}, before);
      expect(after.map((e) => e.title), containsAll(['Softball practice', 'Softball game']));
      final practices = datesOf(await device.occurrences(), 'Softball practice');
      expect(practices.last, LocalDate(2027, 4, 29));
      expect(practices.toSet(), hasLength(practices.length), reason: 'no day twice');
    });

    test('changing the days and time moves the event', () async {
      final id = await addSeason();
      await activities.edit(
        id,
        const ActivitiesCompanion(
          schedule: Value([
            ScheduleSlot(
              id: 'slot1',
              kind: SlotKind.practice,
              days: [DateTime.monday, DateTime.wednesday],
              startTime: '16:00',
            ),
            game,
          ]),
        ),
        timeZone: 'America/Denver',
      );
      final p = (await device.liveEvents()).firstWhere((e) => e.eventType == EventType.practice);
      expect(
        (p.startDate, p.startTime, p.endTime, p.location),
        (start, '16:00', null, 'Pine Park'),
      );
      final practices = datesOf(await device.occurrences(), 'Baseball practice');
      expect(
        practices.every((d) => d.weekday == DateTime.monday || d.weekday == DateTime.wednesday),
        isTrue,
      );
    });

    test('removing a time deletes its event; adding one makes it', () async {
      final id = await addSeason();
      await activities.edit(id, const ActivitiesCompanion(schedule: Value([practice])));
      expect((await device.liveEvents()).map((e) => e.eventType), [EventType.practice]);
      const recital = ScheduleSlot(
        id: 'slot3',
        kind: SlotKind.performance,
        days: [DateTime.friday],
      );
      await activities.edit(id, const ActivitiesCompanion(schedule: Value([practice, recital])));
      final events = await device.liveEvents();
      expect(events.map((e) => e.eventType).toSet(), {EventType.practice, EventType.performance});
      final r = events.firstWhere((e) => e.eventType == EventType.performance);
      expect((r.allDay, r.title, r.timeZone), (true, 'Baseball performance', null));
    });

    test('a day skipped or changed one at a time stays that way', () async {
      final id = await addSeason();
      var series = (await device.liveEvents()).firstWhere((e) => e.eventType == EventType.practice);
      final skipped = LocalDate(2027, 3, 4);
      final moved = LocalDate(2027, 3, 9);
      await device.events.deleteOccurrence(series, skipped, EditScope.thisOne);
      series = (await device.events.find(series.id))!;
      await device.events.editOccurrence(
        series,
        moved,
        const CalendarEventsCompanion(startTime: Value('18:00')),
        EditScope.thisOne,
      );
      await activities.edit(id, const ActivitiesCompanion(name: Value('Softball')));
      final all = await device.occurrences();
      final days = datesOf(all, 'Softball practice');
      expect(days, isNot(contains(skipped)));
      expect(days, isNot(contains(moved)), reason: 'that day is its own changed event');
      final changed = all.where((o) => o.occurrenceDate == moved && o.event?.seriesId == series.id);
      expect(changed.single.event!.startTime, '18:00');
    });

    test('"this and following" changes are replaced by the season', () async {
      final id = await addSeason(schedule: const [practice]);
      final series = (await device.liveEvents()).single;
      await device.events.editOccurrence(
        series,
        LocalDate(2027, 4, 6),
        const CalendarEventsCompanion(startTime: Value('18:00')),
        EditScope.thisAndFollowing,
      );
      expect(await device.liveEvents(), hasLength(2));
      await activities.syncEvents(id);
      final events = await device.liveEvents();
      expect(events.single.id, series.id);
      final practices = datesOf(await device.occurrences(), 'Baseball practice');
      expect(practices, hasLength(26));
    });
  });

  test('deleting a season deletes its events, changed days too', () async {
    final id = await addSeason();
    final series = (await device.liveEvents()).first;
    await device.events.editOccurrence(
      series,
      series.startDate,
      const CalendarEventsCompanion(title: Value('Picture day')),
      EditScope.thisOne,
    );
    expect(await device.liveEvents(), hasLength(3));
    await activities.delete(id);
    expect(await device.liveEvents(), isEmpty);
    expect(await activities.find(id), isNull);
  });

  test('two devices saving the same season share its events', () async {
    final id = await addSeason();
    await device.service.sync();
    final other = Device(server);
    addTearDown(other.db.close);
    await other.service.sync();
    await other.activities.syncEvents(id, timeZone: 'America/Denver');
    await other.activities.edit(id, const ActivitiesCompanion(notes: Value('Bring water')));
    await other.service.sync();
    await device.service.sync();
    expect(await device.liveEvents(), hasLength(2));
    expect(server.live('events'), hasLength(2));
    final stored = server.live('activities').single;
    expect(stored['schedule'], hasLength(2));
    expect(((stored['schedule'] as List).first as Map)['days'], ['TU', 'TH']);
    expect(server.live('events').first['linked_type'], 'activity');
  });
}
