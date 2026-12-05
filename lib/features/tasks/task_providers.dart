import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/tasks/data/category_repository.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';

/// Repositories: read the local database, write through the sync engine.
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
    clock: ref.watch(clockProvider),
  ),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
  ),
);

final tagRepositoryProvider = Provider<TagRepository>(
  (ref) => TagRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
  ),
);

/// Today on this device (from [clockProvider]).
final todayProvider = Provider<LocalDate>(
  (ref) => LocalDate.today(ref.watch(clockProvider)),
);

final categoriesProvider = StreamProvider.autoDispose<List<CategoryRecord>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

/// The category with this name (any capitalisation), if there is one.
/// Errands and Calls sections find their tasks this way.
final categoryNamedProvider = Provider.autoDispose
    .family<CategoryRecord?, String>((ref, name) {
      final categories = ref.watch(categoriesProvider).value ?? const [];
      final wanted = name.trim().toLowerCase();
      return categories
          .where((c) => c.name.trim().toLowerCase() == wanted)
          .firstOrNull;
    });

/// Open tasks with no date in a category (errands or calls to do some day).
final undatedOpenInCategoryProvider = StreamProvider.autoDispose
    .family<List<TaskRecord>, String>(
      (ref, categoryId) => ref
          .watch(taskRepositoryProvider)
          .watchByCategory(categoryId)
          .map(
            (tasks) => [
              for (final t in tasks)
                if (t.dueDate == null && t.status.isOpen) t,
            ],
          ),
    );

final tagsProvider = StreamProvider.autoDispose<List<TagRecord>>(
  (ref) => ref.watch(tagRepositoryProvider).watchAll(),
);

final allTasksProvider = StreamProvider.autoDispose<List<TaskRecord>>(
  (ref) => ref.watch(taskRepositoryProvider).watchAll(),
);

final taskProvider = StreamProvider.autoDispose.family<TaskRecord?, String>(
  (ref, id) => ref.watch(taskRepositoryProvider).watch(id),
);

final tasksDueOnProvider =
    StreamProvider.autoDispose.family<List<TaskRecord>, LocalDate>(
      (ref, date) => ref.watch(taskRepositoryProvider).watchDueOn(date),
    );

/// Tasks due in a date range, both ends included.
final tasksDueBetweenProvider = StreamProvider.autoDispose
    .family<List<TaskRecord>, ({LocalDate from, LocalDate to})>(
      (ref, range) =>
          ref.watch(taskRepositoryProvider).watchDueBetween(range.from, range.to),
    );

/// Open tasks due before today.
final overdueTasksProvider = StreamProvider.autoDispose<List<TaskRecord>>(
  (ref) => ref.watch(taskRepositoryProvider).watchOverdue(ref.watch(todayProvider)),
);

final focusTasksProvider =
    StreamProvider.autoDispose.family<List<TaskRecord>, LocalDate>(
      (ref, date) => ref.watch(taskRepositoryProvider).watchFocus(date),
    );

final tasksBySectionProvider =
    StreamProvider.autoDispose.family<List<TaskRecord>, String>(
      (ref, section) => ref.watch(taskRepositoryProvider).watchBySection(section),
    );

final tasksByProjectProvider =
    StreamProvider.autoDispose.family<List<TaskRecord>, String>(
      (ref, id) => ref.watch(taskRepositoryProvider).watchByProject(id),
    );

final tasksByPersonProvider =
    StreamProvider.autoDispose.family<List<TaskRecord>, String>(
      (ref, id) => ref.watch(taskRepositoryProvider).watchByPerson(id),
    );
