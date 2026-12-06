import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// How the calendar shows its dates.
enum CalendarView {
  month('Month'),
  week('Week'),
  agenda('Agenda');

  const CalendarView(this.label);

  final String label;
}

/// The calendar's filter chips. None chosen means everything ("All").
enum CalendarFilter {
  family('Family', PlannerCategory.family),
  work('Work', PlannerCategory.work),
  school('School', PlannerCategory.school),
  sports('Sports', PlannerCategory.sports),
  appointments('Appointments', PlannerCategory.appointments),
  personal('Personal', PlannerCategory.personal),
  holidays('Holidays', PlannerCategory.holidays),
  tasks('Tasks', null);

  const CalendarFilter(this.label, this.category);

  final String label;

  /// The category it shows; null for [tasks].
  final PlannerCategory? category;

  /// Whether [occurrence], whose category is [category], passes this filter.
  /// Category filters match events and tasks in that category; Holidays
  /// also matches the US holidays; Tasks matches every dated task.
  bool matches(
    Occurrence occurrence,
    PlannerCategory? category,
  ) => switch (this) {
    tasks => occurrence.kind == OccurrenceKind.task,
    holidays =>
      occurrence.kind == OccurrenceKind.holiday ||
          category == PlannerCategory.holidays,
    _ => occurrence.kind != OccurrenceKind.holiday && category == this.category,
  };

  /// [occurrences] that pass any of [filters] (all of them when empty).
  static List<Occurrence> apply(
    List<Occurrence> occurrences,
    Set<CalendarFilter> filters,
    PlannerCategory? Function(Occurrence) categoryOf,
  ) {
    if (filters.isEmpty) return occurrences;
    return [
      for (final o in occurrences)
        if (filters.any((f) => f.matches(o, categoryOf(o)))) o,
    ];
  }
}

/// What the calendar page is showing.
class CalendarViewState {
  const CalendarViewState({
    required this.focused,
    required this.selected,
    this.view = CalendarView.month,
    this.filters = const {},
  });

  /// The date the view is built around: month view shows its month, week
  /// view its week.
  final LocalDate focused;

  /// The day whose agenda is shown.
  final LocalDate selected;

  final CalendarView view;
  final Set<CalendarFilter> filters;

  CalendarViewState copyWith({
    LocalDate? focused,
    LocalDate? selected,
    CalendarView? view,
    Set<CalendarFilter>? filters,
  }) => CalendarViewState(
    focused: focused ?? this.focused,
    selected: selected ?? this.selected,
    view: view ?? this.view,
    filters: filters ?? this.filters,
  );
}

/// The calendar page's view: which month or week, the selected day, the
/// view and the filters. Kept while the app runs, so leaving the page and
/// coming back shows the same place.
class CalendarViewController extends Notifier<CalendarViewState> {
  @override
  CalendarViewState build() {
    final today = ref.read<LocalDate>(todayProvider);
    return CalendarViewState(focused: today, selected: today);
  }

  /// One month or week (by the current view) earlier or later.
  void step(int by) {
    final focused = state.view == CalendarView.week
        ? state.focused.addDays(7 * by)
        : CalendarLayout.addMonthsKeepingDay(state.focused, by);
    state = state.copyWith(focused: focused, selected: focused);
  }

  void goToToday() {
    final today = ref.read<LocalDate>(todayProvider);
    state = state.copyWith(focused: today, selected: today);
  }

  void select(LocalDate day) =>
      state = state.copyWith(selected: day, focused: day);

  void setView(CalendarView view) => state = state.copyWith(view: view);

  /// Turns [filter] on or off.
  void toggle(CalendarFilter filter) {
    final next = {...state.filters};
    if (!next.remove(filter)) next.add(filter);
    state = state.copyWith(filters: next);
  }

  /// "All": no filters.
  void showAll() => state = state.copyWith(filters: const {});
}

final calendarViewProvider =
    NotifierProvider<CalendarViewController, CalendarViewState>(
      CalendarViewController.new,
    );

/// The week start from settings (Sunday until loaded or chosen).
final weekStartProvider = Provider.autoDispose<WeekStart>(
  (ref) =>
      ref.watch(plannerSettingsProvider).value?.weekStart ?? WeekStart.sunday,
);

/// Each category id's theme color, for dots and filters.
final categoryColorsProvider =
    Provider.autoDispose<Map<String, PlannerCategory>>((ref) {
      final byName = PlannerCategory.values.asNameMap();
      return {
        for (final c
            in ref.watch(categoriesProvider).value ?? const <CategoryRecord>[])
          if (byName[c.color] != null) c.id: byName[c.color]!,
      };
    });

/// The category of [occurrence] given [colors] (holidays are Holidays,
/// birthdays Family, maintenance Home).
PlannerCategory? categoryOf(
  Occurrence occurrence,
  Map<String, PlannerCategory> colors,
) => switch (occurrence.kind) {
  OccurrenceKind.holiday => PlannerCategory.holidays,
  OccurrenceKind.birthday => PlannerCategory.family,
  OccurrenceKind.maintenance => PlannerCategory.home,
  _ => colors[occurrence.category],
};

/// The days [state]'s view covers.
DateRange rangeOf(CalendarViewState state, int weekStart) {
  if (state.view == CalendarView.week) {
    final days = CalendarLayout.weekDays(state.focused, weekStart);
    return (from: days.first, to: days.last);
  }
  final days = CalendarLayout.monthGridDays(state.focused, weekStart);
  return (from: days.first, to: days.last);
}

/// One calendar built from the Monthly page's parts: its own view state
/// (month, selected day, view) and its own filters. The Monthly page is
/// [CalendarScope.main]; the Family Calendar is another.
class CalendarScope {
  const CalendarScope({required this.view, required this.filter});

  final NotifierProvider<CalendarViewController, CalendarViewState> view;

  /// This calendar's filters, applied to everything in a range.
  final List<Occurrence> Function(WidgetRef ref, List<Occurrence> all) filter;

  /// The Monthly page: its category chips.
  static final main = CalendarScope(view: calendarViewProvider, filter: _mainFilter);

  static List<Occurrence> _mainFilter(WidgetRef ref, List<Occurrence> all) {
    final filters = ref.watch(calendarViewProvider.select((s) => s.filters));
    final colors = ref.watch(categoryColorsProvider);
    return CalendarFilter.apply(all, filters, (o) => categoryOf(o, colors));
  }

  /// What [ref]'s calendar shows in its current view, filtered.
  AsyncValue<List<Occurrence>> visible(WidgetRef ref) {
    final state = ref.watch(view);
    final range = rangeOf(state, ref.watch(weekStartProvider).weekday);
    return ref.watch(occurrencesProvider(range)).whenData((all) => filter(ref, all));
  }
}
