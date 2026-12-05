import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/daily/domain/day_plan.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What the Daily page says after a task changes.
abstract final class DailyMessages {
  static const deferred = 'Deferred to tomorrow.';
  static const unscheduled = 'Time cleared.';

  /// "Moved to Fri, Dec 11."
  static String moved(LocalDate day) =>
      'Moved to ${CalendarLayout.shortDay(day)}.';

  /// "Scheduled for 9:30 AM."
  static String scheduled(BuildContext context, int minutes) =>
      'Scheduled for ${formatMinutes(context, minutes)}.';
}

/// "9:30 AM" (or "09:30" where the device uses 24-hour time).
String formatMinutes(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// The Daily page's task changes, with a short message after each.
class DailyTaskActions {
  DailyTaskActions(this.ref, this.context, this.day);

  final WidgetRef ref;
  final BuildContext context;

  /// The day the page shows.
  final LocalDate day;

  void _say(String message) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> complete(TaskRecord task, bool done) async {
    final tasks = ref.read(taskRepositoryProvider);
    done ? await tasks.complete(task.id) : await tasks.reopen(task.id);
  }

  Future<void> defer(TaskRecord task) async {
    await ref.read(taskRepositoryProvider).deferToTomorrow(task.id, from: day);
    _say(DailyMessages.deferred);
  }

  Future<void> moveTo(TaskRecord task, LocalDate to) async {
    await ref
        .read(taskRepositoryProvider)
        .moveTo(task.id, to, leavingFocusOf: day);
    _say(DailyMessages.moved(to));
  }

  /// Asks for a date, then moves the task there.
  Future<void> pickDateAndMove(TaskRecord task) async {
    final from = task.dueDate ?? day;
    final chosen = await showDatePicker(
      context: context,
      initialDate: DateTime(from.year, from.month, from.day),
      firstDate: DateTime(from.year - 5),
      lastDate: DateTime(from.year + 5, 12, 31),
    );
    if (chosen == null) return;
    final to = LocalDate(chosen.year, chosen.month, chosen.day);
    if (to != task.dueDate) await moveTo(task, to);
  }

  /// Puts the task on the day's schedule at [minutes] after midnight.
  Future<void> schedule(TaskRecord task, int minutes) async {
    await ref
        .read(taskRepositoryProvider)
        .schedule(task.id, day, DaySchedule.timeAt(minutes));
    if (context.mounted) _say(DailyMessages.scheduled(context, minutes));
  }

  /// Asks for a time, then schedules the task (the compact "Schedule").
  Future<void> pickTimeAndSchedule(TaskRecord task) async {
    final current = DaySchedule.minutesOf(task.dueTime);
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay(hour: current ~/ 60, minute: current % 60)
          : TimeOfDay(hour: (now.hour + 1) % 24, minute: 0),
    );
    if (picked != null) await schedule(task, picked.hour * 60 + picked.minute);
  }

  Future<void> unschedule(TaskRecord task) async {
    await ref.read(taskRepositoryProvider).unschedule(task.id);
    _say(DailyMessages.unscheduled);
  }

  Future<void> toggleFocus(TaskRecord task) => ref
      .read(taskRepositoryProvider)
      .setFocus(task.id, task.focusDate == day ? null : day);

  Future<void> carryToToday(TaskRecord task) async {
    await ref.read(taskRepositoryProvider).carry(task.id, day);
    _say(DailyMessages.moved(day));
  }

  Future<void> open(TaskRecord task) => showTaskEditor(context, task: task);
}

enum _TaskAction { schedule, unschedule, defer, move, focus }

/// A task on the Daily page: done box, title, time, and a menu to
/// schedule, defer, move or put it on Today's Focus. Can be dragged into
/// the schedule when [draggable].
class DailyTaskRow extends ConsumerWidget {
  const DailyTaskRow({
    required this.task,
    required this.day,
    this.draggable = false,
    this.showDate = false,
    super.key,
  });

  static const actionsTooltip = 'Task actions';
  static const scheduleLabel = 'Schedule…';
  static const unscheduleLabel = 'Clear time';
  static const deferLabel = 'Defer to tomorrow';
  static const moveLabel = 'Move to a date…';
  static const addFocusLabel = "Add to Today's Focus";
  static const removeFocusLabel = "Remove from Today's Focus";

  final TaskRecord task;
  final LocalDate day;
  final bool draggable;

  /// Shows the due date too (for tasks not due on [day]).
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = DailyTaskActions(ref, context, day);
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final colors = ref.watch(categoryColorsProvider);
    final category = colors[task.category];
    final done = task.status == TaskStatus.completed;
    final minutes = DaySchedule.minutesOf(task.dueTime);
    final details = [
      if (showDate && task.dueDate != null)
        CalendarLayout.shortDay(task.dueDate!),
      if (minutes != null) formatMinutes(context, minutes),
    ].join(' · ');

    final row = InkWell(
      onTap: () => actions.open(task),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Row(
          children: [
            Checkbox(
              value: done,
              semanticLabel: task.title,
              side: category == null
                  ? null
                  : BorderSide(color: planner.category(category), width: 2),
              onChanged: (value) => actions.complete(task, value ?? false),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? planner.mutedText : null,
                    ),
                  ),
                  if (details.isNotEmpty)
                    Text(
                      details,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: planner.mutedText,
                      ),
                    ),
                ],
              ),
            ),
            if (task.focusDate == day)
              Icon(
                Icons.star,
                size: AppSizes.iconSm,
                color: theme.colorScheme.primary,
              ),
            PopupMenuButton<_TaskAction>(
              tooltip: actionsTooltip,
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: _TaskAction.schedule,
                  child: Text(scheduleLabel),
                ),
                if (minutes != null)
                  const PopupMenuItem(
                    value: _TaskAction.unschedule,
                    child: Text(unscheduleLabel),
                  ),
                const PopupMenuItem(
                  value: _TaskAction.defer,
                  child: Text(deferLabel),
                ),
                const PopupMenuItem(
                  value: _TaskAction.move,
                  child: Text(moveLabel),
                ),
                PopupMenuItem(
                  value: _TaskAction.focus,
                  child: Text(
                    task.focusDate == day ? removeFocusLabel : addFocusLabel,
                  ),
                ),
              ],
              onSelected: (action) => switch (action) {
                _TaskAction.schedule => actions.pickTimeAndSchedule(task),
                _TaskAction.unschedule => actions.unschedule(task),
                _TaskAction.defer => actions.defer(task),
                _TaskAction.move => actions.pickDateAndMove(task),
                _TaskAction.focus => actions.toggleFocus(task),
              },
            ),
          ],
        ),
      ),
    );
    if (!draggable || done) return row;
    return DraggableTask(task: task, child: row);
  }
}

/// Lets a task be dragged into the schedule: straight away with a mouse,
/// after a long press on touch screens. The pointer carries the drop
/// point, so the schedule knows the time.
class DraggableTask extends StatelessWidget {
  const DraggableTask({required this.task, required this.child, super.key});

  final TaskRecord task;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final feedback = Material(
      elevation: AppElevation.overlay,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: SizedBox(
        width: AppSizes.dragPreviewWidth,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
    final faded = Opacity(opacity: 0.4, child: child);
    return dragNeedsLongPress
        ? LongPressDraggable<TaskRecord>(
            data: task,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: feedback,
            childWhenDragging: faded,
            child: child,
          )
        : Draggable<TaskRecord>(
            data: task,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: feedback,
            childWhenDragging: faded,
            child: child,
          );
  }
}
