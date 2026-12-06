import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/household/data/inventory_repository.dart';
import 'package:life_hub/features/household/data/routine_repository.dart';

import '../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late LocalWriter writer;
  late RoutineRepository repo;
  late InventoryRepository inventory;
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
    repo = RoutineRepository(db, writer);
    inventory = InventoryRepository(db, writer);
  });

  tearDown(() => db.close());

  Future<String> add(
    String name, {
    RoutineFrequency frequency = RoutineFrequency.daily,
    List<int>? days,
    List<String>? seasons,
    int? dayOfMonth,
  }) => repo.add(
    RoutinesCompanion(
      name: Value(name),
      frequency: Value(frequency),
      days: days == null ? const Value.absent() : Value(days),
      seasons: seasons == null ? const Value.absent() : Value(seasons),
      dayOfMonth: Value(dayOfMonth),
    ),
  );

  Future<List<RoutineCompletionRecord>> completions() => repo.watchCompletions().first;

  group('routines', () {
    test('need a name; a weekly one needs a day; the day of the month is 1 to 31', () {
      expect(() => add('  '), throwsArgumentError);
      expect(() => add('Trash', frequency: RoutineFrequency.weekly), throwsArgumentError);
      expect(
        () => add('Trash', frequency: RoutineFrequency.weekly, days: [9]),
        throwsArgumentError,
      );
      expect(
        () => add('Bath', frequency: RoutineFrequency.monthly, dayOfMonth: 32),
        throwsArgumentError,
      );
    });

    test('days and seasons are tidied; new ones go last', () async {
      final a = await add(' Trash ', frequency: RoutineFrequency.weekly, days: [4, 1, 4, 0]);
      final b = await add(
        'Gutters',
        frequency: RoutineFrequency.seasonal,
        seasons: ['fall', 'nope', 'spring'],
      );
      final ra = (await repo.find(a))!;
      final rb = (await repo.find(b))!;
      expect((ra.name, ra.days.join(','), ra.sortOrder), ('Trash', '1,4', 1));
      expect((rb.seasons.join(','), rb.sortOrder), ('spring,fall', 2));
      expect((await repo.watchRoutines().first).map((r) => r.name), ['Trash', 'Gutters']);
    });

    test('a weekly routine cannot lose its last day', () async {
      final id = await add('Trash', frequency: RoutineFrequency.weekly, days: [1]);
      expect(() => repo.edit(id, const RoutinesCompanion(days: Value([]))), throwsArgumentError);
      await repo.edit(id, const RoutinesCompanion(frequency: Value(RoutineFrequency.daily)));
      expect((await repo.find(id))!.frequency, RoutineFrequency.daily);
    });
  });

  group('completing', () {
    test('ticking twice records the day once; unticking takes it back', () async {
      final id = await add('Dishes');
      await repo.complete(id, today);
      await repo.complete(id, today);
      expect((await completions()).map((c) => c.date), [today]);
      await repo.setDone(id, today, false);
      await repo.setDone(id, today, false);
      expect(await completions(), isEmpty);
      await repo.setDone(id, today, true);
      expect(await completions(), hasLength(1));
    });

    test('the same day gets the same id on every device', () {
      expect(
        RoutineRepository.completionId('routine0000001', today),
        RoutineRepository.completionId('routine0000001', today),
      );
      expect(
        RoutineRepository.completionId('routine0000001', today),
        isNot(RoutineRepository.completionId('routine0000001', today.addDays(1))),
      );
    });

    test('deleting a routine deletes its history, not others', () async {
      final id = await add('Dishes');
      final keep = await add('Plants');
      await repo.complete(id, today);
      await repo.complete(keep, today);
      await repo.delete(id);
      expect(await repo.find(id), isNull);
      expect((await completions()).single.routineId, keep);
    });
  });

  group('inventory', () {
    InventoryReceipt receipt([int size = 4]) =>
        (name: 'receipt.png', bytes: Uint8List(size), mimeType: 'image/png');

    test('needs a name; price and quantity are not negative', () {
      expect(
        () => inventory.add(const InventoryItemsCompanion(name: Value(' '))),
        throwsArgumentError,
      );
      expect(
        () =>
            inventory.add(const InventoryItemsCompanion(name: Value('TV'), priceCents: Value(-1))),
        throwsArgumentError,
      );
      expect(
        () => inventory.add(const InventoryItemsCompanion(name: Value('TV'), quantity: Value(-1))),
        throwsArgumentError,
      );
    });

    test('listed by location (none last), then name', () async {
      for (final (name, where) in [
        ('Toaster', 'Kitchen'),
        ('Drill', null),
        ('Dishwasher', 'Kitchen'),
        ('Washer', 'Basement'),
      ]) {
        await inventory.add(InventoryItemsCompanion(name: Value(name), location: Value(where)));
      }
      expect((await inventory.watchItems().first).map((i) => i.name), [
        'Washer',
        'Dishwasher',
        'Toaster',
        'Drill',
      ]);
    });

    test('a receipt is kept here and its name saved; up to 20 MB', () async {
      final id = await inventory.add(const InventoryItemsCompanion(name: Value('Dishwasher')));
      await inventory.attachReceipt(id, receipt());
      final item = (await inventory.find(id))!;
      expect((item.receiptName, item.receiptType), ('receipt.png', 'image/png'));
      expect(await inventory.receiptBytes(item), Uint8List(4));
      expect(
        () => inventory.attachReceipt(id, receipt(InventoryRepository.maxReceiptBytes + 1)),
        throwsArgumentError,
      );
      expect(() => inventory.attachReceipt(id, receipt(0)), throwsArgumentError);
    });

    test('deleting an item deletes it', () async {
      final id = await inventory.add(const InventoryItemsCompanion(name: Value('Dishwasher')));
      await inventory.delete(id);
      expect(await inventory.find(id), isNull);
    });
  });

  test('routines, completions and inventory sync to the server', () async {
    final id = await add('Trash', frequency: RoutineFrequency.weekly, days: [1, 4]);
    await repo.complete(id, today);
    final item = await inventory.add(
      InventoryItemsCompanion(
        name: const Value('Dishwasher'),
        priceCents: const Value(89900),
        warrantyEnd: Value(LocalDate(2027, 6, 1)),
      ),
    );
    await inventory.attachReceipt(item, (
      name: 'receipt.png',
      bytes: Uint8List.fromList([1, 2]),
      mimeType: 'image/png',
    ));
    final service = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
    await service.sync();
    final r = server.live('routines').single;
    expect((r['name'], r['frequency'], '${r['days']}'), ('Trash', 'weekly', '[1, 4]'));
    final c = server.live('routine_completions').single;
    expect((c['routine_id'], c['date']), (id, '2026-12-06'));
    final i = server.live('inventory_items').single;
    expect(
      (i['name'], i['price_cents'], i['warranty_end'], i['receipt_name']),
      ('Dishwasher', 89900, '2027-06-01', 'receipt.png'),
    );
    expect(server.files.keys, contains('inventory_items/$item/receipt'));
  });
}
