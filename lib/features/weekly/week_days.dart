import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:material_ui/material_ui.dart';

/// Moves a task to a day.
typedef MoveTask = void Function(TaskRecord task, LocalDate day);

/// Marks a task done (true) or not done (false).
typedef CompleteTask = void Function(TaskRecord task, bool done);

/// What a day shows and what can be done with its items, shared by every
/// layout of the Weekly page.
class WeekDayActions {
  const WeekDayActions({
    required this.week,
    required this.categoryOf,
    required this.onMove,
    required this.onComplete,
    required this.onOpen,
    this.draggable = false,
  });

  /// The shown week's days, offered by "Move to…".
  final List<LocalDate> week;
  final PlannerCategory? Function(Occurrence) categoryOf;
  final MoveTask onMove;
  final CompleteTask onComplete;
  final ValueChanged<Occurrence> onOpen;

  /// Tasks can be dragged to another day (medium and expanded).
  final bool draggable;
}

/// A day's heading: "SUN 6", with today circled.
class WeekDayHeading extends StatelessWidget {
  const WeekDayHeading({
    required this.day,
    required this.isToday,
    this.long = false,
    super.key,
  });

  final LocalDate day;
  final bool isToday;

  /// "Sunday, December 6" instead of "SUN 6" (the day-by-day list).
  final bool long;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final planner = PlannerColors.of(context);
    final number = SizedBox.square(
      dimension: AppSizes.calendarDayNumber,
      child: DecoratedBox(
        decoration: isToday
            ? BoxDecoration(color: scheme.primary, shape: BoxShape.circle)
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
    );
    return Semantics(
      header: true,
      label: '${CalendarLayout.dayTitle(day)}${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: long
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    CalendarLayout.dayTitle(day),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isToday ? scheme.primary : null,
                    ),
                  ),
                ),
                if (isToday)
                  Text(
                    'Today',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  CalendarLayout.weekdayHeading(day.weekday),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: planner.mutedText,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                number,
              ],
            ),
    );
  }
}

/// A day's events and tasks, in the order the calendar gives them.
class WeekDayItems extends StatelessWidget {
  const WeekDayItems({
    required this.day,
    required this.items,
    required this.actions,
    this.showEmpty = false,
    super.key,
  });

  /// Shown when [showEmpty] and there is nothing on the day.
  static const nothingPlanned = 'Nothing planned';

  final LocalDate day;
  final List<Occurrence> items;
  final WeekDayActions actions;
  final bool showEmpty;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      if (!showEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          nothingPlanned,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: PlannerColors.of(context).mutedText),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in items)
          o.task != null
              ? MovableOccurrence(
                  occurrence: o,
                  category: actions.categoryOf(o),
                  enabled: actions.draggable,
                  child: WeekTaskRow(occurrence: o, day: day, actions: actions),
                )
              : _WeekEventRow(occurrence: o, actions: actions),
      ],
    );
  }
}

/// A task: done box, title, and a "Move to…" menu.
class WeekTaskRow extends StatelessWidget {
  const WeekTaskRow({
    required this.occurrence,
    required this.day,
    required this.actions,
    super.key,
  });

  static const moveTo = 'Move to…';
  static const anotherDay = 'Another day…';

  /// "Move to Mon, Dec 7".
  static String moveToDay(LocalDate day) =>
      'Move to ${CalendarLayout.shortDay(day)}';

  final Occurrence occurrence;
  final LocalDate day;
  final WeekDayActions actions;

  @override
  Widget build(BuildContext context) {
    final task = occurrence.task!;
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final done = task.status == TaskStatus.completed;
    final color = occurrenceColor(
      context,
      occurrence,
      actions.categoryOf(occurrence),
    );
    return InkWell(
      onTap: () => actions.onOpen(occurrence),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          children: [
            Checkbox(
              value: done,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: BorderSide(color: color, width: 2),
              semanticLabel: task.title,
              onChanged: (value) => actions.onComplete(task, value ?? false),
            ),
            Expanded(
              child: Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? planner.mutedText : null,
                ),
              ),
            ),
            _MoveMenu(task: task, day: day, actions: actions),
          ],
        ),
      ),
    );
  }
}

class _MoveMenu extends StatelessWidget {
  const _MoveMenu({
    required this.task,
    required this.day,
    required this.actions,
  });

  final TaskRecord task;
  final LocalDate day;
  final WeekDayActions actions;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Object>(
      tooltip: WeekTaskRow.moveTo,
      icon: const Icon(Icons.more_vert, size: AppSizes.iconSm),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AppSizes.icon),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      itemBuilder: (context) => [
        for (final d in actions.week)
          if (d != day)
            PopupMenuItem(value: d, child: Text(WeekTaskRow.moveToDay(d))),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: _anotherDay,
          child: Text(WeekTaskRow.anotherDay),
        ),
      ],
      onSelected: (picked) async {
        if (picked is LocalDate) return actions.onMove(task, picked);
        final chosen = await showDatePicker(
          context: context,
          initialDate: DateTime(day.year, day.month, day.day),
          firstDate: DateTime(day.year - 5),
          lastDate: DateTime(day.year + 5, 12, 31),
        );
        if (chosen != null) {
          actions.onMove(
            task,
            LocalDate(chosen.year, chosen.month, chosen.day),
          );
        }
      },
    );
  }
}

const _anotherDay = 'another-day';

class _WeekEventRow extends StatelessWidget {
  const _WeekEventRow({required this.occurrence, required this.actions});

  final Occurrence occurrence;
  final WeekDayActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final holiday = occurrence.kind == OccurrenceKind.holiday;
    return InkWell(
      onTap: holiday ? null : () => actions.onOpen(occurrence),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OccurrenceLabel(
              occurrence: occurrence,
              category: actions.categoryOf(occurrence),
            ),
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

/// One day as a column (or, in a row of four, a cell): heading, then its
/// items; a drop target when tasks can be dragged.
class WeekDayColumn extends StatelessWidget {
  const WeekDayColumn({
    required this.day,
    required this.isToday,
    required this.items,
    required this.actions,
    this.scrollable = false,
    super.key,
  });

  final LocalDate day;
  final bool isToday;
  final List<Occurrence> items;
  final WeekDayActions actions;

  /// The items scroll inside a column of fixed height (expanded).
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final planner = PlannerColors.of(context);
    final list = WeekDayItems(day: day, items: items, actions: actions);
    return DayDropTarget(
      day: day,
      onMove: actions.draggable
          ? (o, to) {
              if (o.task != null) actions.onMove(o.task!, to);
            }
          : null,
      builder: (context, hovering) => DecoratedBox(
        decoration: BoxDecoration(
          color: hovering ? scheme.primaryContainer : planner.card,
          border: Border.all(color: scheme.outlineVariant, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: WeekDayHeading(day: day, isToday: isToday),
            ),
            if (scrollable)
              Expanded(child: SingleChildScrollView(child: list))
            else
              list,
          ],
        ),
      ),
    );
  }
}
