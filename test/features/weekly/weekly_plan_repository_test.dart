import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/weekly/data/weekly_plan_repository.dart';
import 'package:life_hub/features/weekly/weekly_side.dart';

import '../../helpers/fake_sync_backend.dart';

final week = LocalDate(2026, 12, 6);

class Device {
  Device(FakeSyncServer server) : db = memoryDatabase() {
    context = TestWriteContext();
    writer = LocalWriter(db, context, clock: TestClock().call);
    repo = WeeklyPlanRepository(db, writer);
    service = SyncService(
      db: db,
      backend: FakeSyncBackend(server),
      log: (_) {},
    );
  }

  final AppDatabase db;
  late final TestWriteContext context;
  late final LocalWriter writer;
  late final WeeklyPlanRepository repo;
  late final SyncService service;
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late WeeklyPlanRepository repo;

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    repo = device.repo;
  });

  tearDown(() => device.db.close());

  test('nothing is saved until something is written', () async {
    expect(await repo.find(week), isNull);
    expect(WeeklyPlanRepository.prioritiesOf(null), [
      for (var i = 0; i < 3; i++) const WeeklyPriority(''),
    ]);
    expect(await device.db.select(device.db.weeklyPlans).get(), isEmpty);
  });

  test(
    'three priorities with done flags, focus, notes and reflection',
    () async {
      await repo.setPriority(week, 1, const WeeklyPriority('  Book flights '));
      await repo.setPriority(
        week,
        0,
        const WeeklyPriority('Q4 report', done: true),
      );
      await repo.setFocus(week, 'Finish strong');
      await repo.setNotes(week, 'Trash goes out Tuesday');
      await repo.setReflection(week, 'Good week.');

      final plan = (await repo.find(week))!;
      expect(plan.weekStart, week);
      expect(WeeklyPlanRepository.prioritiesOf(plan), [
        const WeeklyPriority('Q4 report', done: true),
        const WeeklyPriority('Book flights'),
        const WeeklyPriority(''),
      ]);
      expect(
        (plan.focus, plan.notes, plan.reflection),
        ('Finish strong', 'Trash goes out Tuesday', 'Good week.'),
      );
      expect(await device.db.select(device.db.weeklyPlans).get(), hasLength(1));
    },
  );

  test(
    'an empty priority cannot be done; clearing text clears the field',
    () async {
      await repo.setPriority(week, 2, const WeeklyPriority('   ', done: true));
      await repo.setFocus(week, 'Something');
      await repo.setFocus(week, '  ');
      final plan = (await repo.find(week))!;
      expect(
        WeeklyPlanRepository.prioritiesOf(plan)[2],
        const WeeklyPriority(''),
      );
      expect(plan.focus, isNull);
      expect(
        () => repo.setPriority(week, 3, const WeeklyPriority('x')),
        throwsRangeError,
      );
    },
  );

  test('each week has its own plan', () async {
    await repo.setFocus(week, 'This week');
    await repo.setFocus(week.addDays(7), 'Next week');
    expect((await repo.find(week))!.focus, 'This week');
    expect((await repo.find(week.addDays(7)))!.focus, 'Next week');
  });

  test('planned vs completed counts only priorities that are written', () {
    final progress = priorityProgress(const [
      WeeklyPriority('A', done: true),
      WeeklyPriority('B'),
      WeeklyPriority(''),
    ]);
    expect(progress, (planned: 2, done: 1));
    expect(priorityProgressText(progress), '1 of 2 priorities done');
    expect(
      priorityProgressText((planned: 0, done: 0)),
      'No priorities set yet.',
    );
  });

  test('two devices planning the same week write one record', () async {
    final other = Device(server);
    addTearDown(other.db.close);
    await repo.setFocus(week, 'From the phone');
    await other.repo.setNotes(week, 'From the tablet');
    await device.service.sync();
    await other.service.sync();
    await device.service.sync();

    expect(server.live('weekly_plans'), hasLength(1));
    final a = (await repo.find(week))!;
    final b = (await other.repo.find(week))!;
    expect(a.id, b.id);
    expect(a.id, WeeklyPlanRepository.idFor(device.context.ownerId, week));
  });

  test('priorities round-trip through the server as JSON', () async {
    await repo.setPriority(
      week,
      0,
      const WeeklyPriority('Q4 report', done: true),
    );
    await device.service.sync();
    final stored = server.live('weekly_plans').single;
    expect(stored['top_priorities'], [
      {'title': 'Q4 report', 'done': true},
      {'title': '', 'done': false},
      {'title': '', 'done': false},
    ]);
    expect(stored['week_start'], '2026-12-06');

    final other = Device(server);
    addTearDown(other.db.close);
    await other.service.sync();
    expect(
      WeeklyPlanRepository.prioritiesOf(await other.repo.find(week)).first,
      const WeeklyPriority('Q4 report', done: true),
    );
  });

  test(
    'a device-only planner moving to an account re-keys its plans',
    () async {
      await repo.setFocus(week, 'Kept');
      final from = device.context.ownerId;
      await const WeeklyPlanSetup().ownerChanged(
        device.db,
        from: from,
        to: 'account00000001',
      );
      final row = await device.db.select(device.db.weeklyPlans).getSingle();
      expect(row.id, WeeklyPlanRepository.idFor('account00000001', week));
      expect(row.focus, 'Kept');
    },
  );
}
