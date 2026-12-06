import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:material_ui/material_ui.dart';

/// One day's agenda: its events, tasks and holidays (with the calendar's
/// filters), warnings for events that overlap, and buttons to add an event
/// or task on that day.
class DayAgenda extends ConsumerWidget {
  const DayAgenda({
    required this.day,
    this.scrollable = true,
    this.onClose,
    this.scope,
    super.key,
  });

  final LocalDate day;

  /// Whose filters apply; the Monthly page's when null.
  final CalendarScope? scope;

  /// False when it sits inside a page that already scrolls.
  final bool scrollable;

  /// Shows a close button (in a bottom sheet).
  final VoidCallback? onClose;

  static const nothingPlanned = 'Nothing planned for this day.';
  static const addEvent = 'Add event';
  static const addTask = 'Add task';

  /// "Dentist overlaps Work meeting".
  static String overlap(Conflict c) =>
      '${c.first.title} overlaps ${c.second.title}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = (from: day, to: day);
    final colors = ref.watch(categoryColorsProvider);
    final all =
        ref.watch(occurrencesProvider(range)).value ?? const <Occurrence>[];
    final items = (scope ?? CalendarScope.main).filter(ref, all);
    final conflicts = ref.watch(conflictsProvider(range));
    final theme = Theme.of(context);

    final children = <Widget>[
      Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                CalendarLayout.dayTitle(day),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close),
              onPressed: onClose,
            ),
        ],
      ),
      for (final c in conflicts)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: AppSizes.iconSm,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      overlap(c),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      const SizedBox(height: AppSpacing.sm),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Text(
            nothingPlanned,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: PlannerColors.of(context).mutedText,
            ),
          ),
        ),
      for (final o in items)
        OccurrenceTile(
          occurrence: o,
          category: categoryOf(o, colors),
          onTap: o.kind == OccurrenceKind.holiday
              ? null
              : () {
                  openOccurrence(context, o);
                  // A birthday or maintenance item opens its own page:
                  // close the sheet over it.
                  if (o.kind == OccurrenceKind.birthday ||
                      o.kind == OccurrenceKind.maintenance) {
                    onClose?.call();
                  }
                },
        ),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          OutlinedButton.icon(
            onPressed: () => showEventEditor(context, date: day),
            icon: const Icon(Icons.event_outlined),
            label: const Text(addEvent),
          ),
          OutlinedButton.icon(
            onPressed: () => showTaskEditor(context, due: day),
            icon: const Icon(Icons.check_box_outlined),
            label: const Text(addTask),
          ),
        ],
      ),
    ];

    return scrollable
        ? ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(AppSpacing.md),
            children: children,
          )
        : Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          );
  }
}

/// Shows [day]'s agenda in a bottom sheet (compact and medium windows).
Future<void> showDayAgendaSheet(
  BuildContext context,
  LocalDate day, {
  CalendarScope? scope,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
        ),
        child: DayAgenda(
          day: day,
          scope: scope,
          onClose: () => Navigator.of(sheetContext).pop(),
        ),
      ),
    );
