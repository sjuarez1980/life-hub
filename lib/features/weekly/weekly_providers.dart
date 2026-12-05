import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/data/weekly_plan_repository.dart';

final weeklyPlanRepositoryProvider = Provider<WeeklyPlanRepository>(
  (ref) => WeeklyPlanRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
  ),
);

/// The week the Weekly page shows, as any date in it (so changing the
/// week-start setting keeps the same dates in view). Starts on today.
class ShownWeekController extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.read(todayProvider);

  /// [by] weeks forward (negative for back).
  void step(int by) => state = state.addDays(7 * by);

  void goToThisWeek() => state = ref.read(todayProvider);
}

final shownWeekProvider = NotifierProvider<ShownWeekController, LocalDate>(
  ShownWeekController.new,
);

/// The shown week's seven days, from the planner's week start.
final shownWeekDaysProvider = Provider.autoDispose<List<LocalDate>>(
  (ref) => CalendarLayout.weekDays(
    ref.watch(shownWeekProvider),
    ref.watch(weekStartProvider).weekday,
  ),
);

/// The shown week as a date range.
final shownWeekRangeProvider = Provider.autoDispose<DateRange>((ref) {
  final days = ref.watch(shownWeekDaysProvider);
  return (from: days.first, to: days.last);
});

/// Everything on the calendar in the shown week.
final shownWeekOccurrencesProvider =
    Provider.autoDispose<AsyncValue<List<Occurrence>>>(
      (ref) =>
          ref.watch(occurrencesProvider(ref.watch(shownWeekRangeProvider))),
    );

/// The shown week's plan, or null when nothing is written for it yet.
final shownWeekPlanProvider = StreamProvider.autoDispose<WeeklyPlanRecord?>(
  (ref) => ref
      .watch(weeklyPlanRepositoryProvider)
      .watch(ref.watch(shownWeekRangeProvider).from),
);

/// Open tasks from the week before the shown one: what "Carry forward
/// unfinished" would move.
final unfinishedLastWeekProvider = StreamProvider.autoDispose<List<TaskRecord>>(
  (ref) {
    final start = ref.watch(shownWeekRangeProvider).from;
    return ref
        .watch(taskRepositoryProvider)
        .watchOpenBetween(start.addDays(-7), start.addDays(-1));
  },
);

/// Where carried-forward tasks land: today when today is in the shown
/// week, otherwise the week's first day.
LocalDate carryTarget(DateRange week, LocalDate today) =>
    today.isBefore(week.from) || today.isAfter(week.to) ? week.from : today;

/// The category named "Errands" (any capitalisation), if there is one.
final errandsCategoryProvider = Provider.autoDispose<CategoryRecord?>((ref) {
  final categories = ref.watch(categoriesProvider).value ?? const [];
  return categories
      .where((c) => c.name.trim().toLowerCase() == errandsName.toLowerCase())
      .firstOrNull;
});

const errandsName = 'Errands';

/// Errands for the shown week: tasks in the Errands category due this week
/// or with no date, plus open ones from before (still to run).
final shownWeekErrandsProvider = StreamProvider.autoDispose<List<TaskRecord>>((
  ref,
) {
  final category = ref.watch(errandsCategoryProvider);
  if (category == null) return Stream.value(const []);
  final week = ref.watch(shownWeekRangeProvider);
  return ref
      .watch(taskRepositoryProvider)
      .watchByCategory(category.id)
      .map(
        (tasks) => [
          for (final t in tasks)
            if (t.dueDate == null ||
                (!t.dueDate!.isAfter(week.to) &&
                    (!t.dueDate!.isBefore(week.from) || t.status.isOpen)))
              t,
        ],
      );
});
