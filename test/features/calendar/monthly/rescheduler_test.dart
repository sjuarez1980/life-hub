import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/rescheduler.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';

import '../../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late TaskRepository tasks;
  late EventRepository events;
  late Rescheduler rescheduler;
  final dec4 = LocalDate(2026, 12, 4);

  setUp(() {
    db = memoryDatabase();
    final writer = LocalWriter(db, TestWriteContext(), clock: TestClock().call);
    tasks = TaskRepository(db, writer);
    events = EventRepository(db, writer);
    rescheduler = Rescheduler(tasks: tasks, events: events);
  });

  tearDown(() => db.close());

  Future<List<Occurrence>> month() async =>
      OccurrenceService(displayZone: 'America/Denver').expand(
        from: LocalDate(2026, 12, 1),
        to: LocalDate(2026, 12, 31),
        events: await db.select(db.calendarEvents).get(),
        tasks: await db.select(db.tasks).get(),
        holidays: true,
      );

  Future<Occurrence> on(LocalDate day, String title) async =>
      (await month()).firstWhere((o) => o.firstDay == day && o.title == title);

  Future<EditScope?> noQuestion() async => fail('should not ask');

  test('a task moves to the new day', () async {
    await tasks.add(
      TasksCompanion(title: const Value('Report'), dueDate: Value(dec4)),
    );
    final moved = await rescheduler.move(
      await on(dec4, 'Report'),
      LocalDate(2026, 12, 9),
      askScope: noQuestion,
    );
    expect(moved, isTrue);
    expect(
      (await db.select(db.tasks).getSingle()).dueDate,
      LocalDate(2026, 12, 9),
    );
  });

  test('a one-off event moves, keeping its length and times', () async {
    await events.add(
      CalendarEventsCompanion(
        title: const Value('Camp'),
        startDate: Value(dec4),
        endDate: Value(LocalDate(2026, 12, 6)),
        startTime: const Value('09:00'),
        endTime: const Value('17:00'),
      ),
      defaultZone: 'America/Denver',
    );
    await rescheduler.move(
      await on(dec4, 'Camp'),
      LocalDate(2026, 12, 11),
      askScope: noQuestion,
    );
    final event = await db.select(db.calendarEvents).getSingle();
    expect(
      (event.startDate, event.endDate, event.startTime, event.endTime),
      (LocalDate(2026, 12, 11), LocalDate(2026, 12, 13), '09:00', '17:00'),
    );
  });

  group('a repeating event', () {
    Future<String> weekly() => events.add(
      CalendarEventsCompanion(
        title: const Value('Choir'),
        startDate: Value(dec4),
        allDay: const Value(true),
        recurrence: const Value('RRULE:FREQ=WEEKLY'),
      ),
    );

    test('asks; "This event" moves only that one', () async {
      final id = await weekly();
      var asked = 0;
      final moved = await rescheduler.move(
        await on(LocalDate(2026, 12, 11), 'Choir'),
        LocalDate(2026, 12, 12),
        askScope: () async {
          asked++;
          return EditScope.thisOne;
        },
      );
      expect((moved, asked), (true, 1));
      final days = [
        for (final o in await month())
          if (o.title == 'Choir') o.firstDay.day,
      ];
      expect(days, [4, 12, 18, 25]);
      final override = await events.find(
        EventRepository.overrideId(id, LocalDate(2026, 12, 11)),
      );
      expect(override?.startDate, LocalDate(2026, 12, 12));
    });

    test('"All events" moves the whole series', () async {
      await weekly();
      await rescheduler.move(
        await on(LocalDate(2026, 12, 11), 'Choir'),
        LocalDate(2026, 12, 13),
        askScope: () async => EditScope.all,
      );
      final days = [
        for (final o in await month())
          if (o.title == 'Choir') o.firstDay.day,
      ];
      expect(days, [6, 13, 20, 27]);
    });

    test('cancelling the question moves nothing', () async {
      await weekly();
      final moved = await rescheduler.move(
        await on(LocalDate(2026, 12, 11), 'Choir'),
        LocalDate(2026, 12, 12),
        askScope: () async => null,
      );
      expect(moved, isFalse);
      expect(
        (await db.select(db.calendarEvents).getSingle()).exceptionDates,
        isEmpty,
      );
      expect(
        await db.outbox.count().getSingle(),
        1,
        reason: 'only the original add',
      );
    });
  });

  test('holidays and drops on the same day do nothing', () async {
    final christmas = await on(LocalDate(2026, 12, 25), 'Christmas Day');
    expect(
      await rescheduler.move(christmas, dec4, askScope: noQuestion),
      isFalse,
    );
    await tasks.add(
      TasksCompanion(title: const Value('Report'), dueDate: Value(dec4)),
    );
    expect(
      await rescheduler.move(
        await on(dec4, 'Report'),
        dec4,
        askScope: noQuestion,
      ),
      isFalse,
    );
  });
}
