import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:material_ui/material_ui.dart';

/// A week: seven columns side by side, or seven stacked sections when
/// [stacked] (compact windows). Every item shows with its time.
class WeekView extends StatelessWidget {
  const WeekView({
    required this.days,
    required this.today,
    required this.occurrences,
    required this.categoryOf,
    this.selected,
    this.stacked = false,
    this.onSelect,
    this.onOpen,
    this.onMove,
    super.key,
  });

  final List<LocalDate> days;
  final LocalDate today;
  final LocalDate? selected;
  final List<Occurrence> occurrences;
  final PlannerCategory? Function(Occurrence) categoryOf;
  final bool stacked;
  final ValueChanged<LocalDate>? onSelect;
  final ValueChanged<Occurrence>? onOpen;
  final MoveOccurrence? onMove;

  @override
  Widget build(BuildContext context) {
    Widget dayBlock(LocalDate day) => _WeekDay(
      day: day,
      isToday: day == today,
      isSelected: day == selected,
      items: OccurrenceService.onDay(occurrences, day),
      categoryOf: categoryOf,
      onSelect: onSelect,
      onOpen: onOpen,
      onMove: onMove,
      expand: !stacked,
    );
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final day in days) dayBlock(day)],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final day in days) Expanded(child: dayBlock(day))],
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.items,
    required this.categoryOf,
    required this.onSelect,
    required this.onOpen,
    required this.onMove,
    required this.expand,
  });

  final LocalDate day;
  final bool isToday;
  final bool isSelected;
  final List<Occurrence> items;
  final PlannerCategory? Function(Occurrence) categoryOf;
  final ValueChanged<LocalDate>? onSelect;
  final ValueChanged<Occurrence>? onOpen;
  final MoveOccurrence? onMove;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final planner = PlannerColors.of(context);
    final heading = Semantics(
      button: onSelect != null,
      selected: isSelected,
      label: '${CalendarLayout.dayTitle(day)}${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onSelect == null ? null : () => onSelect!(day),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            mainAxisAlignment: expand
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Text(
                CalendarLayout.weekdayHeading(day.weekday),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: planner.mutedText,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SizedBox.square(
                dimension: AppSizes.calendarDayNumber,
                child: DecoratedBox(
                  decoration: isToday
                      ? BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        )
                      : const BoxDecoration(),
                  child: Center(
                    child: Text(
                      '${day.day}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isToday ? scheme.onPrimary : scheme.onSurface,
                        fontWeight: isToday ? FontWeight.w800 : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final list = items.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Text(
              expand ? '' : 'Nothing planned',
              style: theme.textTheme.bodySmall?.copyWith(
                color: planner.mutedText,
              ),
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final o in items)
                MovableOccurrence(
                  occurrence: o,
                  category: categoryOf(o),
                  enabled: onMove != null,
                  child: _WeekItem(
                    occurrence: o,
                    category: categoryOf(o),
                    onTap: onOpen == null || o.kind == OccurrenceKind.holiday
                        ? null
                        : () => onOpen!(o),
                  ),
                ),
            ],
          );
    return DayDropTarget(
      day: day,
      onMove: onMove,
      builder: (context, hovering) => DecoratedBox(
        decoration: BoxDecoration(
          color: hovering
              ? scheme.primaryContainer
              : isSelected
              ? scheme.secondaryContainer
              : planner.card,
          border: Border.all(color: scheme.outlineVariant, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            if (expand)
              Expanded(child: SingleChildScrollView(child: list))
            else
              list,
          ],
        ),
      ),
    );
  }
}

class _WeekItem extends StatelessWidget {
  const _WeekItem({
    required this.occurrence,
    required this.category,
    this.onTap,
  });

  final Occurrence occurrence;
  final PlannerCategory? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OccurrenceLabel(occurrence: occurrence, category: category),
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.sm + AppSpacing.xxs,
              ),
              child: Text(
                occurrenceTime(context, occurrence),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: PlannerColors.of(context).mutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The month as a list: each day that has something, with its items.
class AgendaList extends StatelessWidget {
  const AgendaList({
    required this.month,
    required this.today,
    required this.occurrences,
    required this.categoryOf,
    this.onOpen,
    this.onSelect,
    super.key,
  });

  final LocalDate month;
  final LocalDate today;
  final List<Occurrence> occurrences;
  final PlannerCategory? Function(Occurrence) categoryOf;
  final ValueChanged<Occurrence>? onOpen;
  final ValueChanged<LocalDate>? onSelect;

  /// "Nothing planned in December."
  static String empty(LocalDate month) =>
      'Nothing planned in ${CalendarLayout.monthTitle(month).split(' ').first}.';

  @override
  Widget build(BuildContext context) {
    final first = CalendarLayout.monthOf(month);
    final theme = Theme.of(context);
    final days = <(LocalDate, List<Occurrence>)>[
      for (var i = 0; i < CalendarLayout.daysInMonth(first); i++)
        if (OccurrenceService.onDay(occurrences, first.addDays(i))
            case final items when items.isNotEmpty)
          (first.addDays(i), items),
    ];
    if (days.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        message: empty(month),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (day, items) in days) ...[
          InkWell(
            onTap: onSelect == null ? null : () => onSelect!(day),
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.xs,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  '${CalendarLayout.dayTitle(day)}${day == today ? ' · Today' : ''}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: day == today ? theme.colorScheme.primary : null,
                  ),
                ),
              ),
            ),
          ),
          for (final o in items)
            OccurrenceTile(
              occurrence: o,
              category: categoryOf(o),
              onTap: onOpen == null || o.kind == OccurrenceKind.holiday
                  ? null
                  : () => onOpen!(o),
            ),
          const Divider(),
        ],
      ],
    );
  }
}
