import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';

import '../../helpers/fake_sync_backend.dart';

/// This week runs Sunday 6 to Saturday 12 December 2026; last week was
/// 29 November to 5 December.
final lastWeekFrom = LocalDate(2026, 11, 29);
final lastWeekTo = LocalDate(2026, 12, 5);
final thisMonday = LocalDate(2026, 12, 7);

class Device {
  Device(FakeSyncServer server) : db = memoryDatabase() {
    writer = LocalWriter(db, TestWriteContext(), clock: TestClock().call);
    repo = TaskRepository(db, writer, clock: () => DateTime(2026, 12, 7, 9));
    service = SyncService(
      db: db,
      backend: FakeSyncBackend(server),
      log: (_) {},
    );
  }

  final AppDatabase db;
  late final LocalWriter writer;
  late final TaskRepository repo;
  late final SyncService service;

  Future<List<TaskRecord>> rows() =>
      (db.select(db.tasks)..orderBy([(t) => OrderingTerm.asc(t.title)])).get();

  Future<TaskRecord> byTitle(String title) async =>
      (await rows()).singleWhere((t) => t.title == title);
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late TaskRepository repo;

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    repo = device.repo;
  });

  tearDown(() => device.db.close());

  Future<String> task(
    String title,
    LocalDate? due, {
    TaskStatus status = TaskStatus.notStarted,
    String? time,
  }) => repo.add(
    TasksCompanion(
      title: Value(title),
      dueDate: Value(due),
      dueTime: Value(time),
      status: Value(status),
    ),
  );

  Future<List<String>> carry() =>
      repo.carryForward(from: lastWeekFrom, to: lastWeekTo, target: thisMonday);

  test('moves last week\'s open tasks to this week and nothing else', () async {
    await task('Call the plumber', LocalDate(2026, 11, 30));
    await task(
      'Draft budget',
      LocalDate(2026, 12, 4),
      status: TaskStatus.inProgress,
    );
    await task(
      'Pay rent',
      LocalDate(2026, 12, 1),
      status: TaskStatus.completed,
    );
    await task(
      'Paint fence',
      LocalDate(2026, 12, 2),
      status: TaskStatus.postponed,
    );
    await task('Old idea', LocalDate(2026, 12, 3), status: TaskStatus.archived);
    await task('Two weeks ago', LocalDate(2026, 11, 28));
    await task('Already this week', LocalDate(2026, 12, 9));
    await task('Someday', null);
    final before = (await device.rows()).length;

    final moved = await carry();

    expect(moved, hasLength(2));
    expect((await device.rows()).length, before, reason: 'nothing is copied');
    final plumber = await device.byTitle('Call the plumber');
    expect(plumber.dueDate, thisMonday);
    expect(plumber.rolledFromDate, LocalDate(2026, 11, 30));
    final budget = await device.byTitle('Draft budget');
    expect(budget.dueDate, thisMonday);
    expect(budget.status, TaskStatus.inProgress);
    expect(budget.rolledFromDate, LocalDate(2026, 12, 4));
    for (final (title, date) in [
      ('Pay rent', LocalDate(2026, 12, 1)),
      ('Paint fence', LocalDate(2026, 12, 2)),
      ('Old idea', LocalDate(2026, 12, 3)),
      ('Two weeks ago', LocalDate(2026, 11, 28)),
      ('Already this week', LocalDate(2026, 12, 9)),
    ]) {
      final t = await device.byTitle(title);
      expect(t.dueDate, date, reason: title);
      expect(t.rolledFromDate, isNull, reason: title);
    }
  });

  test('keeps the time of day and everything else about the task', () async {
    await task('Dentist call', LocalDate(2026, 12, 2), time: '09:30');
    await carry();
    final t = await device.byTitle('Dentist call');
    expect(t.dueTime, '09:30');
    expect(t.title, 'Dentist call');
  });

  test('running it again moves nothing more and makes no copies', () async {
    await task('Call the plumber', LocalDate(2026, 11, 30));
    await carry();
    final once = await device.rows();
    expect(await carry(), isEmpty);
    final twice = await device.rows();
    expect(twice.length, once.length);
    expect(twice.single.dueDate, thisMonday);
  });

  test('a task carried twice remembers the first day it was put off', () async {
    await task('Clean garage', LocalDate(2026, 11, 30));
    await carry();
    // A week later it is still not done and is carried again.
    await repo.carryForward(
      from: LocalDate(2026, 12, 6),
      to: LocalDate(2026, 12, 12),
      target: LocalDate(2026, 12, 14),
    );
    final t = await device.byTitle('Clean garage');
    expect(t.dueDate, LocalDate(2026, 12, 14));
    expect(t.rolledFromDate, LocalDate(2026, 11, 30));
  });

  test('a completed task keeps its history in last week', () async {
    final id = await task('Return library books', LocalDate(2026, 12, 3));
    await repo.complete(id);
    await carry();
    final t = await device.byTitle('Return library books');
    expect(t.dueDate, LocalDate(2026, 12, 3));
    expect(t.completedAt, isNotNull);
  });

  test('the server and a second device see one task, moved', () async {
    await task('Call the plumber', LocalDate(2026, 11, 30));
    await device.service.sync();
    await carry();
    await device.service.sync();

    expect(server.live('tasks'), hasLength(1));
    expect(server.creates, hasLength(1));
    final other = Device(server);
    addTearDown(other.db.close);
    await other.service.sync();
    final t = (await other.rows()).single;
    expect(t.dueDate, thisMonday);
    expect(t.rolledFromDate, LocalDate(2026, 11, 30));
  });

  test('moveTo changes only the date', () async {
    final id = await task('Mow lawn', LocalDate(2026, 12, 8), time: '17:00');
    await repo.moveTo(id, LocalDate(2026, 12, 10));
    final t = await device.byTitle('Mow lawn');
    expect(t.dueDate, LocalDate(2026, 12, 10));
    expect(t.dueTime, '17:00');
    expect(t.rolledFromDate, isNull);
    expect((await device.rows()), hasLength(1));
  });
}
