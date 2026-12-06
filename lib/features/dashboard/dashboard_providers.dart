import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/family/domain/family_hub.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/lists/lists_providers.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';

/// The day the Dashboard is about (today unless another is picked in the
/// header). Kept while the app runs.
class DashboardDateController extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.read(todayProvider);

  void show(LocalDate day) => state = day;

  void goToToday() => state = ref.read(todayProvider);
}

final dashboardDateProvider = NotifierProvider<DashboardDateController, LocalDate>(
  DashboardDateController.new,
);

/// The planner settings, or the defaults while they load.
final dashboardSettingsProvider = Provider.autoDispose<PlannerSettings>(
  (ref) => ref.watch(plannerSettingsProvider).value ?? const PlannerSettings(),
);

/// Open tasks due on the Dashboard's day: the "Tasks Today" count.
final dashboardTasksDueProvider = Provider.autoDispose<AsyncValue<List<TaskRecord>>>(
  (ref) => ref
      .watch(tasksDueOnProvider(ref.watch(dashboardDateProvider)))
      .whenData((tasks) => [
            for (final t in tasks)
              if (t.status.isOpen) t,
          ]),
);

/// How far ahead "Upcoming Events" looks, the Dashboard's day included.
const upcomingEventDays = 7;

/// Events (not tasks or holidays) in the 7 days from the Dashboard's day,
/// one per occurrence.
final dashboardUpcomingEventsProvider = Provider.autoDispose<AsyncValue<List<Occurrence>>>((ref) {
  final from = ref.watch(dashboardDateProvider);
  return ref
      .watch(occurrencesProvider((from: from, to: from.addDays(upcomingEventDays - 1))))
      .whenData((all) => [
            for (final o in all)
              if (o.kind == OccurrenceKind.event) o,
          ]);
});

/// Family activities (events for someone in the family or in the Family
/// category, and birthdays) in the 7 days from the Dashboard's day.
final dashboardFamilyActivitiesProvider = Provider.autoDispose<AsyncValue<List<Occurrence>>>((ref) {
  final from = ref.watch(dashboardDateProvider);
  final colors = ref.watch(categoryColorsProvider);
  return ref
      .watch(occurrencesProvider((from: from, to: from.addDays(upcomingEventDays - 1))))
      .whenData((all) => familyActivitiesIn(all, colors));
});

/// The seven days of the week the Dashboard's day is in.
final dashboardWeekDaysProvider = Provider.autoDispose<List<LocalDate>>(
  (ref) => CalendarLayout.weekDays(
    ref.watch(dashboardDateProvider),
    ref.watch(weekStartProvider).weekday,
  ),
);

/// Everything on the calendar that week.
final dashboardWeekOccurrencesProvider = Provider.autoDispose<AsyncValue<List<Occurrence>>>((ref) {
  final days = ref.watch(dashboardWeekDaysProvider);
  return ref.watch(occurrencesProvider((from: days.first, to: days.last)));
});

/// That week's plan (top priorities), or null when nothing is written.
final dashboardWeekPlanProvider = StreamProvider.autoDispose<WeeklyPlanRecord?>(
  (ref) => ref
      .watch(weeklyPlanRepositoryProvider)
      .watch(ref.watch(dashboardWeekDaysProvider).first),
);

/// The active grocery list's id (the list may not exist yet: it is made
/// the first time an item is added).
final dashboardGroceryListIdProvider = Provider.autoDispose<String>(
  (ref) => ListRepository.activeGroceryId(ref.watch(localWriterProvider).ownerId),
);

/// The active grocery list's items.
final dashboardGroceryItemsProvider = Provider.autoDispose<AsyncValue<List<ListItemRecord>>>(
  (ref) => ref.watch(listItemsProvider(ref.watch(dashboardGroceryListIdProvider))),
);
