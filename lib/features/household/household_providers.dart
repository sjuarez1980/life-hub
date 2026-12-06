import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/household/data/home_project_repository.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

final homeProjectRepositoryProvider = Provider<HomeProjectRepository>(
  (ref) => HomeProjectRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
    files: ref.watch(fileStoreProvider),
  ),
);

/// Every home project.
final homeProjectsProvider = StreamProvider.autoDispose<List<HomeProjectRecord>>(
  (ref) => ref.watch(homeProjectRepositoryProvider).watchProjects(),
);

final homeProjectProvider = StreamProvider.autoDispose.family<HomeProjectRecord?, String>(
  (ref, id) => ref.watch(homeProjectRepositoryProvider).watchProject(id),
);

/// A project's tasks and subtasks, in their order.
final projectTasksProvider = StreamProvider.autoDispose.family<List<TaskRecord>, String>(
  (ref, id) => ref.watch(taskRepositoryProvider).watchByProject(id),
);

/// Every Home-section task, for the progress of each project in the list
/// and on the board.
final homeTasksProvider = StreamProvider.autoDispose<List<TaskRecord>>(
  (ref) => ref.watch(taskRepositoryProvider).watchBySection(HomeProjectRepository.section),
);

/// Each project's progress, by project id (projects with no tasks are
/// missing).
final projectProgressProvider = Provider.autoDispose<Map<String, ProjectProgress>>((ref) {
  final byProject = <String, List<TaskRecord>>{};
  for (final t in ref.watch(homeTasksProvider).value ?? const <TaskRecord>[]) {
    if (t.projectId case final id?) byProject.putIfAbsent(id, () => []).add(t);
  }
  return {for (final e in byProject.entries) e.key: ProjectProgress.of(e.value)};
});

/// A project's photos, oldest first.
final projectPhotosProvider = StreamProvider.autoDispose.family<List<ProjectPhotoRecord>, String>(
  (ref, id) => ref.watch(homeProjectRepositoryProvider).watchPhotos(id),
);

/// A photo's bytes, by photo id (kept on this device or downloaded once); null when they can't
/// be fetched right now.
final projectPhotoBytesProvider = FutureProvider.autoDispose.family<Uint8List?, String>((
  ref,
  id,
) async {
  final repo = ref.read(homeProjectRepositoryProvider);
  final db = ref.read(appDatabaseProvider);
  final photo = await (db.select(
    db.projectPhotos,
  )..where((p) => p.id.equals(id))).getSingleOrNull();
  return photo == null ? null : repo.photoBytes(photo);
});

/// The Home page's view: a list or a board.
enum ProjectView { list, board }

/// The Home page's chosen view and list grouping, kept while the app runs.
class ProjectViewController extends Notifier<(ProjectView, ProjectGrouping)> {
  @override
  (ProjectView, ProjectGrouping) build() => (ProjectView.list, ProjectGrouping.area);

  void show(ProjectView view) => state = (view, state.$2);

  void groupBy(ProjectGrouping grouping) => state = (state.$1, grouping);
}

final projectViewProvider = NotifierProvider<ProjectViewController, (ProjectView, ProjectGrouping)>(
  ProjectViewController.new,
);
