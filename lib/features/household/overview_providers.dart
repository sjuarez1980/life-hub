import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/household/domain/home_overview.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// The last day of this week, from the week start in Settings.
final overviewWeekEndProvider = Provider.autoDispose<LocalDate>((ref) {
  final start = ref.watch(plannerSettingsProvider).value?.weekStart ?? WeekStart.sunday;
  return weekEndOf(ref.watch(todayProvider), start.weekday);
});

/// Projects under way, in progress first.
final activeProjectsProvider = Provider.autoDispose<List<HomeProjectRecord>?>(
  (ref) => switch (ref.watch(homeProjectsProvider).value) {
    null => null,
    final all => activeProjects(all),
  },
);

/// Open Home tasks due by the end of this week, overdue included.
final homeTasksDueProvider = Provider.autoDispose<List<TaskRecord>?>(
  (ref) => switch (ref.watch(homeTasksProvider).value) {
    null => null,
    final all => homeTasksDue(all, ref.watch(overviewWeekEndProvider)),
  },
);

/// Maintenance due in the next 30 days, overdue first.
final upcomingMaintenanceProvider = Provider.autoDispose<List<MaintenanceItemRecord>?>(
  (ref) => switch (ref.watch(maintenanceItemsProvider).value) {
    null => null,
    final all => upcomingMaintenance(all, ref.watch(todayProvider)),
  },
);

final _listsProvider = StreamProvider.autoDispose<List<ListRecord>>(
  (ref) => ref.watch(listRepositoryProvider).watchLists(),
);

final _openItemsProvider = StreamProvider.autoDispose<List<ListItemRecord>>(
  (ref) => ref.watch(listRepositoryProvider).watchOpenItems(),
);

/// What is still to buy on shopping and home project lists.
final householdShoppingProvider = Provider.autoDispose<List<ShoppingGroup>?>((ref) {
  final lists = ref.watch(_listsProvider).value;
  final items = ref.watch(_openItemsProvider).value;
  if (lists == null || items == null) return null;
  return householdShopping(lists, items);
});

/// Routines (not daily ones) due later this week.
final routinesThisWeekProvider = Provider.autoDispose<List<RoutineOnDay>>(
  (ref) => routinesLaterThisWeek(
    ref.watch(routinesProvider).value ?? const [],
    ref.watch(routineDoneDaysProvider),
    ref.watch(todayProvider),
    ref.watch(overviewWeekEndProvider),
  ),
);

/// This season's seasonal routines and maintenance due later in it.
final seasonalRemindersProvider = Provider.autoDispose<SeasonalReminders>(
  (ref) => seasonalReminders(
    ref.watch(routinesProvider).value ?? const [],
    ref.watch(routineDoneDaysProvider),
    ref.watch(maintenanceItemsProvider).value ?? const [],
    ref.watch(todayProvider),
  ),
);
