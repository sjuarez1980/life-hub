import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/household/data/home_project_repository.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';

import '../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late LocalWriter writer;
  late HomeProjectRepository projects;
  late FakeSyncServer server;
  final clock = TestClock();

  setUp(() {
    server = FakeSyncServer();
    db = memoryDatabase();
    writer = LocalWriter(
      db,
      TestWriteContext(ownerId: 'user00000000001', tracksChanges: true),
      clock: clock.call,
    );
    projects = HomeProjectRepository(db, writer);
  });

  tearDown(() => db.close());

  Future<String> add(String name, {ProjectStatus status = ProjectStatus.idea}) =>
      projects.add(HomeProjectsCompanion(name: Value(name), status: Value(status)));

  Future<HomeProjectRecord> stored(String id) =>
      (db.select(db.homeProjects)..where((p) => p.id.equals(id))).getSingle();

  group('projects', () {
    test('need a name; the target date cannot come before the start; no negative budget', () {
      expect(() => add('  '), throwsArgumentError);
      expect(
        () => projects.add(
          HomeProjectsCompanion(
            name: const Value('Deck'),
            startDate: Value(LocalDate(2027, 5, 1)),
            targetDate: Value(LocalDate(2027, 4, 1)),
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () =>
            projects.add(const HomeProjectsCompanion(name: Value('Deck'), budgetCents: Value(-1))),
        throwsArgumentError,
      );
    });

    test('a new one goes to the end of its column, trimmed', () async {
      final a = await add(' Deck ', status: ProjectStatus.planned);
      final b = await add('Shed', status: ProjectStatus.planned);
      final c = await add('Paint');
      expect((await stored(a)).name, 'Deck');
      expect((await stored(b)).sortOrder, greaterThan((await stored(a)).sortOrder));
      expect((await stored(c)).status, ProjectStatus.idea);
    });

    test('editing checks dates against what is already saved', () async {
      final id = await projects.add(
        HomeProjectsCompanion(name: const Value('Deck'), startDate: Value(LocalDate(2027, 5, 1))),
      );
      expect(
        () => projects.edit(id, HomeProjectsCompanion(targetDate: Value(LocalDate(2027, 4, 1)))),
        throwsArgumentError,
      );
      await projects.edit(id, HomeProjectsCompanion(targetDate: Value(LocalDate(2027, 6, 1))));
      expect((await stored(id)).targetDate, LocalDate(2027, 6, 1));
    });
  });

  group('board moves', () {
    test('moving changes the status and puts it last in the new column', () async {
      final planned = await add('Deck', status: ProjectStatus.planned);
      final busy = await add('Paint', status: ProjectStatus.inProgress);
      await projects.moveTo(planned, ProjectStatus.inProgress);
      final moved = await stored(planned);
      expect(moved.status, ProjectStatus.inProgress);
      expect(moved.sortOrder, greaterThan((await stored(busy)).sortOrder));
    });

    test('dropping it on its own column changes nothing', () async {
      final id = await add('Deck', status: ProjectStatus.planned);
      final before = await stored(id);
      clock.advance(const Duration(minutes: 1));
      await projects.moveTo(id, ProjectStatus.planned);
      final after = await stored(id);
      expect(
        (after.status, after.sortOrder, after.clientUpdated),
        (before.status, before.sortOrder, before.clientUpdated),
      );
    });

    test('a move syncs to the server', () async {
      final id = await add('Deck', status: ProjectStatus.planned);
      final service = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
      await service.sync();
      await projects.moveTo(id, ProjectStatus.done);
      await service.sync();
      expect(server.live('home_projects').single['status'], 'done');
    });
  });

  group('tasks', () {
    test('are Home tasks with the project, and subtasks keep their parent', () async {
      final project = await add('Kitchen');
      final paint = await projects.addTask(project, 'Paint', dueDate: LocalDate(2027, 3, 2));
      final tape = await projects.addTask(project, 'Tape edges', parentTaskId: paint);
      final rows = await db.select(db.tasks).get();
      final byId = {for (final t in rows) t.id: t};
      expect(
        (byId[paint]!.projectId, byId[paint]!.section, byId[paint]!.dueDate),
        (project, 'home', LocalDate(2027, 3, 2)),
      );
      expect((byId[tape]!.projectId, byId[tape]!.parentTaskId), (project, paint));
      expect(byId[tape]!.sortOrder, greaterThan(byId[paint]!.sortOrder));
      expect(() => projects.addTask(project, ' '), throwsArgumentError);
      expect(() => projects.addTask('nosuchproject01', 'X'), throwsStateError);
    });

    test('deleting a task deletes its subtasks', () async {
      final project = await add('Kitchen');
      final paint = await projects.addTask(project, 'Paint');
      await projects.addTask(project, 'Tape edges', parentTaskId: paint);
      final hang = await projects.addTask(project, 'Hang art');
      await projects.deleteTask(paint);
      final live = await (db.select(db.tasks)..where((t) => t.deleted.equals(false))).get();
      expect([for (final t in live) t.id], [hang]);
    });
  });

  group('deleting a project', () {
    test('deletes its tasks and photos but keeps its materials list', () async {
      final project = await add('Kitchen');
      final other = await add('Deck');
      await projects.addTask(project, 'Paint');
      final keep = await projects.addTask(other, 'Stain');
      await projects.addPhoto(
        project,
        name: 'before.jpg',
        bytes: Uint8List.fromList([1, 2, 3]),
        label: PhotoLabel.before,
      );
      final list = await projects.materialsList(project);
      await projects.delete(project);
      expect(await projects.find(project), isNull);
      final liveTasks = await (db.select(db.tasks)..where((t) => t.deleted.equals(false))).get();
      expect([for (final t in liveTasks) t.id], [keep]);
      expect(await projects.watchPhotos(project).first, isEmpty);
      expect(await ListRepository(db, writer).findList(list), isNotNull);
    });
  });

  group('materials', () {
    test('one list per project, of type home projects, made once', () async {
      final project = await add('Kitchen');
      final id = await projects.materialsList(project);
      expect(id, HomeProjectRepository.materialsListId(project));
      expect(await projects.materialsList(project), id);
      final list = (await ListRepository(db, writer).findList(id))!;
      expect((list.name, list.listType), ('Kitchen materials', ListType.homeProjects));
      expect((await stored(project)).materialsListId, id);
    });

    test('a deleted list is made again', () async {
      final project = await add('Kitchen');
      final id = await projects.materialsList(project);
      await ListRepository(db, writer).deleteList(id);
      expect(await projects.materialsList(project), id);
      expect(await ListRepository(db, writer).findList(id), isNotNull);
    });
  });

  group('photos', () {
    test('are kept with their label, relabelled and removed', () async {
      final project = await add('Kitchen');
      final bytes = Uint8List.fromList(List.generate(64, (i) => i));
      final id = await projects.addPhoto(
        project,
        name: 'kitchen.jpg',
        bytes: bytes,
        label: PhotoLabel.before,
        mimeType: 'image/jpeg',
      );
      var photos = await projects.watchPhotos(project).first;
      expect((photos.single.label, photos.single.size), (PhotoLabel.before, 64));
      expect(await projects.photoBytes(photos.single), bytes);
      await projects.setPhotoLabel(id, PhotoLabel.after);
      photos = await projects.watchPhotos(project).first;
      expect(photos.single.label, PhotoLabel.after);
      await projects.removePhoto(id);
      expect(await projects.watchPhotos(project).first, isEmpty);
    });

    test('must have bytes and be at most 20 MB', () async {
      final project = await add('Kitchen');
      expect(
        () =>
            projects.addPhoto(project, name: 'x.jpg', bytes: Uint8List(0), label: PhotoLabel.other),
        throwsArgumentError,
      );
      expect(
        () => projects.addPhoto(
          project,
          name: 'x.jpg',
          bytes: Uint8List(20 * 1024 * 1024 + 1),
          label: PhotoLabel.other,
        ),
        throwsArgumentError,
      );
    });
  });
}
