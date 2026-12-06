import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/calendar/monthly/day_agenda.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:life_hub/features/calendar/monthly/rescheduler.dart';
import 'package:life_hub/features/calendar/monthly/week_and_agenda_views.dart';
import 'package:life_hub/features/capture/widgets/edit_scope_dialog.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

final reschedulerProvider = Provider<Rescheduler>(
  (ref) => Rescheduler(
    tasks: ref.watch(taskRepositoryProvider),
    events: ref.watch(eventRepositoryProvider),
  ),
);

/// The Monthly page: a month grid (or week, or agenda list) with filters,
/// the selected day's agenda, and drag and drop to reschedule.
///
/// Wide windows show the agenda in a panel beside the calendar; narrower
/// ones open it in a bottom sheet when a day is tapped. Compact windows
/// show dots instead of labels, with the selected day's agenda below the
/// grid. See [MonthlyPage.layoutFor].
class MonthlyPage extends ConsumerWidget {
  const MonthlyPage({super.key});

  static const previousMonth = 'Previous month';
  static const nextMonth = 'Next month';
  static const previousWeek = 'Previous week';
  static const nextWeek = 'Next week';
  static const today = 'Today';
  static const all = 'All';

  /// "Moved to Fri, Dec 11."
  static String moved(LocalDate day) =>
      'Moved to ${CalendarLayout.shortDay(day)}.';

  /// How the page lays out in [width] (the page's own width, without the
  /// navigation menu): compact below the medium breakpoint; the agenda
  /// beside the grid only when both fit with room for labels.
  static WindowSize layoutFor(double width) {
    if (width < Breakpoints.medium) return WindowSize.compact;
    const wide =
        AppSizes.calendarCellMinWidth * 7 +
        AppSizes.agendaPanelWidth +
        AppSpacing.md +
        AppSpacing.lg * 2;
    return width >= wide ? WindowSize.expanded : WindowSize.medium;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(section: AppSection.monthly),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => CalendarBody(
              size: layoutFor(constraints.maxWidth),
              scope: CalendarScope.main,
              filterBar: _FilterChips(
                filters: ref.watch(calendarViewProvider).filters,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The calendar itself: toolbar, [filterBar], the month, week or agenda
/// view, and the selected day's agenda, for [scope] (the Monthly page or
/// the Family Calendar). Lay it out with [MonthlyPage.layoutFor].
class CalendarBody extends ConsumerWidget {
  const CalendarBody({
    required this.size,
    required this.scope,
    required this.filterBar,
    super.key,
  });

  final WindowSize size;
  final CalendarScope scope;
  final Widget filterBar;

  bool get _compact => size == WindowSize.compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scope.view);
    final controller = ref.read(scope.view.notifier);
    final pad = _compact ? AppSpacing.md : AppSpacing.lg;

    void select(LocalDate day) {
      controller.select(day);
      if (size != WindowSize.expanded) {
        showDayAgendaSheet(context, day, scope: scope);
      }
    }

    Future<void> move(Occurrence o, LocalDate day) async {
      final messenger = ScaffoldMessenger.maybeOf(context);
      final done = await ref
          .read(reschedulerProvider)
          .move(o, day, askScope: () => askEditScope(context, action: 'Move'));
      if (done) {
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(MonthlyPage.moved(day))));
      }
    }

    final calendar = _CalendarArea(
      size: size,
      scope: scope,
      onSelect: select,
      // Dragging needs room for labels: medium and expanded only.
      onMove: _compact ? null : move,
    );

    final toolbar = Padding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Toolbar(state: state, scope: scope, compact: _compact),
          const SizedBox(height: AppSpacing.sm),
          filterBar,
        ],
      ),
    );

    if (_compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toolbar,
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  calendar,
                  if (state.view == CalendarView.month)
                    DayAgenda(
                      day: state.selected,
                      scrollable: false,
                      scope: scope,
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar,
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            child: size == WindowSize.expanded
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: calendar),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: AppSizes.agendaPanelWidth,
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: DayAgenda(day: state.selected, scope: scope),
                        ),
                      ),
                    ],
                  )
                : calendar,
          ),
        ),
      ],
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({
    required this.state,
    required this.scope,
    required this.compact,
  });

  final CalendarViewState state;
  final CalendarScope scope;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(scope.view.notifier);
    final weekStart = ref.watch(weekStartProvider).weekday;
    final week = state.view == CalendarView.week;
    final title = week
        ? CalendarLayout.weekTitle(
            CalendarLayout.weekDays(state.focused, weekStart),
          )
        : CalendarLayout.monthTitle(state.focused);
    final navigation = [
      IconButton(
        tooltip: week ? MonthlyPage.previousWeek : MonthlyPage.previousMonth,
        icon: const Icon(Icons.chevron_left),
        onPressed: () => controller.step(-1),
      ),
      IconButton(
        tooltip: week ? MonthlyPage.nextWeek : MonthlyPage.nextMonth,
        icon: const Icon(Icons.chevron_right),
        onPressed: () => controller.step(1),
      ),
      TextButton(
        onPressed: controller.goToToday,
        child: const Text(MonthlyPage.today),
      ),
    ];
    final views = SegmentedButton<CalendarView>(
      showSelectedIcon: false,
      segments: [
        for (final v in CalendarView.values)
          ButtonSegment(value: v, label: Text(v.label)),
      ],
      selected: {state.view},
      onSelectionChanged: (s) => controller.setView(s.first),
    );
    final heading = Semantics(
      liveRegion: true,
      child: week
          ? Text(title, style: Theme.of(context).textTheme.titleLarge)
          : ScriptTitle(title, level: ScriptTitleLevel.card),
    );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: heading),
              ...navigation,
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          views,
        ],
      );
    }
    return Row(
      children: [
        Flexible(child: heading),
        const SizedBox(width: AppSpacing.sm),
        ...navigation,
        const Spacer(),
        views,
      ],
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips({required this.filters});

  final Set<CalendarFilter> filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(calendarViewProvider.notifier);
    final planner = PlannerColors.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text(MonthlyPage.all),
            selected: filters.isEmpty,
            onSelected: (_) => controller.showAll(),
          ),
          for (final f in CalendarFilter.values) ...[
            const SizedBox(width: AppSpacing.sm),
            FilterChip(
              avatar: f.category == null
                  ? const Icon(Icons.check_box_outlined)
                  : OccurrenceDot(color: planner.category(f.category!)),
              label: Text(f.label),
              selected: filters.contains(f),
              showCheckmark: false,
              onSelected: (_) => controller.toggle(f),
            ),
          ],
        ],
      ),
    );
  }
}

class _CalendarArea extends ConsumerWidget {
  const _CalendarArea({
    required this.size,
    required this.scope,
    required this.onSelect,
    required this.onMove,
  });

  final WindowSize size;
  final CalendarScope scope;
  final ValueChanged<LocalDate> onSelect;
  final MoveOccurrence? onMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scope.view);
    final today = ref.watch(todayProvider);
    final weekStart = ref.watch(weekStartProvider).weekday;
    final colors = ref.watch(categoryColorsProvider);
    final occurrences = scope.visible(ref);
    final compact = size == WindowSize.compact;
    final items = occurrences.value ?? const <Occurrence>[];
    PlannerCategory? category(Occurrence o) => categoryOf(o, colors);
    void open(Occurrence o) => openOccurrence(context, o);

    if (occurrences.hasError) {
      return Center(
        child: Text('The calendar could not load: ${occurrences.error}'),
      );
    }

    switch (state.view) {
      case CalendarView.month:
        final weeks =
            CalendarLayout.monthGridDays(state.focused, weekStart).length ~/ 7;
        Widget grid(double rowHeight) => MonthGrid(
          month: state.focused,
          weekStart: weekStart,
          today: today,
          selected: state.selected,
          occurrences: items,
          categoryOf: category,
          rowHeight: rowHeight,
          dotsOnly: compact,
          onSelect: onSelect,
          onMove: onMove,
        );
        if (compact) return grid(AppSizes.calendarRowCompact);
        return LayoutBuilder(
          builder: (context, constraints) {
            // Fill the height when there's room; scroll when there isn't.
            const headings = AppSizes.calendarDayNumber + AppSpacing.xs;
            final fill = (constraints.maxHeight - headings - 1) / weeks;
            return SingleChildScrollView(
              child: grid(
                fill > AppSizes.calendarRowMin ? fill : AppSizes.calendarRowMin,
              ),
            );
          },
        );
      case CalendarView.week:
        final view = WeekView(
          days: CalendarLayout.weekDays(state.focused, weekStart),
          today: today,
          selected: state.selected,
          occurrences: items,
          categoryOf: category,
          stacked: compact,
          onSelect: onSelect,
          onOpen: open,
          onMove: onMove,
        );
        return view;
      case CalendarView.agenda:
        final list = AgendaList(
          month: state.focused,
          today: today,
          occurrences: items,
          categoryOf: category,
          onOpen: open,
          onSelect: onSelect,
        );
        return compact ? list : SingleChildScrollView(child: list);
    }
  }
}
