import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/card_columns.dart';
import 'package:life_hub/app/widgets/coming_later_card.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/daily/daily_providers.dart';
import 'package:life_hub/features/daily/daily_sections.dart';
import 'package:life_hub/features/daily/daily_task_row.dart';
import 'package:life_hub/features/daily/day_schedule_view.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/household/routine_views.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Daily page: the day's header (date, intention, how much is done), a
/// time-block schedule, and the day's sections (from yesterday, top
/// priorities, tasks, calls, errands, meals, wellness, notes, reminders).
///
/// Expanded: the schedule beside the sections in two columns. Medium: the
/// schedule beside one column of sections. Compact: everything in one
/// scrolling list; tasks get a "Schedule…" action instead of dragging.
/// See [DailyPage.layoutFor].
class DailyPage extends ConsumerWidget {
  const DailyPage({super.key});

  static const schedule = 'Schedule';

  /// How the page lays out in [width] (its own width, without the
  /// navigation menu).
  static WindowSize layoutFor(double width) {
    if (width < Breakpoints.medium) return WindowSize.compact;
    const wide =
        AppSizes.dailyScheduleWidth +
        AppSizes.agendaPanelWidth * 2 +
        AppSpacing.md * 2 +
        AppSpacing.lg * 2;
    return width >= wide ? WindowSize.expanded : WindowSize.medium;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeader(section: AppSection.daily),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _Body(size: layoutFor(constraints.maxWidth)),
        ),
      ),
    ],
  );
}

class _Body extends ConsumerWidget {
  const _Body({required this.size});

  final WindowSize size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDayProvider);
    final today = ref.watch(todayProvider);
    final note = ref.watch(shownDayNoteProvider).value;
    final sections = ref.watch(shownDaySectionsProvider);
    final fromYesterday = ref.watch(fromYesterdayProvider).value ?? const [];
    final reminders = ref.watch(remindersForShownDayProvider).value ?? const [];
    final hasRoutines = ref.watch(routinesProvider).value?.isNotEmpty ?? false;
    final compact = size == WindowSize.compact;
    final pad = compact ? AppSpacing.md : AppSpacing.lg;
    final wide = !compact;

    final scheduleCard = PlannerCard(
      title: DailyPage.schedule,
      icon: Icons.schedule,
      child: _Schedule(draggable: wide),
    );
    final cards = <Widget>[
      if (reminders.isNotEmpty) RemindersForTodayCard(reminders: reminders),
      if (fromYesterday.isNotEmpty)
        FromYesterdayCard(tasks: fromYesterday, day: day),
      DailyTasksCard(
        title: DailySections.focus,
        icon: Icons.star_outline,
        tone: PlannerCardTone.blush,
        tasks: sections.focus,
        day: day,
        empty: DailySections.focusEmpty,
        draggable: wide,
      ),
      DailyTasksCard(
        title: DailySections.checklist,
        icon: Icons.checklist,
        tasks: sections.checklist,
        day: day,
        empty: DailySections.checklistEmpty,
        draggable: wide,
        action: PlannerCardAction(
          label: DailySections.addTask,
          onPressed: () => showTaskEditor(context, due: day),
        ),
      ),
      if (compact) scheduleCard,
      NamedCategoryCard(
        title: DailySections.calls,
        categoryName: callsName,
        categoryColor: PlannerCategory.personal,
        categoryIcon: 'call',
        icon: Icons.call_outlined,
        tasks: sections.calls,
        day: day,
        draggable: wide,
      ),
      NamedCategoryCard(
        title: DailySections.errands,
        categoryName: errandsName,
        categoryColor: PlannerCategory.home,
        categoryIcon: 'shopping_bag',
        icon: Icons.shopping_bag_outlined,
        tasks: sections.errands,
        day: day,
        draggable: wide,
      ),
      if (hasRoutines) HouseholdRoutinesCard(day: day),
      const ComingLaterCard(
        title: DailySections.meals,
        icon: Icons.restaurant_menu,
        message: DailySections.mealsMessage,
      ),
      const ComingLaterCard(
        title: DailySections.wellness,
        icon: Icons.water_drop_outlined,
        message: DailySections.wellnessMessage,
      ),
      DayNotesCard(day: day, note: note),
      TomorrowRemindersCard(
        key: ValueKey('reminders-$day'),
        day: day,
        note: note,
      ),
    ];
    final header = Padding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
      child: DailyHeader(compact: compact),
    );
    // Today's page scrolls the current hour into view on wide layouts.
    final scheduleKey = ValueKey('daily-schedule-$day-${day == today}');

    switch (size) {
      case WindowSize.compact:
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            header,
            for (final c in cards)
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.sm),
                child: c,
              ),
          ],
        );
      case WindowSize.medium:
      case WindowSize.expanded:
        final expanded = size == WindowSize.expanded;
        final scheduleColumn = SingleChildScrollView(
          key: scheduleKey,
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: scheduleCard,
        );
        final sectionsColumn = SingleChildScrollView(
          key: const Key('daily-sections'),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: expanded
              ? CardColumns(children: cards)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final c in cards) ...[
                      c,
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (expanded)
                      SizedBox(
                        width: AppSizes.dailyScheduleWidth,
                        child: scheduleColumn,
                      )
                    else
                      Expanded(child: scheduleColumn),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: sectionsColumn),
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }
}

/// The schedule for the shown day, wired to the page's data and actions.
class _Schedule extends ConsumerWidget {
  const _Schedule({required this.draggable});

  /// Tasks can be dragged in (medium and expanded).
  final bool draggable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDayProvider);
    final today = ref.watch(todayProvider);
    final hours = ref.watch(dayHoursProvider);
    final colors = ref.watch(categoryColorsProvider);
    final occurrences = ref.watch(shownDayOccurrencesProvider);
    final clock = ref.watch(clockProvider);
    final actions = DailyTaskActions(ref, context, day);
    if (occurrences.hasError) {
      return Text('The schedule could not load: ${occurrences.error}');
    }
    final now = clock();
    return DayScheduleView(
      day: day,
      occurrences: occurrences.value ?? const <Occurrence>[],
      categoryOf: (o) => categoryOf(o, colors),
      startHour: hours.start,
      endHour: hours.end,
      now: day == today ? now.hour * 60 + now.minute : null,
      onOpen: (o) => openOccurrence(context, o),
      onDropTask: draggable ? actions.schedule : null,
    );
  }
}
