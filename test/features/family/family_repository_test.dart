import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/family/data/family_repository.dart';

import '../../helpers/fake_sync_backend.dart';

/// One device of an account: database, writer, family and sync.
class Device {
  Device(this.server) : db = memoryDatabase() {
    writer = LocalWriter(
      db,
      TestWriteContext(ownerId: 'user00000000001'),
      clock: TestClock().call,
    );
    backend = FakeSyncBackend(server);
    family = FamilyRepository(
      db,
      writer,
      files: FileStore(db, backend.downloadFile),
    );
    service = SyncService(db: db, backend: backend, log: (_) {});
  }

  final FakeSyncServer server;
  final AppDatabase db;
  late final LocalWriter writer;
  late final FakeSyncBackend backend;
  late final FamilyRepository family;
  late final SyncService service;
}

void main() {
  late FakeSyncServer server;
  late Device device;
  late FamilyRepository family;
  final photo = Uint8List.fromList(List.generate(300, (i) => i % 256));

  setUp(() {
    server = FakeSyncServer();
    device = Device(server);
    family = device.family;
  });

  tearDown(() => device.db.close());

  Future<String> add(String name) =>
      family.add(FamilyMembersCompanion(name: Value(name)));

  test('people are added at the end, in order', () async {
    await add('Corbin');
    await add('  Avery  ');
    await add('Ellie');
    final members = await family.watchMembers().first;
    expect([for (final m in members) m.name], ['Corbin', 'Avery', 'Ellie']);
    expect([for (final m in members) m.sortOrder], [1, 2, 3]);
  });

  test('a name is required', () async {
    await expectLater(add('   '), throwsArgumentError);
    final id = await add('Corbin');
    expect(
      () => family.edit(id, const FamilyMembersCompanion(name: Value(' '))),
      throwsArgumentError,
    );
  });

  group('dashboard details', () {
    test(
      'a new profile shows the defaults: name, photo and activities',
      () async {
        final id = await add('Corbin');
        final member = (await family.find(id))!;
        expect(member.dashboardFields, isNull);
        expect(DashboardField.defaults, {
          DashboardField.photo,
          DashboardField.activities,
        });
      },
    );

    test('a choice is saved, including showing nothing extra', () async {
      final id = await add('Corbin');
      await family.setDashboardFields(id, {
        DashboardField.grade,
        DashboardField.age,
      });
      expect((await family.find(id))!.dashboardFields, {
        DashboardField.age,
        DashboardField.grade,
      });
      await family.setDashboardFields(id, const {});
      expect((await family.find(id))!.dashboardFields, isEmpty);
    });

    test('contacts and notes can never be shown on the dashboard', () {
      final wires = DashboardField.values.map((f) => f.wire);
      expect(wires, isNot(contains('contacts')));
      expect(wires, isNot(contains('notes')));
    });
  });

  group('photo', () {
    test('is kept on this device straight away', () async {
      final id = await add('Corbin');
      await family.setPhoto(id, fileName: 'corbin.jpg', bytes: photo);
      final member = (await family.find(id))!;
      expect(member.photo, 'corbin.jpg');
      expect(await family.photoBytes(member), photo);
    });

    test('an empty photo or one over 5 MB is refused', () async {
      final id = await add('Corbin');
      await expectLater(
        family.setPhoto(id, fileName: 'x.jpg', bytes: Uint8List(0)),
        throwsArgumentError,
      );
      await expectLater(
        family.setPhoto(
          id,
          fileName: 'x.jpg',
          bytes: Uint8List(5 * 1024 * 1024 + 1),
        ),
        throwsArgumentError,
      );
      expect((await family.find(id))!.photo, '');
    });

    test('goes to the server as a file, never inside the record', () async {
      final id = await add('Corbin');
      await family.setPhoto(id, fileName: 'corbin.jpg', bytes: photo);
      await device.service.sync();
      expect(server.files['family_members/$id/photo']!.$2, photo);
      expect(
        server.live('family_members').single['photo'],
        'stored_corbin.jpg',
      );
    });

    test('another device downloads it once, then keeps it', () async {
      final id = await add('Corbin');
      await family.setPhoto(id, fileName: 'corbin.jpg', bytes: photo);
      await device.service.sync();
      final other = Device(server);
      addTearDown(other.db.close);
      await other.service.sync();
      final member = (await other.family.find(id))!;
      expect(await other.db.fileCache.count().getSingle(), 0);
      expect(await other.family.photoBytes(member), photo);
      expect(await other.db.fileCache.count().getSingle(), 1);
    });

    test('can be removed', () async {
      final id = await add('Corbin');
      await family.setPhoto(id, fileName: 'corbin.jpg', bytes: photo);
      await family.clearPhoto(id);
      final member = (await family.find(id))!;
      expect(member.photo, '');
      expect(await family.photoBytes(member), isNull);
    });
  });

  test('every detail syncs to another device', () async {
    final id = await family.add(
      FamilyMembersCompanion(
        name: const Value('Corbin'),
        nickname: const Value('Boob'),
        birthday: Value(LocalDate(2016, 3, 9)),
        showAge: const Value(true),
        grade: const Value('4th'),
        school: const Value('Pine Elementary'),
        color: const Value('sports'),
        activities: const Value(['Soccer', 'Piano']),
        interests: const Value('Dinosaurs'),
        contacts: const Value([
          FamilyContact(name: 'Coach Lee', role: 'Coach', phone: '555-0100'),
        ]),
        notes: const Value('Peanut allergy'),
      ),
    );
    await family.setDashboardFields(id, {DashboardField.grade});
    await device.service.sync();
    final stored = server.live('family_members').single;
    expect(stored['birthday'], '2016-03-09');
    expect(stored['activities'], ['Soccer', 'Piano']);
    expect(stored['contacts'], [
      {'name': 'Coach Lee', 'role': 'Coach', 'phone': '555-0100'},
    ]);
    expect(stored['dashboard_fields'], ['grade']);

    final other = Device(server);
    addTearDown(other.db.close);
    await other.service.sync();
    final m = (await other.family.find(id))!;
    expect(
      (
        m.nickname,
        m.birthday,
        m.showAge,
        m.grade,
        m.school,
        m.color,
        m.interests,
        m.notes,
      ),
      (
        'Boob',
        LocalDate(2016, 3, 9),
        true,
        '4th',
        'Pine Elementary',
        'sports',
        'Dinosaurs',
        'Peanut allergy',
      ),
    );
    expect(m.activities, ['Soccer', 'Piano']);
    expect(m.contacts, [
      const FamilyContact(name: 'Coach Lee', role: 'Coach', phone: '555-0100'),
    ]);
    expect(m.dashboardFields, {DashboardField.grade});
  });

  test('a profile with no dashboard choice syncs as the default', () async {
    final id = await add('Avery');
    await device.service.sync();
    expect(server.live('family_members').single['dashboard_fields'], isNull);
    final other = Device(server);
    addTearDown(other.db.close);
    await other.service.sync();
    expect((await other.family.find(id))!.dashboardFields, isNull);
  });

  test('deleting a person removes them and their kept photo', () async {
    final id = await add('Corbin');
    await family.setPhoto(id, fileName: 'corbin.jpg', bytes: photo);
    await family.delete(id);
    expect(await family.watchMembers().first, isEmpty);
    expect(await device.db.fileCache.count().getSingle(), 0);
  });
}
