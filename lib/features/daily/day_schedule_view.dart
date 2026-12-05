import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/daily/daily_task_row.dart';
import 'package:life_hub/features/daily/domain/day_plan.dart';
import 'package:material_ui/material_ui.dart';

/// The day as time blocks: an hour grid from [startHour] to [endHour] with
/// the day's timed events and tasks on it, all-day items above, and
/// anything outside the hours named at the top or bottom.
///
/// When [onDropTask] is given, a task dropped on the grid is scheduled at
/// the half hour under the pointer, and scheduled tasks can be dragged to
/// another time.
class DayScheduleView extends StatefulWidget {
  const DayScheduleView({
    required this.day,
    required this.occurrences,
    required this.categoryOf,
    required this.startHour,
    required this.endHour,
    required this.onOpen,
    this.now,
    this.onDropTask,
    super.key,
  });

  static const allDay = 'All day';

  /// "Earlier: Gym" / "Later: Movie night".
  static String earlier(List<String> titles) => 'Earlier: ${titles.join(', ')}';
  static String later(List<String> titles) => 'Later: ${titles.join(', ')}';

  final LocalDate day;
  final List<Occurrence> occurrences;
  final PlannerCategory? Function(Occurrence) categoryOf;
  final int startHour;
  final int endHour;
  final ValueChanged<Occurrence> onOpen;

  /// Draws a line at this time (minutes after midnight), for today.
  final int? now;
  final void Function(TaskRecord task, int minutes)? onDropTask;

  @override
  State<DayScheduleView> createState() => _DayScheduleViewState();
}

class _DayScheduleViewState extends State<DayScheduleView> {
  final _gridKey = GlobalKey();

  /// The slot a dragged task is over (minutes after midnight), if any.
  int? _hover;

  int get _first => widget.startHour * 60;
  int get _last => widget.endHour * 60;

  double _y(int minutes) => (minutes - _first) / 60 * AppSizes.dailyHourHeight;

  /// The half hour under a global point, kept inside the grid's hours.
  int? _slotAt(Offset global) {
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(global);
    final minutes = _first + (local.dy / AppSizes.dailyHourHeight * 60).floor();
    return DaySchedule.snap(
      minutes.clamp(_first, _last - DaySchedule.slotMinutes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final planner = PlannerColors.of(context);
    final day = widget.day;
    final allDay = [
      for (final o in widget.occurrences)
        if (o.allDay && o.kind != OccurrenceKind.task && o.coversDay(day)) o,
    ];
    final blocks = DaySchedule.layout(widget.occurrences, day);
    final before = [
      for (final b in blocks)
        if (b.end <= _first) b.occurrence.title,
    ];
    final after = [
      for (final b in blocks)
        if (b.start >= _last) b.occurrence.title,
    ];
    final shown = [
      for (final b in blocks)
        if (b.end > _first && b.start < _last) b,
    ];
    final hours = widget.endHour - widget.startHour;
    final height = hours * AppSizes.dailyHourHeight;
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: planner.mutedText,
    );

    Widget note(String text) => Padding(
      padding: const EdgeInsets.only(
        left: AppSizes.dailyTimeLabelWidth,
        bottom: AppSpacing.xs,
        top: AppSpacing.xs,
      ),
      child: Text(text, style: muted),
    );

    final grid = LayoutBuilder(
      builder: (context, constraints) {
        final area = constraints.maxWidth - AppSizes.dailyTimeLabelWidth;
        return SizedBox(
          key: _gridKey,
          height: height,
          child: Stack(
            // The first hour's label sits half above the grid; blocks are
            // already kept inside the hours.
            clipBehavior: Clip.none,
            children: [
              // Hour lines and labels.
              for (var h = 0; h <= hours; h++)
                Positioned(
                  top: h * AppSizes.dailyHourHeight,
                  left: 0,
                  right: 0,
                  child: Row(
                    children: [
                      SizedBox(
                        width: AppSizes.dailyTimeLabelWidth,
                        child: Transform.translate(
                          offset: const Offset(0, -AppSpacing.sm),
                          child: h == hours && h > 0
                              ? const SizedBox.shrink()
                              : Text(
                                  formatMinutes(
                                    context,
                                    (widget.startHour + h) * 60,
                                  ),
                                  style: muted,
                                ),
                        ),
                      ),
                      Expanded(
                        child: Divider(height: 1, color: scheme.outlineVariant),
                      ),
                    ],
                  ),
                ),
              if (_hover != null)
                Positioned(
                  key: const Key('schedule-drop-slot'),
                  top: _y(_hover!),
                  left: AppSizes.dailyTimeLabelWidth,
                  right: 0,
                  height: AppSizes.dailyHourHeight / 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                  ),
                ),
              for (final b in shown)
                Positioned(
                  top: _y(b.start < _first ? _first : b.start),
                  height:
                      _y(b.end > _last ? _last : b.end) -
                      _y(b.start < _first ? _first : b.start),
                  left: AppSizes.dailyTimeLabelWidth + area * b.lane / b.lanes,
                  width: area / b.lanes,
                  child: _Block(
                    block: b,
                    category: widget.categoryOf(b.occurrence),
                    onTap: b.occurrence.kind == OccurrenceKind.holiday
                        ? null
                        : () => widget.onOpen(b.occurrence),
                    draggable: widget.onDropTask != null,
                  ),
                ),
              if (widget.now case final now? when now >= _first && now <= _last)
                Positioned(
                  key: const Key('schedule-now'),
                  top: _y(now) - 1,
                  left: AppSizes.dailyTimeLabelWidth - AppSpacing.xs,
                  right: 0,
                  child: Container(height: 2, color: scheme.primary),
                ),
            ],
          ),
        );
      },
    );

    final drop = widget.onDropTask;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (allDay.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: AppSizes.dailyTimeLabelWidth,
                  child: Text(DayScheduleView.allDay, style: muted),
                ),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final o in allDay)
                        InkWell(
                          onTap: o.kind == OccurrenceKind.holiday
                              ? null
                              : () => widget.onOpen(o),
                          child: OccurrenceLabel(
                            occurrence: o,
                            category: widget.categoryOf(o),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (before.isNotEmpty) note(DayScheduleView.earlier(before)),
        const SizedBox(height: AppSpacing.sm),
        if (drop == null)
          grid
        else
          DragTarget<TaskRecord>(
            onWillAcceptWithDetails: (_) => true,
            onMove: (details) {
              final slot = _slotAt(details.offset);
              if (slot != _hover) setState(() => _hover = slot);
            },
            onLeave: (_) => setState(() => _hover = null),
            onAcceptWithDetails: (details) {
              final slot = _slotAt(details.offset);
              setState(() => _hover = null);
              if (slot != null) drop(details.data, slot);
            },
            builder: (context, candidates, rejected) => grid,
          ),
        if (after.isNotEmpty) note(DayScheduleView.later(after)),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.block,
    required this.category,
    required this.onTap,
    required this.draggable,
  });

  final ScheduleBlock block;
  final PlannerCategory? category;
  final VoidCallback? onTap;
  final bool draggable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final o = block.occurrence;
    final color = occurrenceColor(context, o, category);
    final task = o.task;
    final done = task?.status == TaskStatus.completed;
    final short = block.end - block.start < 45;
    final time =
        '${formatMinutes(context, block.start)} – ${formatMinutes(context, block.end)}';
    final body = Padding(
      padding: const EdgeInsets.all(1),
      child: Material(
        color: planner.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          side: BorderSide(color: theme.colorScheme.outlineVariant, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: AppSpacing.xs, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Semantics(
                    label: '${o.title}, $time',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (task != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.xxs,
                                ),
                                child: Icon(
                                  done
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  size: AppSizes.iconSm,
                                  color: color,
                                ),
                              ),
                            Expanded(
                              child: Text(
                                o.title,
                                maxLines: short ? 1 : 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!short)
                          Text(
                            time,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: planner.mutedText,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (task == null || !draggable || done) return body;
    return DraggableTask(task: task, child: body);
  }
}
