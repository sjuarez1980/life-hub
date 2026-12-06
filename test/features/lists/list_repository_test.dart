import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';

import '../../helpers/fake_sync_backend.dart';

/// One device of an account: database, writer, lists and sync.
class Device {
  /// [late] devices start their clock a minute on, so their changes are
  /// newer than what the first device already sent.
  Device(this.server, {String owner = 'user00000000001', bool tracks = true, bool late = false})
    : db = memoryDatabase() {
    if (late) clock.advance(const Duration(minutes: 1));
    writer = LocalWriter(
      db,
      TestWriteContext(ownerId: owner, tracksChanges: tracks),
      clock: clock.call,
    );
    lists = ListRepository(db, writer);
    service = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
  }

  final FakeSyncServer server;
  final AppDatabase db;
  final clock = TestClock();
  late final LocalWriter writer;
  late final ListRepository lists;
  late final SyncService service;

  Future<List<String>> names(String listId) async => [
    for (final i in await lists.watchItems(listId).first) i.name,
  ];
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late ListRepository lists;

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    lists = device.lists;
  });

  tearDown(() => device.db.close());

  Future<List<String>> shelf(ListShelf s) async => [
    for (final summary in await lists.watchSummaries(s).first) summary.list.name,
  ];

  group('items', () {
    test('fast add reads a quantity and unit, and files groceries by aisle', () async {
      final grocery = await lists.addList('Costco', type: ListType.grocery);
      final packing = await lists.addList('Beach', type: ListType.packing);
      await lists.quickAdd(grocery, '2 lb chicken');
      await lists.quickAdd(grocery, 'Peanut butter');
      await lists.quickAdd(grocery, 'Birthday candles');
      await lists.quickAdd(packing, '3 towels');
      await lists.quickAdd(packing, 'milk');
      final items = await lists.watchItems(grocery).first;
      expect(
        [for (final i in items) (i.name, i.quantity, i.unit, i.category)],
        [
          ('chicken', '2', 'lb', 'Meat'),
          ('Peanut butter', null, null, 'Pantry'),
          ('Birthday candles', null, null, null),
        ],
      );
      final packed = await lists.watchItems(packing).first;
      expect(
        [for (final i in packed) (i.name, i.quantity, i.category)],
        [('towels', '3', null), ('milk', null, null)],
        reason: 'only grocery lists guess an aisle',
      );
    });

    test('editing an item saves every field', () async {
      final list = await lists.addList('Chores');
      final id = await lists.addItem('Gutters', listId: list);
      await lists.updateItem(
        id,
        name: ' Clean gutters ',
        quantity: '1',
        unit: '',
        category: 'Outside',
        notes: 'Ladder in garage',
        priority: TaskPriority.high,
        dueDate: LocalDate(2026, 12, 12),
      );
      final item = (await lists.watchItems(list).first).single;
      expect(
        (item.name, item.quantity, item.unit, item.category, item.notes),
        ('Clean gutters', '1', null, 'Outside', 'Ladder in garage'),
      );
      expect((item.priority, item.dueDate), (TaskPriority.high, LocalDate(2026, 12, 12)));
    });

    test('an item can say which recipe added it', () async {
      final list = await lists.activeGroceryList();
      await lists.addItem(
        'Basil',
        listId: list,
        sourceType: ListItemSource.recipe,
        sourceId: 'recipeaaaaaaaa1',
      );
      await device.service.sync();
      final stored = server.live('list_items').single;
      expect((stored['source_type'], stored['source_id']), ('recipe', 'recipeaaaaaaaa1'));
    });

    test('clear checked deletes only the checked items, everywhere', () async {
      final list = await lists.addList('Hardware');
      final nails = await lists.addItem('Nails', listId: list);
      await lists.addItem('Glue', listId: list);
      final tape = await lists.addItem('Tape', listId: list);
      await lists.setChecked(nails, true);
      await lists.setChecked(tape, true);
      await device.service.sync();
      expect(await lists.clearChecked(list), 2);
      expect(await device.names(list), ['Glue']);
      await device.service.sync();
      expect(server.live('list_items').map((r) => r['name']), ['Glue']);
    });
  });

  group('reorder', () {
    test('moving an item changes only that item', () async {
      final list = await lists.addList('Packing', type: ListType.packing);
      final a = await lists.addItem('Passport', listId: list);
      final b = await lists.addItem('Charger', listId: list);
      final c = await lists.addItem('Socks', listId: list);
      await device.service.sync();
      await lists.moveItem(c, afterId: null, beforeId: a);
      expect(await device.names(list), ['Socks', 'Passport', 'Charger']);
      await lists.moveItem(a, afterId: b, beforeId: null);
      expect(await device.names(list), ['Socks', 'Charger', 'Passport']);
      await lists.moveItem(a, afterId: c, beforeId: b);
      expect(await device.names(list), ['Socks', 'Passport', 'Charger']);
      expect(await device.db.outbox.count().getSingle(), 2, reason: 'Socks and Passport only');
    });

    test('when there is no room left, the list is numbered again', () async {
      final list = await lists.addList('Tight');
      final a = await lists.addItem('A', listId: list);
      final b = await lists.addItem('B', listId: list);
      final c = await lists.addItem('C', listId: list);
      // Squeeze A and B together until no number fits between them.
      await device.db.customStatement("UPDATE list_items SET sort_order = 1.0 WHERE id = '$a'");
      await device.db.customStatement(
        "UPDATE list_items SET sort_order = 1.0000000000000002 WHERE id = '$b'",
      );
      await lists.moveItem(c, afterId: a, beforeId: b);
      expect(await device.names(list), ['A', 'C', 'B']);
    });

    test('a move on one device and a check-off on another both stay', () async {
      final list = await lists.addList('Packing');
      final a = await lists.addItem('Passport', listId: list);
      final b = await lists.addItem('Charger', listId: list);
      await device.service.sync();
      final other = Device(server, late: true);
      addTearDown(other.db.close);
      await other.service.sync();
      await lists.moveItem(b, afterId: null, beforeId: a);
      await other.lists.setChecked(a, true);
      await device.service.sync();
      await other.service.sync();
      await device.service.sync();
      for (final d in [device, other]) {
        final items = await d.lists.watchItems(list).first;
        expect(
          [for (final i in items) (i.name, i.checked)],
          [('Charger', false), ('Passport', true)],
        );
      }
    });
  });

  group('templates and copies', () {
    late String packing;

    setUp(() async {
      packing = await lists.addList('Beach trip', type: ListType.packing);
      final towel = await lists.addItem('Towels', listId: packing, quantity: '2');
      await lists.addItem('Sunscreen', listId: packing, category: 'Toiletries');
      await lists.setChecked(towel, true);
    });

    test('duplicate copies the items unchecked, under a new name', () async {
      final copy = await lists.duplicate(packing);
      final list = (await lists.findList(copy))!;
      expect(
        (list.name, list.listType, list.isTemplate),
        ('Beach trip (copy)', ListType.packing, false),
      );
      final items = await lists.watchItems(copy).first;
      expect(
        [for (final i in items) (i.name, i.quantity, i.category, i.checked)],
        [('Towels', '2', null, false), ('Sunscreen', null, 'Toiletries', false)],
      );
      expect(await device.names(packing), ['Towels', 'Sunscreen'], reason: 'original kept');
    });

    test('save as template, then start a list from it', () async {
      final template = await lists.saveAsTemplate(packing, name: 'Beach packing');
      expect(await shelf(ListShelf.templates), ['Beach packing']);
      expect(await shelf(ListShelf.lists), ['Beach trip'], reason: 'templates stay apart');
      expect(await lists.watchLists().first.then((l) => l.map((x) => x.name)), [
        'Beach trip',
      ], reason: 'quick add does not offer templates');
      final started = await lists.startFromTemplate(template);
      final list = (await lists.findList(started))!;
      expect((list.name, list.isTemplate), ('Beach packing', false));
      expect(await device.names(started), ['Towels', 'Sunscreen']);
      await lists.quickAdd(started, 'Hat');
      expect(await device.names(template), ['Towels', 'Sunscreen'], reason: 'template unchanged');
      expect(await shelf(ListShelf.lists), ['Beach packing', 'Beach trip']);
    });

    test('a new empty template', () async {
      final id = await lists.addList('Camping', type: ListType.packing, template: true);
      expect((await lists.findList(id))!.isTemplate, isTrue);
      expect(await shelf(ListShelf.templates), ['Camping']);
    });

    test('archive moves a list to the archive and back', () async {
      await lists.setArchived(packing, true);
      expect(await shelf(ListShelf.lists), isEmpty);
      expect(await shelf(ListShelf.archived), ['Beach trip']);
      await lists.setArchived(packing, false);
      expect(await shelf(ListShelf.lists), ['Beach trip']);
    });

    test('summaries count the items and the checked ones', () async {
      final summary = (await lists.watchSummaries(ListShelf.lists).first).single;
      expect((summary.itemCount, summary.checkedCount, summary.openCount), (2, 1, 1));
    });

    test('deleting a list deletes its items', () async {
      await device.service.sync();
      await lists.deleteList(packing);
      await device.service.sync();
      expect(server.live('lists'), isEmpty);
      expect(server.live('list_items'), isEmpty);
    });
  });

  group('the active grocery list', () {
    test('is made on first use, once, and comes first', () async {
      await lists.addList('Aldi', type: ListType.grocery);
      final id = await lists.activeGroceryList();
      expect(await lists.activeGroceryList(), id);
      final list = (await lists.findList(id))!;
      expect(
        (list.name, list.listType, list.isActiveGrocery),
        (ListRepository.groceryListName, ListType.grocery, true),
      );
      expect(await shelf(ListShelf.lists), ['Groceries', 'Aldi']);
      final all = await device.db.select(device.db.plannerLists).get();
      expect(all.where((l) => l.isActiveGrocery), hasLength(1));
    });

    test("can't be archived, deleted, or made another type", () async {
      final id = await lists.activeGroceryList();
      expect(() => lists.setArchived(id, true), throwsStateError);
      expect(() => lists.deleteList(id), throwsStateError);
      expect(() => lists.setListType(id, ListType.todo), throwsStateError);
      await lists.renameList(id, 'Food');
      expect((await lists.findList(id))!.name, 'Food');
    });

    test('a copy or template of it is an ordinary grocery list', () async {
      final id = await lists.activeGroceryList();
      await lists.quickAdd(id, 'Milk');
      final copy = await lists.duplicate(id);
      final template = await lists.saveAsTemplate(id);
      for (final other in [copy, template]) {
        final l = (await lists.findList(other))!;
        expect((l.listType, l.isActiveGrocery), (ListType.grocery, false));
      }
    });

    test('two devices that make it offline end up with one list', () async {
      final other = Device(server, late: true);
      addTearDown(other.db.close);
      final here = await lists.activeGroceryList();
      final there = await other.lists.activeGroceryList();
      expect(here, there);
      await lists.quickAdd(here, 'Milk');
      await other.lists.quickAdd(there, 'Eggs');
      await device.service.sync();
      await other.service.sync();
      await device.service.sync();
      expect(server.live('lists').where((r) => r['is_active_grocery'] == true), hasLength(1));
      for (final d in [device, other]) {
        expect((await d.names(here)).toSet(), {'Milk', 'Eggs'});
        expect(
          (await d.db.select(d.db.plannerLists).get()).where((l) => l.isActiveGrocery),
          hasLength(1),
        );
      }
    });

    test('comes back if it was deleted elsewhere', () async {
      final id = await lists.activeGroceryList();
      await device.db.customStatement("UPDATE lists SET deleted = 1 WHERE id = '$id'");
      expect(await lists.activeGroceryList(), id);
      expect((await lists.findList(id))!.isActiveGrocery, isTrue);
    });

    test('a device-only one moves to the account with its items', () async {
      final local = Device(server, owner: 'local0000000001', tracks: false);
      addTearDown(local.db.close);
      final id = await local.lists.activeGroceryList();
      await local.lists.quickAdd(id, 'Milk');
      await const QuickListSetup().ownerChanged(
        local.db,
        from: 'local0000000001',
        to: 'user00000000001',
      );
      final newId = ListRepository.activeGroceryId('user00000000001');
      expect((await local.db.select(local.db.plannerLists).getSingle()).id, newId);
      expect((await local.db.select(local.db.listItems).getSingle()).listId, newId);
    });
  });

  group('Family Hub lists', () {
    test('gift and outing ideas are made once, by rule, and reused', () async {
      final gifts = await lists.familyList(ListType.giftIdeas);
      expect(gifts, ListRepository.familyListId('user00000000001', ListType.giftIdeas));
      expect(await lists.familyList(ListType.giftIdeas), gifts);
      final outings = await lists.familyList(ListType.outingIdeas);
      expect(outings, isNot(gifts));
      final made = (await lists.findList(outings))!;
      expect((made.name, made.listType), ('Family outing ideas', ListType.outingIdeas));
      expect(await shelf(ListShelf.lists), ['Family outing ideas', 'Gift ideas']);
    });

    test('opens a gift list the person already has instead of making one', () async {
      final mine = await lists.addList('Christmas gifts', type: ListType.giftIdeas);
      expect(await lists.familyList(ListType.giftIdeas), mine);
      expect(await shelf(ListShelf.lists), ['Christmas gifts']);
    });

    test('an archived one comes back with its items', () async {
      final id = await lists.familyList(ListType.outingIdeas);
      await lists.quickAdd(id, 'Zoo');
      await lists.setArchived(id, true);
      expect(await lists.familyList(ListType.outingIdeas), id);
      expect((await lists.findList(id))!.archived, isFalse);
      expect(await device.names(id), ['Zoo']);
    });

    test('only gift and outing ideas have one', () {
      expect(() => lists.familyList(ListType.packing), throwsArgumentError);
    });

    test('a device-only one moves to the account with its items', () async {
      final local = Device(server, owner: 'local0000000001', tracks: false);
      addTearDown(local.db.close);
      final id = await local.lists.familyList(ListType.giftIdeas);
      await local.lists.quickAdd(id, 'Lego');
      await const QuickListSetup().ownerChanged(
        local.db,
        from: 'local0000000001',
        to: 'user00000000001',
      );
      final newId = ListRepository.familyListId('user00000000001', ListType.giftIdeas);
      expect((await local.db.select(local.db.plannerLists).getSingle()).id, newId);
      expect((await local.db.select(local.db.listItems).getSingle()).listId, newId);
    });
  });

  group('two devices', () {
    test('check-offs on two devices both arrive', () async {
      final list = await lists.activeGroceryList();
      final milk = await lists.quickAdd(list, 'Milk');
      final eggs = await lists.quickAdd(list, 'Eggs');
      await lists.quickAdd(list, 'Bread');
      await device.service.sync();
      final other = Device(server, late: true);
      addTearDown(other.db.close);
      await other.service.sync();
      await lists.setChecked(milk, true);
      await other.lists.setChecked(eggs, true);
      await device.service.sync();
      await other.service.sync();
      await device.service.sync();
      for (final d in [device, other]) {
        final items = await d.lists.watchItems(list).first;
        expect(
          {for (final i in items) i.name: i.checked},
          {'Milk': true, 'Eggs': true, 'Bread': false},
        );
      }
    });

    test('the same item changed on both: the later change wins', () async {
      final list = await lists.addList('Errands', type: ListType.errands);
      final stamps = await lists.addItem('Stamps', listId: list);
      await device.service.sync();
      final other = Device(server, late: true);
      addTearDown(other.db.close);
      await other.service.sync();
      await lists.setChecked(stamps, true);
      other.clock.advance(const Duration(minutes: 1));
      await other.lists.setChecked(stamps, false);
      await device.service.sync();
      await other.service.sync();
      await device.service.sync();
      for (final d in [device, other]) {
        expect((await d.lists.watchItems(list).first).single.checked, isFalse);
      }
    });
  });
}
