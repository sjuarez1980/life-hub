import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// Wednesday 9 December 2026, 9 AM: winter; the week (from Sunday) is
/// Dec 6 to 12.
final overviewNow = DateTime(2026, 12, 9, 9);
final overviewToday = LocalDate(2026, 12, 9);

/// The ids the seed made, for tests to check against.
class OverviewSeedIds {
  String? hallway;
  String? overdueTask;
  String? filter;
  String? screws;
  String? dishes;
  String? hardware;
  String? picked;
}

/// A typical household for the overview: two active projects (one with
/// tasks due this week), maintenance overdue, soon and later this season,
/// a hardware shopping list, and daily, weekly, monthly and seasonal
/// routines. One write per step: the app's live queries must catch up
/// between writes in a widget test.
List<Future<void> Function(ProviderContainer)> overviewSeed(OverviewSeedIds ids) {
  final today = overviewToday;
  HomeProjectRepositoryShortcut projects(ProviderContainer c) => HomeProjectRepositoryShortcut(c);
  return [
    (c) async => ids.hallway = await c
        .read(homeProjectRepositoryProvider)
        .add(
          const HomeProjectsCompanion(
            name: Value('Repaint the hallway'),
            area: Value('Hallway'),
            status: Value(ProjectStatus.inProgress),
          ),
        ),
    (c) async =>
        ids.overdueTask = await projects(c)
            .addTask(ids.hallway!, 'Tape the trim', due: today.addDays(-6)),
    (c) => projects(c).addTask(ids.hallway!, 'Buy paint', due: today),
    (c) => projects(c).addTask(ids.hallway!, 'Second coat', due: today.addDays(2)),
    (c) => projects(c).addTask(ids.hallway!, 'Hang pictures', due: today.addDays(10)),
    (c) => c
        .read(homeProjectRepositoryProvider)
        .add(
          const HomeProjectsCompanion(
            name: Value('Build a deck'),
            area: Value('Backyard'),
            status: Value(ProjectStatus.planned),
          ),
        ),
    (c) async => ids.filter = await c
        .read(maintenanceRepositoryProvider)
        .add(
          MaintenanceItemsCompanion(
            name: const Value('Replace furnace filter'),
            intervalCount: const Value(3),
            nextDue: Value(today.addDays(-4)),
          ),
        ),
    (c) => c
        .read(maintenanceRepositoryProvider)
        .add(
          MaintenanceItemsCompanion(
            name: const Value('Test smoke detectors'),
            intervalCount: const Value(6),
            nextDue: Value(today.addDays(11)),
          ),
        ),
    (c) => c
        .read(maintenanceRepositoryProvider)
        .add(
          MaintenanceItemsCompanion(
            name: const Value('Radon test'),
            intervalUnit: const Value(IntervalUnit.years),
            nextDue: Value(LocalDate(2027, 2, 1)),
          ),
        ),
    (c) async => ids.hardware = await c
        .read(listRepositoryProvider)
        .addList('Hardware store', type: ListType.shopping),
    (c) async => ids.screws = await c
        .read(listRepositoryProvider)
        .addItem('Wood screws', listId: ids.hardware, quantity: '1 box'),
    (c) => c.read(listRepositoryProvider).addItem('Caulk', listId: ids.hardware),
    (c) async => ids.dishes = await c
        .read(routineRepositoryProvider)
        .add(const RoutinesCompanion(name: Value('Run the dishwasher'), area: Value('Kitchen'))),
    (c) => c
        .read(routineRepositoryProvider)
        .add(
          const RoutinesCompanion(
            name: Value('Take out the trash'),
            frequency: Value(RoutineFrequency.weekly),
            days: Value([4]),
          ),
        ),
    (c) => c
        .read(routineRepositoryProvider)
        .add(
          const RoutinesCompanion(
            name: Value('Deep clean bathroom'),
            area: Value('Bathroom'),
            frequency: Value(RoutineFrequency.monthly),
            dayOfMonth: Value(11),
          ),
        ),
    (c) => c
        .read(routineRepositoryProvider)
        .add(
          const RoutinesCompanion(
            name: Value('Vacuum furnace vents'),
            frequency: Value(RoutineFrequency.seasonal),
            seasons: Value(['winter']),
          ),
        ),
    // A task done is left out of the list.
    (c) async =>
        ids.picked = await projects(c).addTask(ids.hallway!, 'Pick colors', due: today.addDays(-1)),
    (c) => c.read(taskRepositoryProvider).setStatus(ids.picked!, TaskStatus.completed),
  ];
}

/// Shorthand for adding project tasks in the seed.
class HomeProjectRepositoryShortcut {
  HomeProjectRepositoryShortcut(this._c);

  final ProviderContainer _c;

  Future<String> addTask(String projectId, String title, {LocalDate? due}) =>
      _c.read(homeProjectRepositoryProvider).addTask(projectId, title, dueDate: due);
}
