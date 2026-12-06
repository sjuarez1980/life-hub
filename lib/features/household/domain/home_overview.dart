import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';

/// How far ahead the overview looks for maintenance.
const overviewMaintenanceDays = 30;

/// The last day of the week [today] is in, for a week starting on
/// [weekStart] (1 = Monday … 7 = Sunday).
LocalDate weekEndOf(LocalDate today, int weekStart) =>
    today.addDays(-((today.weekday - weekStart + 7) % 7)).addDays(6);

/// Projects under way: in progress first, then planned; within each, the
/// nearest target date first (none last), then the board order.
List<HomeProjectRecord> activeProjects(Iterable<HomeProjectRecord> projects) {
  int rank(ProjectStatus s) => s == ProjectStatus.inProgress ? 0 : 1;
  return [
    for (final p in projects)
      if (!p.deleted && (p.status == ProjectStatus.inProgress || p.status == ProjectStatus.planned))
        p,
  ]..sort((a, b) {
    final byStatus = rank(a.status).compareTo(rank(b.status));
    if (byStatus != 0) return byStatus;
    final at = a.targetDate;
    final bt = b.targetDate;
    if (at != bt) {
      if (at == null) return 1;
      if (bt == null) return -1;
      return at.compareTo(bt);
    }
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
  });
}

/// Open Home tasks due by [weekEnd] (overdue ones included), soonest
/// first.
List<TaskRecord> homeTasksDue(Iterable<TaskRecord> tasks, LocalDate weekEnd) =>
    [
      for (final t in tasks)
        if (t.dueDate case final due?
            when !t.deleted &&
                t.status != TaskStatus.completed &&
                t.status != TaskStatus.archived &&
                !due.isAfter(weekEnd))
          t,
    ]..sort((a, b) {
      final byDay = a.dueDate!.compareTo(b.dueDate!);
      if (byDay != 0) return byDay;
      final byTime = (a.dueTime ?? '99').compareTo(b.dueTime ?? '99');
      return byTime != 0 ? byTime : a.title.compareTo(b.title);
    });

/// Maintenance due in the next [overviewMaintenanceDays] days, overdue
/// first (the most overdue at the top).
List<MaintenanceItemRecord> upcomingMaintenance(
  Iterable<MaintenanceItemRecord> items,
  LocalDate today,
) {
  final last = today.addDays(overviewMaintenanceDays);
  return [
    for (final i in items)
      if (i.nextDue case final due? when !i.deleted && !due.isAfter(last)) i,
  ]..sort((a, b) {
    final byDue = a.nextDue!.compareTo(b.nextDue!);
    return byDue != 0 ? byDue : a.name.compareTo(b.name);
  });
}

/// The list types whose items count as household shopping.
const householdShoppingTypes = {ListType.shopping, ListType.homeProjects};

/// A shopping list and what is still to get on it.
typedef ShoppingGroup = ({ListRecord list, List<ListItemRecord> open});

/// The unchecked items on shopping and home project lists, a group per
/// list in the lists' order; lists with nothing left are left out.
List<ShoppingGroup> householdShopping(Iterable<ListRecord> lists, Iterable<ListItemRecord> items) {
  final byList = <String, List<ListItemRecord>>{};
  for (final i in items) {
    if (!i.deleted && !i.checked) byList.putIfAbsent(i.listId, () => []).add(i);
  }
  return [
    for (final l in lists)
      if (!l.deleted &&
          !l.archived &&
          !l.isTemplate &&
          householdShoppingTypes.contains(l.listType) &&
          (byList[l.id]?.isNotEmpty ?? false))
        (
          list: l,
          open: byList[l.id]!
            ..sort((a, b) {
              final byOrder = a.sortOrder.compareTo(b.sortOrder);
              return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
            }),
        ),
  ];
}

/// A routine and the next day it is due.
typedef RoutineOnDay = ({RoutineRecord routine, LocalDate day});

/// Routines (other than daily ones) due after [today] and by [weekEnd]:
/// each with the first day it is due, soonest first.
List<RoutineOnDay> routinesLaterThisWeek(
  Iterable<RoutineRecord> routines,
  Map<String, Set<LocalDate>> doneDays,
  LocalDate today,
  LocalDate weekEnd,
) {
  final out = <RoutineOnDay>[];
  for (final r in routines) {
    if (r.deleted || r.frequency == RoutineFrequency.daily) continue;
    final done = doneDays[r.id] ?? const <LocalDate>{};
    // Monthly and seasonal routines due today are on today's list already.
    if (r.frequency != RoutineFrequency.weekly && isDue(r, today, done)) continue;
    for (var day = today.addDays(1); !day.isAfter(weekEnd); day = day.addDays(1)) {
      if (isDue(r, day, done)) {
        out.add((routine: r, day: day));
        break;
      }
    }
  }
  return out..sort((a, b) {
    final byDay = a.day.compareTo(b.day);
    return byDay != 0 ? byDay : a.routine.name.compareTo(b.routine.name);
  });
}

/// What the Seasonal reminders card shows.
typedef SeasonalReminders = ({
  Season season,
  LocalDate seasonEnd,

  /// Seasonal routines for this season, with whether each is done.
  List<RoutineForDay> routines,

  /// Maintenance due after the next [overviewMaintenanceDays] days but
  /// before the season ends.
  List<MaintenanceItemRecord> laterMaintenance,
});

/// This season's seasonal routines and the maintenance coming due later in
/// the season.
SeasonalReminders seasonalReminders(
  Iterable<RoutineRecord> routines,
  Map<String, Set<LocalDate>> doneDays,
  Iterable<MaintenanceItemRecord> maintenance,
  LocalDate today,
) {
  final season = Season.of(today);
  final end = seasonRangeOf(today).end;
  final soon = today.addDays(overviewMaintenanceDays);
  return (
    season: season,
    seasonEnd: end,
    routines:
        [
          for (final r in routines)
            if (!r.deleted &&
                r.frequency == RoutineFrequency.seasonal &&
                seasonsOf(r).contains(season))
              (routine: r, done: isDoneFor(r, today, doneDays[r.id] ?? const {})),
        ]..sort((a, b) {
          if (a.done != b.done) return a.done ? 1 : -1;
          return a.routine.name.compareTo(b.routine.name);
        }),
    laterMaintenance: [
      for (final i in maintenance)
        if (i.nextDue case final due? when !i.deleted && due.isAfter(soon) && !due.isAfter(end)) i,
    ]..sort((a, b) => a.nextDue!.compareTo(b.nextDue!)),
  );
}
