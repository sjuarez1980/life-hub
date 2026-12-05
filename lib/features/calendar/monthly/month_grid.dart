import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Moves [occurrence] to [day] (dropped there).
typedef MoveOccurrence = void Function(Occurrence occurrence, LocalDate day);

/// A month as a grid of weeks. Each day shows as many items as fit (up to
/// [maxLabels]) then "+N more"; with [dotsOnly] it shows colored dots
/// instead. Days outside the month are dimmed and today is circled.
///
/// Pure display: the caller gives the occurrences (already filtered) and
/// handles taps and drops, so it can be tested and snapshotted alone.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    required this.month,
    required this.weekStart,
    required this.today,
    required this.occurrences,
    required this.categoryOf,
    required this.rowHeight,
    this.selected,
    this.dotsOnly = false,
    this.onSelect,
    this.onMove,
    super.key,
  });

  /// Any day in the month shown.
  final LocalDate month;

  /// 1 (Monday) to 7 (Sunday).
  final int weekStart;
  final LocalDate today;
  final LocalDate? selected;
  final List<Occurrence> occurrences;
  final PlannerCategory? Function(Occurrence) categoryOf;

  /// Height of each week row.
  final double rowHeight;
  final bool dotsOnly;
  final ValueChanged<LocalDate>? onSelect;

  /// Set to allow dragging items to another day.
  final MoveOccurrence? onMove;

  static const maxLabels = 3;
  static const maxDots = 3;

  /// "+2 more".
  static String more(int count) => '+$count more';

  @override
  Widget build(BuildContext context) {
    final days = CalendarLayout.monthGridDays(month, weekStart);
    final lines = Theme.of(context).colorScheme.outlineVariant;
    final first = CalendarLayout.monthOf(month);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Headings(weekStart: weekStart),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: lines),
              left: BorderSide(color: lines),
            ),
          ),
          child: Column(
            children: [
              for (var w = 0; w < days.length ~/ 7; w++)
                SizedBox(
                  height: rowHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final day in days.sublist(w * 7, w * 7 + 7))
                        Expanded(
                          child: _DayCell(
                            day: day,
                            inMonth:
                                day.month == first.month &&
                                day.year == first.year,
                            isToday: day == today,
                            isSelected: day == selected,
                            items: OccurrenceService.onDay(occurrences, day),
                            categoryOf: categoryOf,
                            dotsOnly: dotsOnly,
                            onSelect: onSelect,
                            onMove: onMove,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Headings extends StatelessWidget {
  const _Headings({required this.weekStart});

  final int weekStart;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: PlannerColors.of(context).mutedText);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          for (final weekday in CalendarLayout.weekdayOrder(weekStart))
            Expanded(
              child: Semantics(
                label: CalendarLayout.weekdayName(weekday),
                excludeSemantics: true,
                child: Text(
                  CalendarLayout.weekdayHeading(weekday),
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One day: its number, then labels or dots, and "+N more". A drop target
/// when moving is allowed.
class DayDropTarget extends StatelessWidget {
  const DayDropTarget({
    required this.day,
    required this.onMove,
    required this.builder,
    super.key,
  });

  final LocalDate day;
  final MoveOccurrence? onMove;
  final Widget Function(BuildContext context, bool hovering) builder;

  @override
  Widget build(BuildContext context) {
    final move = onMove;
    if (move == null) return builder(context, false);
    return DragTarget<Occurrence>(
      onWillAcceptWithDetails: (details) => !details.data.coversDay(day),
      onAcceptWithDetails: (details) => move(details.data, day),
      builder: (context, candidates, _) =>
          builder(context, candidates.isNotEmpty),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.items,
    required this.categoryOf,
    required this.dotsOnly,
    required this.onSelect,
    required this.onMove,
  });

  final LocalDate day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final List<Occurrence> items;
  final PlannerCategory? Function(Occurrence) categoryOf;
  final bool dotsOnly;
  final ValueChanged<LocalDate>? onSelect;
  final MoveOccurrence? onMove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final planner = PlannerColors.of(context);
    final count = items.length;
    final label = [
      CalendarLayout.dayTitle(day),
      if (isToday) 'today',
      count == 0 ? 'nothing planned' : (count == 1 ? '1 item' : '$count items'),
    ].join(', ');
    return DayDropTarget(
      day: day,
      onMove: onMove,
      builder: (context, hovering) => Semantics(
        button: onSelect != null,
        selected: isSelected,
        label: label,
        child: Material(
          color: hovering
              ? scheme.primaryContainer
              : isSelected
              ? scheme.secondaryContainer
              : inMonth
              ? planner.card
              : scheme.surfaceContainerLow,
          child: InkWell(
            onTap: onSelect == null ? null : () => onSelect!(day),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: scheme.outlineVariant),
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: dotsOnly
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: dotsOnly
                          ? Alignment.center
                          : AlignmentDirectional.centerStart,
                      child: _DayNumber(
                        day: day,
                        isToday: isToday,
                        inMonth: inMonth,
                      ),
                    ),
                    Expanded(
                      child: ExcludeSemantics(
                        child: dotsOnly ? _dots(context) : _labels(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dots(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final shown = items.take(MonthGrid.maxDots).toList();
    final extra = items.length - shown.length;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xxs,
        runSpacing: AppSpacing.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final o in shown)
            Opacity(
              opacity: inMonth ? 1 : 0.55,
              child: OccurrenceDot(
                color: occurrenceColor(context, o, categoryOf(o)),
                size: AppSpacing.sm - 2,
              ),
            ),
          if (extra > 0)
            Text(
              '+$extra',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: PlannerColors.of(context).mutedText,
                height: 1,
              ),
            ),
        ],
      ),
    );
  }

  Widget _labels(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final extent = OccurrenceLabel.extent(context);
      final slots = (constraints.maxHeight / extent).floor().clamp(
        0,
        MonthGrid.maxLabels + 1,
      );
      final int shown;
      if (items.length <= slots && items.length <= MonthGrid.maxLabels) {
        shown = items.length;
      } else {
        // Keep one line for "+N more".
        shown = (slots - 1).clamp(0, MonthGrid.maxLabels);
      }
      final extra = items.length - shown;
      return ClipRect(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final o in items.take(shown))
              SizedBox(
                height: extent,
                child: MovableOccurrence(
                  occurrence: o,
                  category: categoryOf(o),
                  enabled: onMove != null,
                  child: OccurrenceLabel(
                    occurrence: o,
                    category: categoryOf(o),
                    dimmed: !inMonth,
                  ),
                ),
              ),
            if (extra > 0 && slots > 0)
              SizedBox(
                height: extent,
                child: Text(
                  MonthGrid.more(extra),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: PlannerColors.of(context).mutedText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _DayNumber extends StatelessWidget {
  const _DayNumber({
    required this.day,
    required this.isToday,
    required this.inMonth,
  });

  final LocalDate day;
  final bool isToday;
  final bool inMonth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelLarge!;
    return Opacity(
      opacity: inMonth ? 1 : 0.6,
      child: SizedBox.square(
        dimension: AppSizes.calendarDayNumber,
        child: DecoratedBox(
          decoration: isToday
              ? BoxDecoration(color: scheme.primary, shape: BoxShape.circle)
              : const BoxDecoration(),
          child: Center(
            child: Text(
              '${day.day}',
              style: style.copyWith(
                color: isToday
                    ? scheme.onPrimary
                    : inMonth
                    ? scheme.onSurface
                    : PlannerColors.of(context).mutedText,
                fontWeight: isToday ? FontWeight.w800 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
