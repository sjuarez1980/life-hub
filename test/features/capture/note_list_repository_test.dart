import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/planner_setups.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';

import '../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late LocalWriter writer;
  late NoteRepository notes;
  late ListRepository lists;

  setUp(() {
    db = memoryDatabase();
    writer = LocalWriter(db, TestWriteContext(), clock: TestClock().call);
    notes = NoteRepository(db, writer);
    lists = ListRepository(db, writer);
  });

  tearDown(() => db.close());

  group('notes', () {
    test('a title is all a note needs; it is trimmed and queued', () async {
      expect(
        () => notes.add(const NotesCompanion(title: Value(' '))),
        throwsArgumentError,
      );
      final id = await notes.add(
        const NotesCompanion(title: Value('  Gate code ')),
      );
      final note = (await notes.find(id))!;
      expect(
        (note.title, note.content, note.pinned, note.archived),
        ('Gate code', null, false, false),
      );
      expect(note.tags, isEmpty);
      expect(await db.outbox.count().getSingle(), 1);
    });

    test('pinned first, archived and deleted left out', () async {
      final a = await notes.add(const NotesCompanion(title: Value('Plain')));
      await notes.add(
        const NotesCompanion(title: Value('Pinned'), pinned: Value(true)),
      );
      await notes.add(
        const NotesCompanion(title: Value('Old'), archived: Value(true)),
      );
      final gone = await notes.add(const NotesCompanion(title: Value('Gone')));
      await notes.delete(gone);
      await notes.edit(a, const NotesCompanion(content: Value('Edited')));
      final all = await notes.watchAll().first;
      expect(all.map((n) => n.title), ['Pinned', 'Plain']);
      expect(all.last.content, 'Edited');
    });
  });

  group('lists', () {
    test(
      'an item with no list goes to the quick-add list, made once',
      () async {
        final first = await lists.addItem('Milk');
        final second = await lists.addItem(
          '  Bread ',
          quantity: '2',
          notes: ' ',
        );
        final quickId = ListRepository.quickListId('user00000000001');
        final list = (await lists.findList(quickId))!;
        expect((list.name, list.listType), ('To-do', ListType.todo));
        expect(list.clientUpdated, generatedRecordTime);
        final items = await lists.watchItems(quickId).first;
        expect(items.map((i) => (i.id, i.name, i.quantity, i.notes)), [
          (first, 'Milk', null, null),
          (second, 'Bread', '2', null),
        ]);
        expect(items.last.sortOrder, greaterThan(items.first.sortOrder));
        expect(await db.plannerLists.count().getSingle(), 1);
      },
    );

    test('items go to a chosen list; checking and deleting', () async {
      final trip = await lists.addList('Trip', type: ListType.packing);
      final item = await lists.addItem('Sunscreen', listId: trip);
      await lists.setChecked(item, true);
      expect((await lists.watchItems(trip).first).single.checked, isTrue);
      await lists.deleteItem(item);
      expect(await lists.watchItems(trip).first, isEmpty);
      expect((await lists.watchLists().first).map((l) => l.name), ['Trip']);
      expect(() => lists.addList(' '), throwsArgumentError);
      expect(() => lists.addItem(''), throwsArgumentError);
    });

    test('a deleted quick-add list comes back when needed', () async {
      await lists.addItem('Milk');
      final quickId = ListRepository.quickListId('user00000000001');
      await writer.delete(db.plannerLists, quickId);
      await lists.addItem('Eggs');
      expect((await lists.findList(quickId))?.deleted, isFalse);
    });

    test('two devices adding quick items make one quick-add list', () async {
      final server = FakeSyncServer();
      final other = memoryDatabase();
      addTearDown(other.close);
      final otherLists = ListRepository(
        other,
        LocalWriter(other, TestWriteContext(), clock: TestClock().call),
      );
      await lists.addItem('Milk');
      await otherLists.addItem('Eggs');
      final here = SyncService(
        db: db,
        backend: FakeSyncBackend(server),
        log: (_) {},
      );
      final there = SyncService(
        db: other,
        backend: FakeSyncBackend(server),
        log: (_) {},
      );
      await here.sync();
      await there.sync();
      await here.sync();
      expect(server.live('lists'), hasLength(1));
      expect(server.live('list_items'), hasLength(2));
      final quickId = ListRepository.quickListId('user00000000001');
      expect(
        (await lists.watchItems(quickId).first).map((i) => i.name).toSet(),
        {'Milk', 'Eggs'},
      );
    });

    test(
      'a device-only quick list moves to the account with its items',
      () async {
        final local = LocalWriter(
          db,
          TestWriteContext(ownerId: 'local0000000001', tracksChanges: false),
          clock: TestClock().call,
        );
        await ListRepository(db, local).addItem('Milk');
        await const QuickListSetup().ownerChanged(
          db,
          from: 'local0000000001',
          to: 'user00000000001',
        );
        final newId = ListRepository.quickListId('user00000000001');
        expect(await db.select(db.plannerLists).get(), [
          isA<ListRecord>().having((l) => l.id, 'id', newId),
        ]);
        expect((await db.select(db.listItems).getSingle()).listId, newId);
        expect(plannerSetups.whereType<QuickListSetup>(), hasLength(1));
      },
    );
  });
}
