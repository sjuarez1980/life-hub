import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';

import '../../helpers/fake_sync_backend.dart';

/// One device of an account: database, writer, notes and sync.
class Device {
  Device(this.server, {String owner = 'user00000000001'})
    : db = memoryDatabase() {
    context = TestWriteContext(ownerId: owner);
    writer = LocalWriter(db, context, clock: clock.call);
    backend = FakeSyncBackend(server);
    files = FileStore(db, backend.downloadFile);
    notes = NoteRepository(db, writer, files: files);
    service = SyncService(db: db, backend: backend, log: (_) {});
  }

  final FakeSyncServer server;
  final AppDatabase db;
  final clock = TestClock();
  late final TestWriteContext context;
  late final LocalWriter writer;
  late final FakeSyncBackend backend;
  late final FileStore files;
  late final NoteRepository notes;
  late final SyncService service;
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late NoteRepository notes;

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    notes = device.notes;
  });

  tearDown(() => device.db.close());

  Future<String> add(String title, {String? content, String? category}) =>
      notes.add(
        NotesCompanion(
          title: Value(title),
          content: Value(content),
          category: Value(category),
        ),
      );

  Future<List<String>> titles({
    String search = '',
    NoteSort sort = NoteSort.updated,
    bool archived = false,
  }) async => [
    for (final n
        in await notes
            .watchNotes(search: search, sort: sort, archived: archived)
            .first)
      n.title,
  ];

  group('search', () {
    test('finds every word in the title or text, in any case', () async {
      await add('Gate code', content: 'The side gate is 4321');
      await add('Plumber', content: 'Joe fixed the GATE latch');
      await add('Groceries', content: 'Milk, eggs');
      expect(
        await titles(search: 'gate'),
        unorderedEquals(['Gate code', 'Plumber']),
      );
      expect(await titles(search: '  joe   GATE '), ['Plumber']);
      expect(await titles(search: 'gate milk'), isEmpty);
      expect(await titles(search: ''), hasLength(3));
    });

    test('% and _ are searched as written', () async {
      await add('Discount', content: 'Save 20% on tiles');
      await add('Other', content: 'Save 200 on tiles');
      await add('file_name', content: 'x');
      await add('filexname', content: 'y');
      expect(await titles(search: '20%'), ['Discount']);
      expect(await titles(search: 'file_'), ['file_name']);
    });

    test('searches the archive only when it is open', () async {
      final old = await add('Old lease', content: 'gate');
      await notes.setArchived(old, true);
      await add('Gate code');
      expect(await titles(search: 'gate'), ['Gate code']);
      expect(await titles(search: 'gate', archived: true), ['Old lease']);
    });
  });

  group('pin', () {
    test('pinned notes come first, then the newest', () async {
      final a = await add('First');
      await add('Second');
      await add('Third');
      expect(await titles(), ['Third', 'Second', 'First']);
      await notes.setPinned(a, true);
      expect(await titles(), ['First', 'Third', 'Second']);
      expect((await notes.find(a))!.pinned, isTrue);
      await notes.setPinned(a, false);
      expect(
        (await titles()).first,
        'First',
        reason: 'unpinning is an edit: newest',
      );
    });
  });

  group('sort', () {
    test(
      'by category name, notes without one last, pinned still first',
      () async {
        final work = await device.writer.insert(
          device.db.categories,
          const CategoriesCompanion(name: Value('Work'), color: Value('work')),
        );
        final home = await device.writer.insert(
          device.db.categories,
          const CategoriesCompanion(name: Value('home'), color: Value('home')),
        );
        await add('Loose');
        await add('Report', category: work);
        final pinned = await add('Pinned loose');
        await add('Gutters', category: home);
        await notes.setPinned(pinned, true);
        expect(await titles(sort: NoteSort.category), [
          'Pinned loose',
          'Gutters',
          'Report',
          'Loose',
        ]);
      },
    );
  });

  group('archive', () {
    test('archived notes leave the list and come back unchanged', () async {
      final id = await add('Old lease', content: 'Ends in June');
      await notes.setPinned(id, true);
      await notes.setArchived(id, true);
      expect(await titles(), isEmpty);
      expect(await titles(archived: true), ['Old lease']);
      await notes.setArchived(id, false);
      final n = (await notes.find(id))!;
      expect(
        (n.title, n.content, n.pinned, n.archived),
        ('Old lease', 'Ends in June', true, false),
      );
    });
  });

  group('editing', () {
    test(
      'a blank title saves as "Untitled note"; unchanged text writes nothing',
      () async {
        final id = await notes.create();
        expect((await notes.find(id))!.title, NoteRepository.untitled);
        await notes.saveText(id, title: '  ', content: 'Body');
        expect((await notes.find(id))!.title, NoteRepository.untitled);
        final outbox = await device.db.outbox.count().getSingle();
        await notes.saveText(id, title: '', content: 'Body');
        expect(await device.db.outbox.count().getSingle(), outbox);
        await notes.saveText(id, title: 'Gate code', content: '');
        final n = (await notes.find(id))!;
        expect((n.title, n.content), ('Gate code', null));
      },
    );

    test('links are kept once and removed by value', () async {
      final id = await add('Plumber quote');
      const task = NoteLink(NoteLinkType.task, 'taskaaaaaaaaaa1');
      const event = NoteLink(NoteLinkType.event, 'evntaaaaaaaaaa1');
      await notes.addLink(id, task);
      await notes.addLink(id, event);
      await notes.addLink(id, task);
      expect((await notes.find(id))!.links, [task, event]);
      await notes.removeLink(id, task);
      expect((await notes.find(id))!.links, [event]);
    });

    test('links round-trip through the server as {type, id}', () async {
      final id = await add('Plumber quote');
      await notes.addLink(
        id,
        const NoteLink(NoteLinkType.event, 'evntaaaaaaaaaa1'),
      );
      await device.service.sync();
      expect(server.live('notes').single['links'], [
        {'type': 'event', 'id': 'evntaaaaaaaaaa1'},
      ]);
      final other = Device(server);
      addTearDown(other.db.close);
      await other.service.sync();
      expect((await other.notes.find(id))!.links, [
        const NoteLink(NoteLinkType.event, 'evntaaaaaaaaaa1'),
      ]);
    });

    test('unknown link kinds from the server are skipped', () {
      const converter = NoteLinkListConverter();
      expect(
        converter.fromSql(
          '[{"type":"task","id":"a"},{"type":"pet","id":"b"},3,null]',
        ),
        [const NoteLink(NoteLinkType.task, 'a')],
      );
      expect(converter.fromSql('null'), isEmpty);
    });
  });

  group('attachments', () {
    final photo = Uint8List.fromList(List.generate(300, (i) => i % 256));

    test('attaching keeps the file here and queues it to upload', () async {
      final id = await add('Receipt');
      final a = await notes.attach(id, name: 'receipt.jpg', bytes: photo);
      final row = (await notes.watchAttachments(id).first).single;
      expect(
        (row.id, row.name, row.mimeType, row.size),
        (a, 'receipt.jpg', 'image/jpeg', 300),
      );
      expect(await notes.attachmentBytes(row), photo);
      expect(await device.db.pendingFiles.count().getSingle(), 1);
    });

    test(
      'after syncing, the server has the file and the record its name',
      () async {
        final id = await add('Receipt');
        final a = await notes.attach(id, name: 'receipt.jpg', bytes: photo);
        await device.service.sync();
        expect(await device.db.pendingFiles.count().getSingle(), 0);
        expect(server.files['note_attachments/$a/file']!.$2, photo);
        final stored = server.live('note_attachments').single;
        expect((stored['note_id'], stored['file']), (id, 'stored_receipt.jpg'));
      },
    );

    test(
      'another device of the account downloads the file once, then keeps it',
      () async {
        final id = await add('Receipt');
        await notes.attach(id, name: 'receipt.jpg', bytes: photo);
        await device.service.sync();
        final other = Device(server);
        addTearDown(other.db.close);
        await other.service.sync();
        final row = (await other.notes.watchAttachments(id).first).single;
        expect(row.file, 'stored_receipt.jpg');
        expect(await other.db.fileCache.count().getSingle(), 0);
        expect(await other.notes.attachmentBytes(row), photo);
        expect(await other.db.fileCache.count().getSingle(), 1);
        // Offline now: still shows.
        other.backend.offline = true;
        expect(await other.notes.attachmentBytes(row), photo);
      },
    );

    test(
      'offline with nothing kept, the bytes are simply not there yet',
      () async {
        final id = await add('Receipt');
        await notes.attach(id, name: 'receipt.jpg', bytes: photo);
        await device.service.sync();
        final other = Device(server);
        addTearDown(other.db.close);
        await other.service.sync();
        other.backend.offline = true;
        final row = (await other.notes.watchAttachments(id).first).single;
        expect(await other.notes.attachmentBytes(row), isNull);
      },
    );

    test('too large or empty files are refused', () async {
      final id = await add('Big');
      expect(
        () => notes.attach(
          id,
          name: 'video.mov',
          bytes: Uint8List(NoteRepository.maxAttachmentBytes + 1),
        ),
        throwsArgumentError,
      );
      expect(
        () => notes.attach(id, name: 'x', bytes: Uint8List(0)),
        throwsArgumentError,
      );
      expect(await device.db.select(device.db.noteAttachments).get(), isEmpty);
    });

    test(
      'removing an attachment, or its note, deletes it everywhere',
      () async {
        final id = await add('Receipts');
        final a = await notes.attach(id, name: 'one.png', bytes: photo);
        await notes.attach(id, name: 'two.pdf', bytes: photo);
        await device.service.sync();
        await notes.removeAttachment(a);
        expect((await notes.watchAttachments(id).first).map((r) => r.name), [
          'two.pdf',
        ]);
        await notes.delete(id);
        await device.service.sync();
        expect(server.live('note_attachments'), isEmpty);
        expect(server.live('notes'), isEmpty);
        expect(await device.db.fileCache.count().getSingle(), 0);
      },
    );
  });
}
