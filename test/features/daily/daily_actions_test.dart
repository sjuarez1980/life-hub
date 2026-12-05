import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/daily/data/daily_note_repository.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';

import '../../helpers/fake_sync_backend.dart';

final today = LocalDate(2026, 12, 4);
final tomorrow = LocalDate(2026, 12, 5);
final yesterday = LocalDate(2026, 12, 3);

class Device {
  Device(FakeSyncServer server) : db = memoryDatabase() {
    context = TestWriteContext();
    writer = LocalWriter(db, context, clock: TestClock().call);
    tasks = TaskRepository(db, writer, clock: () => DateTime(2026, 12, 4, 9));
    notes = DailyNoteRepository(db, writer);
    service = SyncService(
      db: db,
      backend: FakeSyncBackend(server),
      log: (_) {},
    );
  }

  final AppDatabase db;
  late final TestWriteContext context;
  late final LocalWriter writer;
  late final TaskRepository tasks;
  late final DailyNoteRepository notes;
  late final SyncService service;

  Future<List<TaskRecord>> rows() =>
      (db.select(db.tasks)..orderBy([(t) => OrderingTerm.asc(t.title)])).get();
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late TaskRepository tasks;

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    tasks = device.tasks;
  });

  tearDown(() => device.db.close());

  Future<String> add(
    String title, {
    LocalDate? due,
    String? time,
    LocalDate? focus,
    TaskStatus status = TaskStatus.notStarted,
  }) => tasks.add(
    TasksCompanion(
      title: Value(title),
      dueDate: Value(due),
      dueTime: Value(time),
      focusDate: Value(focus),
      status: Value(status),
    ),
  );

  group('deferring', () {
    test('moves the task to tomorrow and remembers where it started', () async {
      final id = await add('Call the bank', due: today, time: '10:00');
      await tasks.deferToTomorrow(id, from: today);
      final t = (await tasks.find(id))!;
      expect(t.dueDate, tomorrow);
      expect(t.dueTime, '10:00');
      expect(t.rolledFromDate, today);
      expect(await device.rows(), hasLength(1), reason: 'moved, not copied');
    });

    test('deferring again keeps the first day it was put off', () async {
      final id = await add('Clean garage', due: today);
      await tasks.deferToTomorrow(id, from: today);
      await tasks.deferToTomorrow(id, from: tomorrow);
      final t = (await tasks.find(id))!;
      expect(t.dueDate, LocalDate(2026, 12, 6));
      expect(t.rolledFromDate, today);
    });

    test("a task on today's focus stays on the focus, for tomorrow", () async {
      final id = await add('Q4 report', due: yesterday, focus: today);
      await tasks.deferToTomorrow(id, from: today);
      final t = (await tasks.find(id))!;
      expect((t.dueDate, t.focusDate), (tomorrow, tomorrow));
      expect(t.rolledFromDate, yesterday);
    });

    test('an undated task deferred from today gets tomorrow', () async {
      final id = await add('Someday', focus: today);
      await tasks.deferToTomorrow(id, from: today);
      final t = (await tasks.find(id))!;
      expect((t.dueDate, t.rolledFromDate), (tomorrow, today));
    });
  });

  group('moving and time blocking', () {
    test("moving to a date takes it off the old day's focus", () async {
      final id = await add('Mow lawn', due: today, focus: today, time: '17:00');
      await tasks.moveTo(id, LocalDate(2026, 12, 9), leavingFocusOf: today);
      final t = (await tasks.find(id))!;
      expect(t.dueDate, LocalDate(2026, 12, 9));
      expect(t.focusDate, isNull);
      expect(t.dueTime, '17:00');
      expect(t.rolledFromDate, isNull);
    });

    test('scheduling sets the day and time; clearing keeps the day', () async {
      final id = await add('Write report', due: yesterday);
      await tasks.schedule(id, today, '09:30');
      var t = (await tasks.find(id))!;
      expect((t.dueDate, t.dueTime), (today, '09:30'));
      await tasks.unschedule(id);
      t = (await tasks.find(id))!;
      expect((t.dueDate, t.dueTime), (today, null));
      expect(() => tasks.schedule(id, today, '9:30'), throwsArgumentError);
    });
  });

  group('from yesterday', () {
    test('one tap moves a task to today, not a copy', () async {
      final id = await add('Return library books', due: yesterday);
      await tasks.carry(id, today);
      final rows = await device.rows();
      expect(rows, hasLength(1));
      expect(
        (rows.single.dueDate, rows.single.rolledFromDate),
        (today, yesterday),
      );
      // Again: nothing changes.
      await tasks.carry(id, today);
      expect((await tasks.find(id))!.rolledFromDate, yesterday);
    });

    test('the server sees one task, moved', () async {
      final id = await add('Return library books', due: yesterday);
      await device.service.sync();
      await tasks.carry(id, today);
      await device.service.sync();
      expect(server.live('tasks'), hasLength(1));
      expect(server.live('tasks').single['due_date'], '2026-12-04');
      expect(server.live('tasks').single['rolled_from_date'], '2026-12-03');
    });
  });

  group('daily notes', () {
    late DailyNoteRepository notes;

    setUp(() => notes = device.notes);

    test('nothing is saved until something is written', () async {
      expect(await notes.find(today), isNull);
      await notes.addReminder(today, '   ');
      expect(await device.db.select(device.db.dailyNotes).get(), isEmpty);
    });

    test('intention, notes and reminders for tomorrow', () async {
      await notes.setIntention(today, '  Be patient ');
      await notes.setNotes(today, 'Dentist moved to 3');
      await notes.addReminder(today, 'Bring the permission slip');
      await notes.addReminder(today, 'Call Mom');
      await notes.removeReminder(today, 0);
      final n = (await notes.find(today))!;
      expect(
        (n.date, n.intention, n.notes),
        (today, 'Be patient', 'Dentist moved to 3'),
      );
      expect(n.tomorrowReminders, ['Call Mom']);
      expect(await device.db.select(device.db.dailyNotes).get(), hasLength(1));
    });

    test("tomorrow's page reads the reminders from today's record", () async {
      await notes.addReminder(today, 'Call Mom');
      expect(await notes.find(tomorrow), isNull, reason: 'never copied');
      expect((await notes.find(today))!.tomorrowReminders, ['Call Mom']);
    });

    test('two devices writing one day share one record', () async {
      final other = Device(server);
      addTearDown(other.db.close);
      await notes.setIntention(today, 'From the phone');
      await device.service.sync();
      await other.service.sync();
      await other.notes.setNotes(today, 'From the tablet');
      await other.service.sync();
      await device.service.sync();
      expect(server.live('daily_notes'), hasLength(1));
      final n = (await notes.find(today))!;
      expect((n.intention, n.notes), ('From the phone', 'From the tablet'));
      expect(n.id, DailyNoteRepository.idFor(device.context.ownerId, today));
      expect(server.live('daily_notes').single['date'], '2026-12-04');
    });

    test(
      'a device-only planner moving to an account re-keys its notes',
      () async {
        await notes.setIntention(today, 'Kept');
        await const DailyNoteSetup().ownerChanged(
          device.db,
          from: device.context.ownerId,
          to: 'account00000001',
        );
        final row = await device.db.select(device.db.dailyNotes).getSingle();
        expect(row.id, DailyNoteRepository.idFor('account00000001', today));
      },
    );
  });
}
