import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// Reads and changes home projects, their tasks, photos and materials list.
/// Reads come only from the local database; changes go through
/// [LocalWriter], so they sync.
class HomeProjectRepository {
  HomeProjectRepository(this._db, this._writer, {FileStore? files})
    : _files = files ?? FileStore(_db, (_, _, _) async => null);

  final AppDatabase _db;
  final LocalWriter _writer;
  final FileStore _files;

  static const photosCollection = 'project_photos';
  static const _fileField = 'file';
  static const maxPhotoBytes = 20 * 1024 * 1024;

  /// The section a project's tasks belong to.
  static const section = 'home';

  /// The id of [projectId]'s materials list, worked out from the project so
  /// two devices that start it make the same list.
  static String materialsListId(String projectId) => derivedId('project-materials:$projectId');

  // Projects

  /// Every project, by status column order, then name.
  Stream<List<HomeProjectRecord>> watchProjects() =>
      (_db.select(_db.homeProjects)
            ..where((p) => p.deleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.asc(p.sortOrder),
              (p) => OrderingTerm.asc(p.name),
              (p) => OrderingTerm.asc(p.id),
            ]))
          .watch();

  Stream<HomeProjectRecord?> watchProject(String id) => (_db.select(
    _db.homeProjects,
  )..where((p) => p.id.equals(id) & p.deleted.equals(false))).watchSingleOrNull();

  Future<HomeProjectRecord?> find(String id) => (_db.select(
    _db.homeProjects,
  )..where((p) => p.id.equals(id) & p.deleted.equals(false))).getSingleOrNull();

  /// Adds a project at the end of its status column and returns its id.
  /// Needs a name; the target date can't be before the start.
  Future<String> add(HomeProjectsCompanion values) => _writer.transaction(() async {
    final name = values.name.present ? values.name.value.trim() : '';
    if (name.isEmpty) throw ArgumentError('A project needs a name.');
    _checkDates(
      values.startDate.present ? values.startDate.value : null,
      values.targetDate.present ? values.targetDate.value : null,
    );
    _checkBudget(values.budgetCents.present ? values.budgetCents.value : null);
    final status = values.status.present ? values.status.value : ProjectStatus.idea;
    return _writer.insert(
      _db.homeProjects,
      values.copyWith(
        name: Value(name),
        status: Value(status),
        sortOrder: Value(await _endOf(status)),
      ),
    );
  });

  /// Changes some fields of a project.
  Future<void> edit(String id, HomeProjectsCompanion changes) async {
    final project = await _project(id);
    if (changes.name.present && changes.name.value.trim().isEmpty) {
      throw ArgumentError('A project needs a name.');
    }
    _checkDates(
      changes.startDate.present ? changes.startDate.value : project.startDate,
      changes.targetDate.present ? changes.targetDate.value : project.targetDate,
    );
    if (changes.budgetCents.present) _checkBudget(changes.budgetCents.value);
    await _writer.update(
      _db.homeProjects,
      id,
      changes.name.present ? changes.copyWith(name: Value(changes.name.value.trim())) : changes,
    );
  }

  /// Moves a project to [status] (a board move), at the end of that
  /// column. Moving within its own column changes nothing.
  Future<void> moveTo(String id, ProjectStatus status) => _writer.transaction(() async {
    final project = await _project(id);
    if (project.status == status) return;
    await _writer.update(
      _db.homeProjects,
      id,
      HomeProjectsCompanion(status: Value(status), sortOrder: Value(await _endOf(status))),
    );
  });

  /// Deletes a project with its tasks and photos. Its materials list stays
  /// in Lists.
  Future<void> delete(String id) => _writer.transaction(() async {
    final tasks = await (_db.select(
      _db.tasks,
    )..where((t) => t.projectId.equals(id) & t.deleted.equals(false))).get();
    for (final t in tasks) {
      await _writer.delete(_db.tasks, t.id);
    }
    final photos = await (_db.select(
      _db.projectPhotos,
    )..where((p) => p.projectId.equals(id) & p.deleted.equals(false))).get();
    for (final p in photos) {
      await removePhoto(p.id);
    }
    await _writer.delete(_db.homeProjects, id);
  });

  Future<double> _endOf(ProjectStatus status) async {
    final last =
        await (_db.selectOnly(_db.homeProjects)
              ..addColumns([_db.homeProjects.sortOrder.max()])
              ..where(
                _db.homeProjects.deleted.equals(false) &
                    _db.homeProjects.status.equals(status.wire),
              ))
            .map((row) => row.read(_db.homeProjects.sortOrder.max()))
            .getSingle();
    return (last ?? 0) + 1;
  }

  Future<HomeProjectRecord> _project(String id) async {
    final project = await find(id);
    if (project == null) throw StateError('No project $id.');
    return project;
  }

  static void _checkDates(LocalDate? start, LocalDate? target) {
    if (start != null && target != null && target.isBefore(start)) {
      throw ArgumentError('The target date is before the start.');
    }
  }

  static void _checkBudget(int? cents) {
    if (cents != null && cents < 0) throw ArgumentError('A budget can’t be negative.');
  }

  // Tasks

  /// Adds a task to project [projectId] (a subtask of [parentTaskId] when
  /// given) and returns its id. It is an ordinary task in the Home section,
  /// so it shows in the Daily and Weekly pages once it has a date.
  Future<String> addTask(
    String projectId,
    String title, {
    String? parentTaskId,
    LocalDate? dueDate,
  }) => _writer.transaction(() async {
    if (title.trim().isEmpty) throw ArgumentError('A task needs a title.');
    await _project(projectId);
    final last =
        await (_db.selectOnly(_db.tasks)
              ..addColumns([_db.tasks.sortOrder.max()])
              ..where(_db.tasks.deleted.equals(false) & _db.tasks.projectId.equals(projectId)))
            .map((row) => row.read(_db.tasks.sortOrder.max()))
            .getSingle();
    return _writer.insert(
      _db.tasks,
      TasksCompanion(
        title: Value(title.trim()),
        projectId: Value(projectId),
        parentTaskId: Value(parentTaskId),
        section: const Value(section),
        dueDate: Value(dueDate),
        sortOrder: Value((last ?? 0) + 1),
      ),
    );
  });

  /// Deletes a project task and its subtasks.
  Future<void> deleteTask(String id) => _writer.transaction(() async {
    final children = await (_db.select(
      _db.tasks,
    )..where((t) => t.parentTaskId.equals(id) & t.deleted.equals(false))).get();
    for (final c in children) {
      if (c.id != id) await deleteTask(c.id);
    }
    await _writer.delete(_db.tasks, id);
  });

  // Materials

  /// The project's materials list (a list of type home projects in Lists),
  /// made now if it has none, and its id.
  Future<String> materialsList(String projectId) => _writer.transaction(() async {
    final project = await _project(projectId);
    final current = project.materialsListId;
    if (current != null) {
      final list = await (_db.select(
        _db.plannerLists,
      )..where((l) => l.id.equals(current) & l.deleted.equals(false))).getSingleOrNull();
      if (list != null) return current;
    }
    final id = materialsListId(projectId);
    await _writer.put(
      _db.plannerLists,
      id,
      PlannerListsCompanion(
        name: Value(_listName(project.name)),
        listType: const Value(ListType.homeProjects),
      ),
      clientUpdated: generatedRecordTime,
    );
    if (current != id) {
      await _writer.update(
        _db.homeProjects,
        projectId,
        HomeProjectsCompanion(materialsListId: Value(id)),
      );
    }
    return id;
  });

  static String _listName(String project) {
    final name = '$project materials';
    return name.length > 200 ? name.substring(0, 200) : name;
  }

  // Photos

  /// A project's photos, oldest first.
  Stream<List<ProjectPhotoRecord>> watchPhotos(String projectId) =>
      (_db.select(_db.projectPhotos)
            ..where((p) => p.projectId.equals(projectId) & p.deleted.equals(false))
            ..orderBy([(p) => OrderingTerm.asc(p.clientUpdated), (p) => OrderingTerm.asc(p.id)]))
          .watch();

  /// Adds a photo, kept on this device at once and uploaded (as a
  /// protected file) when the device syncs. Up to 20 MB.
  Future<String> addPhoto(
    String projectId, {
    required String name,
    required Uint8List bytes,
    required PhotoLabel label,
    String? mimeType,
  }) async {
    if (bytes.isEmpty) throw ArgumentError('The photo is empty.');
    if (bytes.length > maxPhotoBytes) throw ArgumentError('Photos can be up to 20 MB.');
    final clean = name.trim().isEmpty ? 'photo.jpg' : name.trim();
    return _writer.transaction(() async {
      final id = await _writer.insert(
        _db.projectPhotos,
        ProjectPhotosCompanion(
          projectId: Value(projectId),
          label: Value(label),
          name: Value(clean.length > 255 ? clean.substring(0, 255) : clean),
          mimeType: Value(mimeType),
          size: Value(bytes.length),
        ),
      );
      await _writer.attachFile(
        _db.projectPhotos,
        id,
        field: _fileField,
        fileName: clean,
        bytes: bytes,
      );
      await _files.keep(photosCollection, id, _fileField, bytes);
      return id;
    });
  }

  Future<void> setPhotoLabel(String id, PhotoLabel label) =>
      _writer.update(_db.projectPhotos, id, ProjectPhotosCompanion(label: Value(label)));

  Future<void> removePhoto(String id) async {
    await _writer.delete(_db.projectPhotos, id);
    await _files.forget(photosCollection, id);
  }

  /// The photo's bytes (kept here, or downloaded once); null when they
  /// can't be fetched right now.
  Future<Uint8List?> photoBytes(ProjectPhotoRecord photo) =>
      _files.read(photosCollection, photo.id, _fileField, photo.file);
}
