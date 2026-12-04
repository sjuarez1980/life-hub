import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';
import 'package:life_hub/features/tasks/domain/recurrence.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/transaction_counter.dart';

/// Friday 4 December 2026, midday on this device.
DateTime fixedNow() => DateTime(2026, 12, 4, 12);

final today = LocalDate(2026, 12, 4);

/// One device with a task repository, syncing with [server].
class TaskDevice {
  TaskDevice(FakeSyncServer server, {DateTime Function()? clock, TestClock? editClock})
    : db = memoryDatabase() {
    final testClock = editClock ?? TestClock();
    backend = FakeSyncBackend(server);
    writer = LocalWriter(db, TestWriteContext(), clock: testClock.call);
    repo = TaskRepository(db, writer, clock: clock ?? fixedNow);
    service = SyncService(db: db, backend: backend, log: (_) {});
  }

  final AppDatabase db;
  late final FakeSyncBackend backend;
  late final LocalWriter writer;
  late final TaskRepository repo;
  late final SyncService service;

  Future<List<TaskRecord>> allRows() =>
      (db.select(db.tasks)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
}

void main() {
  late FakeSyncServer server;
  late TaskDevice device;
  late TaskRepository repo;
  final extra = <TaskDevice>[];

  setUp(() {
    server = FakeSyncServer();
    device = TaskDevice(server);
    repo = device.repo;
  });

  tearDown(() async {
    await device.db.close();
    for (final d in extra) {
      await d.db.close();
    }
    extra.clear();
  });

  TaskDevice another({TestClock? editClock}) {
    final d = TaskDevice(server, editClock: editClock);
    extra.add(d);
    return d;
  }

  Future<String> add(
    String title, {
    LocalDate? due,
    String? time,
    TaskStatus status = TaskStatus.notStarted,
    LocalDate? focus,
    double sort = 0,
    String? section,
    String? project,
    String? person,
    String? recurrence,
    TaskRepository? on,
  }) => (on ?? repo).add(
    TasksCompanion(
      title: Value(title),
      dueDate: Value(due),
      dueTime: Value(time),
      status: Value(status),
      focusDate: Value(focus),
      sortOrder: Value(sort),
      section: Value(section),
      projectId: Value(project),
      personId: Value(person),
      recurrence: Value(recurrence),
    ),
  );

  Future<List<String>> titles(Stream<List<TaskRecord>> query) async =>
      (await query.first).map((t) => t.title).toList();

  group('adding', () {
    test('a quick task needs only a title; the rest has defaults', () async {
      final id = await repo.add(const TasksCompanion(title: Value('  Call mom  ')));
      final task = (await repo.find(id))!;
      expect(task.title, 'Call mom');
      expect(task.priority, TaskPriority.none);
      expect(task.status, TaskStatus.notStarted);
      expect(task.tags, isEmpty);
      expect(task.dueDate, isNull);
      expect(task.estimatedMinutes, 0);
      expect(task.syncState, SyncState.pending);
      expect(await device.db.outbox.count().getSingle(), 1);
    });

    test('a blank title is refused', () async {
      expect(() => repo.add(const TasksCompanion(title: Value('  '))), throwsArgumentError);
      expect(() => repo.add(const TasksCompanion()), throwsArgumentError);
    });

    test('dates, tags and priority are kept as given', () async {
      final id = await repo.add(
        TasksCompanion(
          title: const Value('Dentist'),
          dueDate: Value(LocalDate(2026, 12, 10)),
          dueTime: const Value('09:30'),
          priority: const Value(TaskPriority.high),
          tags: const Value(['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2']),
        ),
      );
      final task = (await repo.find(id))!;
      expect(task.dueDate, LocalDate(2026, 12, 10));
      expect(task.dueTime, '09:30');
      expect(task.priority, TaskPriority.high);
      expect(task.tags, ['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2']);
      final raw = await device.db
          .customSelect('SELECT due_date, priority, status, tags FROM tasks')
          .getSingle();
      expect(raw.data, {
        'due_date': '2026-12-10',
        'priority': 'high',
        'status': 'not_started',
        'tags': '["tagaaaaaaaaaaa1","tagbbbbbbbbbbb2"]',
      });
    });
  });

  group('queries', () {
    test('due on a date: timed tasks first, completed kept, archived and deleted left out',
        () async {
      await add('Untimed', due: today);
      await add('At nine', due: today, time: '09:00');
      await add('At eight', due: today, time: '08:00');
      await add('Done', due: today, status: TaskStatus.completed);
      await add('Archived', due: today, status: TaskStatus.archived);
      await add('Tomorrow', due: today.addDays(1));
      await add('No date');
      final deleted = await add('Deleted', due: today);
      await repo.delete(deleted);

      expect(await titles(repo.watchDueOn(today)), ['At eight', 'At nine', 'Done', 'Untimed']);
    });

    test('due in a range, both ends included, in date order', () async {
      await add('Before', due: LocalDate(2026, 11, 30));
      await add('First day', due: LocalDate(2026, 12, 1));
      await add('Middle', due: LocalDate(2026, 12, 4));
      await add('Last day', due: LocalDate(2026, 12, 7));
      await add('After', due: LocalDate(2026, 12, 8));
      await add('Archived', due: LocalDate(2026, 12, 4), status: TaskStatus.archived);

      expect(
        await titles(repo.watchDueBetween(LocalDate(2026, 12, 1), LocalDate(2026, 12, 7))),
        ['First day', 'Middle', 'Last day'],
      );
    });

    test('a range across a month and year end', () async {
      await add('New year', due: LocalDate(2027, 1, 1));
      await add('Old year', due: LocalDate(2026, 12, 31));
      expect(
        await titles(repo.watchDueBetween(LocalDate(2026, 12, 28), LocalDate(2027, 1, 3))),
        ['Old year', 'New year'],
      );
    });

    test('overdue: open tasks due before today, oldest first', () async {
      await add('Last week', due: today.addDays(-7));
      await add('Yesterday', due: today.addDays(-1), status: TaskStatus.inProgress);
      await add('Today', due: today);
      await add('Done late', due: today.addDays(-2), status: TaskStatus.completed);
      await add('Put off', due: today.addDays(-2), status: TaskStatus.postponed);
      await add('Archived', due: today.addDays(-2), status: TaskStatus.archived);
      await add('No date');

      expect(await titles(repo.watchOverdue(today)), ['Last week', 'Yesterday']);
    });

    test("today's focus, in the order arranged", () async {
      await add('Second', focus: today, sort: 2);
      await add('First', focus: today, sort: 1);
      await add('Done', focus: today, sort: 3, status: TaskStatus.completed);
      await add('Tomorrow', focus: today.addDays(1));
      await add('Archived', focus: today, status: TaskStatus.archived);
      await add('Not chosen', due: today);

      expect(await titles(repo.watchFocus(today)), ['First', 'Second', 'Done']);
    });

    test('putting a task on and off the focus list', () async {
      final id = await add('Pick me', due: today);
      await repo.setFocus(id, today);
      expect(await titles(repo.watchFocus(today)), ['Pick me']);
      await repo.setFocus(id, null);
      expect(await titles(repo.watchFocus(today)), isEmpty);
    });

    test('by section', () async {
      await add('Report', section: 'work', sort: 1);
      await add('Laundry', section: 'home');
      await add('Email', section: 'work', sort: 0);
      await add('Old', section: 'work', status: TaskStatus.archived);

      expect(await titles(repo.watchBySection('work')), ['Email', 'Report']);
      expect(await titles(repo.watchBySection('family')), isEmpty);
    });

    test('by project and by person', () async {
      await add('Paint', project: 'projectaaaaaaa1');
      await add('Tiles', project: 'projectaaaaaaa1', person: 'personaaaaaaaa1');
      await add('Other', project: 'projectbbbbbbb2');
      await add('Call Ana', person: 'personaaaaaaaa1');

      expect(await titles(repo.watchByProject('projectaaaaaaa1')), ['Paint', 'Tiles']);
      expect(await titles(repo.watchByPerson('personaaaaaaaa1')), ['Call Ana', 'Tiles']);
    });

    test('queries update as tasks change', () async {
      final seen = <List<String>>[];
      final listening = repo
          .watchDueOn(today)
          .listen((l) => seen.add(l.map((t) => t.title).toList()));
      addTearDown(listening.cancel);
      await pumpEventQueue();
      final id = await add('Water plants', due: today);
      await pumpEventQueue();
      await repo.edit(id, const TasksCompanion(title: Value('Water the plants')));
      await pumpEventQueue();
      await repo.delete(id);
      await pumpEventQueue();

      expect(seen, [
        <String>[],
        ['Water plants'],
        ['Water the plants'],
        <String>[],
      ]);
    });
  });

  group('status', () {
    test('completing records when; reopening clears it', () async {
      final id = await add('Once', due: today);
      expect(await repo.complete(id), isNull, reason: 'no repeat, no next task');
      var task = (await repo.find(id))!;
      expect(task.status, TaskStatus.completed);
      expect(task.completedAt, fixedNow().toUtc());
      expect(task.completedAt!.isUtc, isTrue);

      await repo.reopen(id);
      task = (await repo.find(id))!;
      expect(task.status, TaskStatus.notStarted);
      expect(task.completedAt, isNull);
    });

    test('other statuses', () async {
      final id = await add('Thing');
      await repo.setStatus(id, TaskStatus.postponed);
      expect((await repo.find(id))!.status, TaskStatus.postponed);
      await repo.setStatus(id, TaskStatus.completed);
      expect((await repo.find(id))!.completedAt, isNotNull);
    });
  });

  group('repeating tasks', () {
    test('completing one makes the next, with the same details', () async {
      final id = await repo.add(
        TasksCompanion(
          title: const Value('Gym'),
          notes: const Value('Leg day'),
          dueDate: Value(today),
          dueTime: const Value('07:00'),
          priority: const Value(TaskPriority.medium),
          category: const Value('categoryaaaaaa1'),
          tags: const Value(['tagaaaaaaaaaaa1']),
          recurrence: Value(Recurrence.weekly({DateTime.monday, DateTime.friday})),
          section: const Value('personal'),
          estimatedMinutes: const Value(45),
          focusDate: Value(today),
        ),
      );

      final nextId = await repo.complete(id);

      expect(nextId, TaskRepository.nextOccurrenceId(id));
      final next = (await repo.find(nextId!))!;
      expect(next.dueDate, LocalDate(2026, 12, 7), reason: 'the following Monday');
      expect(next.title, 'Gym');
      expect(next.notes, 'Leg day');
      expect(next.dueTime, '07:00');
      expect(next.priority, TaskPriority.medium);
      expect(next.category, 'categoryaaaaaa1');
      expect(next.tags, ['tagaaaaaaaaaaa1']);
      expect(next.recurrence, 'RRULE:FREQ=WEEKLY;BYDAY=MO,FR');
      expect(next.section, 'personal');
      expect(next.estimatedMinutes, 45);
      expect(next.status, TaskStatus.notStarted);
      expect(next.completedAt, isNull);
      expect(next.focusDate, isNull, reason: 'focus is chosen day by day');
      expect(next.clientUpdated, generatedRecordTime);
    });

    test('completing is one database transaction, with nothing nested', () async {
      final counter = TransactionCounter();
      final db = AppDatabase(NativeDatabase.memory().interceptWith(counter));
      addTearDown(db.close);
      final r = TaskRepository(
        db,
        LocalWriter(db, TestWriteContext(), clock: TestClock().call),
        clock: fixedNow,
      );
      final id = await r.add(
        TasksCompanion(
          title: const Value('Gym'),
          dueDate: Value(today),
          recurrence: Value(Recurrence.daily()),
        ),
      );
      counter.begun = 0;
      await r.complete(id);
      expect(counter.begun, 1);
    });

    test('completing again, or reopening and completing, makes no second one', () async {
      final id = await add('Water plants', due: today, recurrence: Recurrence.daily());
      await repo.complete(id);
      await repo.complete(id);
      await repo.reopen(id);
      await repo.complete(id);

      final all = await device.allRows();
      expect(all, hasLength(2));
      expect(all.map((t) => t.dueDate), containsAll([today, today.addDays(1)]));
    });

    test('the chain continues: each completion makes exactly one more', () async {
      var id = await add('Pills', due: today, recurrence: Recurrence.daily());
      for (var i = 0; i < 3; i++) {
        id = (await repo.complete(id))!;
      }
      final open = (await device.allRows()).where((t) => t.status == TaskStatus.notStarted);
      expect(open.single.dueDate, today.addDays(3));
      expect(await device.allRows(), hasLength(4));
    });

    test('without a due date, the next one follows today', () async {
      final id = await add('Stretch', recurrence: Recurrence.daily());
      final next = (await repo.find((await repo.complete(id))!))!;
      expect(next.dueDate, today.addDays(1));
    });

    test('a series that has ended makes no next task', () async {
      final id = await add('Last one', due: today, recurrence: 'RRULE:FREQ=DAILY;COUNT=1');
      expect(await repo.complete(id), isNull);
      expect(await device.allRows(), hasLength(1));
    });

    test('two devices completing it offline make one next task between them', () async {
      final id = await add('Take out bins', due: today, recurrence: Recurrence.weekly({5}));
      await device.service.sync();
      final other = another();
      await other.service.sync();
      expect(await other.repo.find(id), isNotNull);

      // Both offline: each completes it and makes "the next one".
      await repo.complete(id);
      await other.repo.complete(id);
      await device.service.sync();
      await other.service.sync();
      await device.service.sync();

      final nextId = TaskRepository.nextOccurrenceId(id);
      expect(server.live('tasks'), hasLength(2));
      expect(server.creates.where((c) => c.$2 == nextId), hasLength(1));
      for (final d in [device, other]) {
        final rows = await d.allRows();
        expect(rows.map((t) => t.id), unorderedEquals([id, nextId]));
        expect(rows.firstWhere((t) => t.id == nextId).dueDate, LocalDate(2026, 12, 11));
        expect(await d.db.outbox.count().getSingle(), 0);
      }
    });

    test("a late copy from another device doesn't undo edits to the next task", () async {
      final id = await add('Call grandma', due: today, recurrence: Recurrence.weekly({5}));
      await device.service.sync();
      // Its edits happen an hour after this device's.
      final other = another(editClock: TestClock(DateTime.utc(2026, 12, 4, 10)));
      await other.service.sync();

      // This device completes it and the next one is renamed and synced...
      final nextId = (await repo.complete(id))!;
      await repo.edit(nextId, const TasksCompanion(title: Value('Video call grandma')));
      await device.service.sync();
      // ...then the other device, offline all along, completes it too.
      await other.repo.complete(id);
      await other.service.sync();

      expect(server.collection('tasks')[nextId]!['title'], 'Video call grandma');
      expect((await other.repo.find(nextId))!.title, 'Video call grandma');
    });

    test('a next task deleted on one device is not brought back by another', () async {
      final id = await add('Weekly review', due: today, recurrence: Recurrence.weekly({5}));
      await device.service.sync();
      final other = another();
      await other.service.sync();

      final nextId = (await repo.complete(id))!;
      await device.service.sync();
      await repo.delete(nextId);
      await device.service.sync();

      await other.repo.complete(id);
      await other.service.sync();

      expect(server.collection('tasks')[nextId]!['deleted'], isTrue);
      expect(await other.repo.find(nextId), isNull);
    });
  });
}
