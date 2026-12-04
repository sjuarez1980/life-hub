import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  late SyncController sync;
  late ProviderContainer container;

  setUp(() async {
    final auth = await deviceOnlyAuth();
    addTearDown(auth.dispose);
    sync = testSyncController(auth);
    container = ProviderContainer.test(
      overrides: [
        syncControllerProvider.overrideWithValue(sync),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 4, 12)),
      ],
    );
  });

  /// The current value of a stream provider, once it has one.
  Future<T> current<T>(StreamProvider<T> provider) async {
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    return container.read(provider.future);
  }

  test('repositories write through the sync controller of the open planner', () async {
    final id = await container
        .read(taskRepositoryProvider)
        .add(const TasksCompanion(title: Value('Through the engine')));
    final row = await (sync.database.select(sync.database.tasks)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    expect(row.owner, 'testprofile0001');
    expect(container.read(appDatabaseProvider), same(sync.database));
    expect(container.read(localWriterProvider), same(sync.writer));
  });

  test('today and overdue follow the clock', () async {
    expect(container.read(todayProvider), LocalDate(2026, 12, 4));
    final repo = container.read(taskRepositoryProvider);
    await repo.add(TasksCompanion(title: const Value('Late'), dueDate: Value(LocalDate(2026, 12, 3))));
    await repo.add(TasksCompanion(title: const Value('On time'), dueDate: Value(LocalDate(2026, 12, 4))));

    expect((await current(overdueTasksProvider)).map((t) => t.title), ['Late']);
    expect((await current(tasksDueOnProvider(LocalDate(2026, 12, 4)))).map((t) => t.title), [
      'On time',
    ]);
    expect(
      (await current(
        tasksDueBetweenProvider((from: LocalDate(2026, 12, 1), to: LocalDate(2026, 12, 7))),
      )).map((t) => t.title),
      ['Late', 'On time'],
    );
  });

  test('section, project, person and focus providers', () async {
    final repo = container.read(taskRepositoryProvider);
    final id = await repo.add(
      const TasksCompanion(
        title: Value('Plan party'),
        section: Value('family'),
        projectId: Value('projectaaaaaaa1'),
        personId: Value('personaaaaaaaa1'),
      ),
    );
    await repo.setFocus(id, LocalDate(2026, 12, 4));

    for (final provider in [
      tasksBySectionProvider('family'),
      tasksByProjectProvider('projectaaaaaaa1'),
      tasksByPersonProvider('personaaaaaaaa1'),
      focusTasksProvider(LocalDate(2026, 12, 4)),
    ]) {
      expect((await current(provider)).single.id, id, reason: '$provider');
    }
  });

  test('categories and tags', () async {
    await sync.syncNow(); // device-only: the default categories are added
    expect(await current(categoriesProvider), hasLength(10));
    await container.read(tagRepositoryProvider).add('Urgent', color: 'holidays');
    expect((await current(tagsProvider)).single.name, 'Urgent');
  });
}
