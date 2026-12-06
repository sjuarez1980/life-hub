import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:material_ui/material_ui.dart';

/// The dot color for an occurrence in [category]: its category's color;
/// otherwise the theme's primary for events and outline for tasks.
Color occurrenceColor(
  BuildContext context,
  Occurrence o,
  PlannerCategory? category,
) {
  if (category != null) return PlannerColors.of(context).category(category);
  final scheme = Theme.of(context).colorScheme;
  return o.kind == OccurrenceKind.task ? scheme.outline : scheme.primary;
}

/// What kind of thing it is, for screen readers and subtitles.
String occurrenceKindLabel(Occurrence o) => switch (o.kind) {
  OccurrenceKind.event => 'Event',
  OccurrenceKind.task => 'Task',
  OccurrenceKind.holiday => 'Holiday',
  OccurrenceKind.birthday => 'Birthday',
  OccurrenceKind.maintenance => 'Home maintenance',
};

bool _done(Occurrence o) => o.task?.status == TaskStatus.completed;

/// "9:30 AM – 10:30 AM", "All day", "Due 9:30 AM" or "Holiday".
String occurrenceTime(BuildContext context, Occurrence o) {
  final l = MaterialLocalizations.of(context);
  final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
  String time(DateTime t) => l.formatTimeOfDay(
    TimeOfDay(hour: t.hour, minute: t.minute),
    alwaysUse24HourFormat: use24,
  );
  switch (o.kind) {
    case OccurrenceKind.holiday:
      return 'Holiday';
    case OccurrenceKind.birthday:
      return 'Birthday';
    case OccurrenceKind.maintenance:
      return 'Home maintenance';
    case OccurrenceKind.task:
      final due = o.task?.dueTime;
      if (due == null) return _done(o) ? 'Task · done' : 'Task';
      final parts = due.split(':');
      final at = time(
        DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1])),
      );
      return _done(o) ? 'Task · done' : 'Task · due $at';
    case OccurrenceKind.event:
      if (o.allDay || o.start == null) return 'All day';
      return '${time(o.start!)} – ${time(o.end!)}';
  }
}

/// A colored dot. Screen readers skip it; the label beside it says what
/// the item is.
class OccurrenceDot extends StatelessWidget {
  const OccurrenceDot({
    required this.color,
    this.size = AppSizes.categoryDot,
    super.key,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );
}

/// One line in a calendar cell: a dot and the title, cut to fit.
class OccurrenceLabel extends StatelessWidget {
  const OccurrenceLabel({
    required this.occurrence,
    required this.category,
    this.dimmed = false,
    super.key,
  });

  final Occurrence occurrence;
  final PlannerCategory? category;
  final bool dimmed;

  /// Height of one label, for working out how many fit in a cell.
  static double extent(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;
    return MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            (style.height ?? 1.3) +
        AppSpacing.xxs;
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;
    final o = occurrence;
    final label = Row(
      children: [
        OccurrenceDot(
          color: occurrenceColor(context, o, category),
          size: AppSpacing.sm - 2,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            o.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: style.copyWith(
              decoration: _done(o) ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      label: '${occurrenceKindLabel(o)}: ${o.title}',
      excludeSemantics: true,
      child: Opacity(opacity: dimmed ? 0.55 : 1, child: label),
    );
  }
}

/// A row in an agenda: dot, title and time; tapping opens it.
class OccurrenceTile extends StatelessWidget {
  const OccurrenceTile({
    required this.occurrence,
    required this.category,
    this.onTap,
    this.trailing,
    super.key,
  });

  final Occurrence occurrence;
  final PlannerCategory? category;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final o = occurrence;
    final muted = PlannerColors.of(context).mutedText;
    final details = [
      occurrenceTime(context, o),
      if (o.repeating) 'repeats',
      if (category != null && o.kind != OccurrenceKind.holiday) category!.label,
      if (o.event?.location != null) o.event!.location!,
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: OccurrenceDot(
          color: occurrenceColor(context, o, category),
          size: AppSpacing.sm + 2,
        ),
      ),
      minLeadingWidth: AppSpacing.md,
      title: Text(
        o.title,
        style: _done(o)
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(details, style: TextStyle(color: muted)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// Opens [o] in its editor (events at that occurrence; a birthday opens
/// the person's profile and a maintenance due day its item; holidays have
/// none).
Future<void> openOccurrence(BuildContext context, Occurrence o) async {
  switch (o.kind) {
    case OccurrenceKind.event:
      await showEventEditor(
        context,
        event: o.event,
        occurrenceDate: o.repeating ? o.occurrenceDate : null,
      );
    case OccurrenceKind.task:
      await showTaskEditor(context, task: o.task);
    case OccurrenceKind.holiday:
      break;
    case OccurrenceKind.birthday:
      // A birthday comes from the profile: open it there.
      context.go('${AppSection.family.path}/${o.sourceId}');
    case OccurrenceKind.maintenance:
      context.go(maintenancePath(o.sourceId));
  }
}

/// Whether [o] can be dragged to another day (only events and tasks can).
bool canMove(Occurrence o) =>
    o.kind == OccurrenceKind.event || o.kind == OccurrenceKind.task;

/// Touch devices drag after a long press, so scrolling still works; a
/// mouse drags straight away.
bool get dragNeedsLongPress =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// [child] made draggable as [o] when [enabled].
class MovableOccurrence extends StatelessWidget {
  const MovableOccurrence({
    required this.occurrence,
    required this.category,
    required this.child,
    this.enabled = true,
    super.key,
  });

  final Occurrence occurrence;
  final PlannerCategory? category;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled || !canMove(occurrence)) return child;
    final feedback = Material(
      elevation: AppElevation.overlay,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: SizedBox(
          width: AppSizes.dragPreviewWidth,
          child: OccurrenceLabel(occurrence: occurrence, category: category),
        ),
      ),
    );
    final placeholder = Opacity(opacity: 0.35, child: child);
    return dragNeedsLongPress
        ? LongPressDraggable<Occurrence>(
            data: occurrence,
            feedback: feedback,
            childWhenDragging: placeholder,
            child: child,
          )
        : Draggable<Occurrence>(
            data: occurrence,
            feedback: feedback,
            childWhenDragging: placeholder,
            child: child,
          );
  }
}
