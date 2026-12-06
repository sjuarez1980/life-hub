import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/household/data/maintenance_repository.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';

import '../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late LocalWriter writer;
  late MaintenanceRepository repo;
  late FakeSyncServer server;
  final clock = TestClock();
  final today = LocalDate(2026, 12, 6);

  setUp(() {
    server = FakeSyncServer();
    db = memoryDatabase();
    writer = LocalWriter(
      db,
      TestWriteContext(ownerId: 'user00000000001', tracksChanges: true),
      clock: clock.call,
    );
    repo = MaintenanceRepository(db, writer);
  });

  tearDown(() => db.close());

  Future<String> add(
    String name, {
    int count = 3,
    IntervalUnit unit = IntervalUnit.months,
    LocalDate? last,
    LocalDate? next,
  }) => repo.add(
    MaintenanceItemsCompanion(
      name: Value(name),
      intervalCount: Value(count),
      intervalUnit: Value(unit),
      lastCompleted: Value(last),
      nextDue: Value(next),
    ),
  );

  Future<MaintenanceItemRecord> stored(String id) =>
      (db.select(db.maintenanceItems)..where((i) => i.id.equals(id))).getSingle();

  ReceiptFile receipt([String name = 'receipt.png']) =>
      (name: name, bytes: Uint8List.fromList([1, 2, 3, 4]), mimeType: 'image/png');

  group('items', () {
    test('need a name and an interval from 1 to 1000', () {
      expect(() => add('  '), throwsArgumentError);
      expect(() => add('Filter', count: 0), throwsArgumentError);
      expect(() => add('Filter', count: 1001), throwsArgumentError);
    });

    test('with a last done day, the next due day is worked out from it', () async {
      final id = await add('Filter', last: LocalDate(2026, 10, 15), next: LocalDate(2030, 1, 1));
      final i = await stored(id);
      expect(
        (i.name, i.lastCompleted, i.nextDue),
        ('Filter', LocalDate(2026, 10, 15), LocalDate(2027, 1, 15)),
      );
    });

    test('never done: the first due day chosen is kept', () async {
      final id = await add(' Radon test ', count: 2, unit: IntervalUnit.years, next: today);
      final i = await stored(id);
      expect((i.name, i.lastCompleted, i.nextDue), ('Radon test', null, today));
    });

    test('changing the interval moves the next due day from the last done day', () async {
      final id = await add('Filter', last: LocalDate(2026, 10, 15));
      await repo.edit(id, const MaintenanceItemsCompanion(intervalCount: Value(1)));
      expect((await stored(id)).nextDue, LocalDate(2026, 11, 15));
      await repo.edit(id, const MaintenanceItemsCompanion(intervalUnit: Value(IntervalUnit.years)));
      expect((await stored(id)).nextDue, LocalDate(2027, 10, 15));
      await repo.edit(id, const MaintenanceItemsCompanion(providerName: Value('Ace')));
      expect((await stored(id)).nextDue, LocalDate(2027, 10, 15));
    });
  });

  group('marking done', () {
    test('adds a history entry and moves next due forward from the completion day', () async {
      final id = await add('Filter', next: LocalDate(2026, 11, 1));
      final logId = await repo.markDone(id, date: today, costCents: 2499, notes: '  Two-pack ');
      final i = await stored(id);
      expect((i.lastCompleted, i.nextDue), (today, LocalDate(2027, 3, 6)));
      final logs = await repo.watchLogs(id).first;
      expect(
        (logs.single.id, logs.single.date, logs.single.costCents, logs.single.notes),
        (logId, today, 2499, 'Two-pack'),
      );
    });

    test('done late: next due counts from when it was done, not when it was due', () async {
      final id = await add('Smoke test', count: 1, next: LocalDate(2026, 9, 1));
      expect(isOverdue(await stored(id), today), isTrue);
      await repo.markDone(id, date: today);
      final i = await stored(id);
      expect(i.nextDue, LocalDate(2027, 1, 6));
      expect(isOverdue(i, today), isFalse);
    });

    test('recording an older completion keeps the later dates', () async {
      final id = await add('Filter', last: LocalDate(2026, 11, 20));
      await repo.markDone(id, date: LocalDate(2026, 8, 1), costCents: 1000);
      final i = await stored(id);
      expect((i.lastCompleted, i.nextDue), (LocalDate(2026, 11, 20), LocalDate(2027, 2, 20)));
      expect(await repo.watchLogs(id).first, hasLength(1));
    });

    test('history is newest first', () async {
      final id = await add('Filter');
      await repo.markDone(id, date: LocalDate(2026, 3, 1));
      await repo.markDone(id, date: LocalDate(2026, 9, 1));
      await repo.markDone(id, date: LocalDate(2026, 6, 1));
      expect(
        [for (final l in await repo.watchLogs(id).first) l.date],
        [LocalDate(2026, 9, 1), LocalDate(2026, 6, 1), LocalDate(2026, 3, 1)],
      );
      expect((await stored(id)).lastCompleted, LocalDate(2026, 9, 1));
    });

    test('a receipt is kept with the entry; costs can’t be negative', () async {
      final id = await add('Water heater', count: 1, unit: IntervalUnit.years);
      final logId = await repo.markDone(id, date: today, receipt: receipt());
      final receipts = await repo.watchReceipts(id).first;
      expect(
        (receipts.single.logId, receipts.single.name, receipts.single.size),
        (logId, 'receipt.png', 4),
      );
      expect(await repo.receiptBytes(receipts.single), [1, 2, 3, 4]);
      expect(() => repo.markDone(id, date: today, costCents: -1), throwsArgumentError);
      expect(
        () => repo.markDone(
          id,
          date: today,
          receipt: (name: 'big.pdf', bytes: Uint8List(20 * 1024 * 1024 + 1), mimeType: null),
        ),
        throwsArgumentError,
      );
    });

    test('deleting the latest entry puts the dates back to the one before', () async {
      final id = await add('Filter');
      await repo.markDone(id, date: LocalDate(2026, 6, 1));
      final latest = await repo.markDone(id, date: LocalDate(2026, 9, 1), receipt: receipt());
      await repo.deleteLog(latest);
      final i = await stored(id);
      expect((i.lastCompleted, i.nextDue), (LocalDate(2026, 6, 1), LocalDate(2026, 9, 1)));
      expect(await repo.watchReceipts(id).first, isEmpty);
      expect(await repo.watchLogs(id).first, hasLength(1));
    });

    test('deleting an older entry, or the only one, leaves the dates', () async {
      final id = await add('Filter');
      final older = await repo.markDone(id, date: LocalDate(2026, 6, 1));
      final only = await repo.markDone(id, date: LocalDate(2026, 9, 1));
      await repo.deleteLog(older);
      expect((await stored(id)).lastCompleted, LocalDate(2026, 9, 1));
      await repo.deleteLog(only);
      expect((await stored(id)).lastCompleted, LocalDate(2026, 9, 1));
      expect(await repo.watchLogs(id).first, isEmpty);
    });
  });

  group('receipts and deleting', () {
    test('a receipt can be kept without a history entry and removed', () async {
      final id = await add('Furnace');
      final r = await repo.addReceipt(id, receipt('warranty.pdf'));
      expect((await repo.watchReceipts(id).first).single.logId, isNull);
      await repo.removeReceipt(r);
      expect(await repo.watchReceipts(id).first, isEmpty);
    });

    test('deleting an item deletes its history and receipts', () async {
      final id = await add('Filter');
      final keep = await add('Gutters');
      await repo.markDone(id, date: today, receipt: receipt());
      await repo.markDone(keep, date: today);
      await repo.delete(id);
      expect(await repo.find(id), isNull);
      expect(await repo.watchLogs(id).first, isEmpty);
      expect(await repo.watchReceipts(id).first, isEmpty);
      expect(await repo.watchLogs(keep).first, hasLength(1));
    });
  });

  group('starter checklist', () {
    test('adds only what was picked, once, with its season or today', () async {
      final picked = [
        starterTasks.firstWhere((s) => s.key == 'furnace_filter'),
        starterTasks.firstWhere((s) => s.key == 'sprinkler_blowout'),
      ];
      expect(await repo.watchItems().first, isEmpty);
      final ids = await repo.addStarters(picked, today);
      expect(ids, hasLength(2));
      final items = {for (final i in await repo.watchItems().first) i.starterKey: i};
      expect(items.keys.toSet(), {'furnace_filter', 'sprinkler_blowout'});
      expect(
        (items['furnace_filter']!.nextDue, items['furnace_filter']!.intervalCount),
        (today, 3),
      );
      expect(items['sprinkler_blowout']!.nextDue, LocalDate(2027, 10, 1));
      expect(await repo.addStarters(picked, today), isEmpty);
      expect(await repo.watchItems().first, hasLength(2));
      expect(await repo.watchStarterKeys().first, {'furnace_filter', 'sprinkler_blowout'});
    });
  });

  test('items and their history sync to the server', () async {
    final id = await add('Filter', next: LocalDate(2026, 11, 1));
    await repo.markDone(id, date: today, costCents: 2499);
    final service = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
    await service.sync();
    final item = server.live('maintenance_items').single;
    expect(
      (item['name'], item['interval_unit'], item['last_completed'], item['next_due']),
      ('Filter', 'months', '2026-12-06', '2027-03-06'),
    );
    final log = server.live('maintenance_logs').single;
    expect((log['item_id'], log['date'], log['cost_cents']), (id, '2026-12-06', 2499));
  });
}
