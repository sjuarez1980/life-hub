import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/saved_text_field.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/daily/daily_providers.dart';
import 'package:life_hub/features/daily/daily_task_row.dart';
import 'package:life_hub/features/daily/domain/day_plan.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The day's heading: date and weekday with previous/next, a date picker
/// and Today; the day's intention; and how much is done.
class DailyHeader extends ConsumerWidget {
  const DailyHeader({required this.compact, super.key});

  static const previousDay = 'Previous day';
  static const nextDay = 'Next day';
  static const pickDate = 'Pick a date';
  static const today = 'Today';
  static const intentionLabel = 'Intention for the day';

  /// "Friday, December 4", with the year when it isn't this year's.
  static String title(LocalDate day, LocalDate today) => day.year == today.year
      ? CalendarLayout.dayTitle(day)
      : '${CalendarLayout.dayTitle(day)}, ${day.year}';

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDayProvider);
    final now = ref.watch(todayProvider);
    final controller = ref.read(shownDayProvider.notifier);
    final note = ref.watch(shownDayNoteProvider).value;
    final snapshot = ref.watch(shownDaySnapshotProvider);
    final theme = Theme.of(context);
    final text = title(day, now);

    Future<void> pick() async {
      final chosen = await showDatePicker(
        context: context,
        initialDate: DateTime(day.year, day.month, day.day),
        firstDate: DateTime(day.year - 5),
        lastDate: DateTime(day.year + 5, 12, 31),
      );
      if (chosen != null) {
        controller.show(LocalDate(chosen.year, chosen.month, chosen.day));
      }
    }

    final heading = Semantics(
      liveRegion: true,
      child: compact
          ? Text(text, style: theme.textTheme.titleLarge)
          : ScriptTitle(text, level: ScriptTitleLevel.card),
    );
    final navigation = [
      IconButton(
        tooltip: previousDay,
        icon: const Icon(Icons.chevron_left),
        onPressed: () => controller.step(-1),
      ),
      IconButton(
        tooltip: nextDay,
        icon: const Icon(Icons.chevron_right),
        onPressed: () => controller.step(1),
      ),
      IconButton(
        tooltip: pickDate,
        icon: const Icon(Icons.calendar_month_outlined),
        onPressed: pick,
      ),
      if (day != now)
        TextButton(onPressed: controller.goToToday, child: const Text(today)),
    ];
    final progress = Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: snapshot.total == 0 ? 0 : snapshot.done / snapshot.total,
            semanticsLabel: daySnapshotText(snapshot),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(daySnapshotText(snapshot), style: theme.textTheme.labelLarge),
      ],
    );
    final intention = SavedTextField(
      key: ValueKey('intention-$day'),
      value: note?.intention ?? '',
      label: intentionLabel,
      onSave: (value) =>
          ref.read(dailyNoteRepositoryProvider).setIntention(day, value),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact) ...[
          heading,
          Wrap(children: navigation),
        ] else
          Row(
            children: [
              Flexible(child: heading),
              ...navigation,
            ],
          ),
        const SizedBox(height: AppSpacing.xs),
        if (compact) ...[
          intention,
          const SizedBox(height: AppSpacing.sm),
          progress,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 3, child: intention),
              const SizedBox(width: AppSpacing.lg),
              Expanded(flex: 2, child: progress),
            ],
          ),
      ],
    );
  }
}

/// A card of the day's tasks.
class DailyTasksCard extends StatelessWidget {
  const DailyTasksCard({
    required this.title,
    required this.icon,
    required this.tasks,
    required this.day,
    required this.empty,
    this.draggable = false,
    this.tone = PlannerCardTone.surface,
    this.action,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<TaskRecord> tasks;
  final LocalDate day;
  final String empty;
  final bool draggable;
  final PlannerCardTone tone;
  final PlannerCardAction? action;

  @override
  Widget build(BuildContext context) => PlannerCard(
    title: title,
    icon: icon,
    tone: tone,
    action: action,
    child: tasks.isEmpty
        ? _Muted(empty)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in tasks)
                DailyTaskRow(
                  key: ValueKey('daily-task-${t.id}'),
                  task: t,
                  day: day,
                  draggable: draggable,
                  showDate: t.dueDate != day,
                ),
            ],
          ),
  );
}

/// What the Daily page calls its sections.
abstract final class DailySections {
  static const focus = 'Top priorities';
  static const focusEmpty =
      "Nothing on Today's Focus yet. Use a task's menu to add it.";
  static const checklist = 'Tasks';
  static const checklistEmpty = 'No other tasks today.';
  static const addTask = 'Add task';
  static const calls = 'Calls and messages';
  static const errands = 'Errands';
  static const meals = 'Meals';
  static const mealsMessage =
      "Today's meals will show here once the Meal Planner is ready.";
  static const wellness = 'Water and wellness';
  static const wellnessMessage =
      'Water and wellness shortcuts will show here once Health is ready.';
  static const notes = 'Notes';
  static const notesHint = 'Notes for the day';
}

/// Unfinished tasks from the day before, each with one tap to move it to
/// the shown day (moved, not copied).
class FromYesterdayCard extends ConsumerWidget {
  const FromYesterdayCard({required this.tasks, required this.day, super.key});

  static const title = 'From yesterday';
  static const moveToday = 'Move to today';
  static const moveAll = 'Move all to today';

  final List<TaskRecord> tasks;
  final LocalDate day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = DailyTaskActions(ref, context, day);
    return PlannerCard(
      title: title,
      icon: Icons.history,
      tone: PlannerCardTone.sand,
      action: tasks.length > 1
          ? PlannerCardAction(
              label: moveAll,
              onPressed: () => ref
                  .read(taskRepositoryProvider)
                  .carryForward(
                    from: day.addDays(-1),
                    to: day.addDays(-1),
                    target: day,
                  ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final t in tasks)
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () => actions.carryToToday(t),
                  child: Text(
                    moveToday,
                    semanticsLabel: '$moveToday: ${t.title}',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Tasks in a category found by name (Calls, Errands), with a button to
/// make the category when there isn't one.
class NamedCategoryCard extends ConsumerWidget {
  const NamedCategoryCard({
    required this.title,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.icon,
    required this.tasks,
    required this.day,
    required this.draggable,
    super.key,
  });

  /// 'Calls are tasks in a "Calls" category. Add one to start.'
  static String noCategory(String name, String what) =>
      '$what are tasks in a "$name" category. Add one to start.';

  /// "Add Calls category".
  static String addCategory(String name) => 'Add $name category';

  /// "No calls today."
  static String none(String title) => 'No ${title.toLowerCase()} today.';

  /// "Add to Calls".
  static String addTo(String name) => 'Add to $name';

  final String title;
  final String categoryName;
  final PlannerCategory categoryColor;
  final String categoryIcon;
  final IconData icon;
  final List<TaskRecord> tasks;
  final LocalDate day;
  final bool draggable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryNamedProvider(categoryName));
    if (category == null) {
      return PlannerCard(
        title: title,
        icon: icon,
        child: EmptyState(
          icon: icon,
          message: noCategory(categoryName, title),
          actionLabel: addCategory(categoryName),
          onAction: () => ref
              .read(categoryRepositoryProvider)
              .add(
                CategoriesCompanion(
                  name: Value(categoryName),
                  color: Value(categoryColor.name),
                  icon: Value(categoryIcon),
                  sort: const Value(100),
                ),
              ),
        ),
      );
    }
    return DailyTasksCard(
      title: title,
      icon: icon,
      tasks: tasks,
      day: day,
      empty: none(title),
      draggable: draggable,
      action: PlannerCardAction(
        label: addTo(categoryName),
        onPressed: () =>
            showTaskEditor(context, due: day, category: category.id),
      ),
    );
  }
}

/// The day's notes.
class DayNotesCard extends ConsumerWidget {
  const DayNotesCard({required this.day, required this.note, super.key});

  final LocalDate day;
  final DailyNoteRecord? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PlannerCard(
    title: DailySections.notes,
    icon: Icons.sticky_note_2_outlined,
    tone: PlannerCardTone.sand,
    child: SavedTextField(
      key: ValueKey('day-notes-$day'),
      value: note?.notes ?? '',
      hint: DailySections.notesHint,
      maxLines: null,
      onSave: (text) =>
          ref.read(dailyNoteRepositoryProvider).setNotes(day, text),
    ),
  );
}

/// What the day before left as reminders for this day.
class RemindersForTodayCard extends StatelessWidget {
  const RemindersForTodayCard({required this.reminders, super.key});

  static const title = 'Reminders for today';

  final List<String> reminders;

  @override
  Widget build(BuildContext context) => PlannerCard(
    title: title,
    icon: Icons.notifications_active_outlined,
    tone: PlannerCardTone.blush,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in reminders)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.arrow_right, size: AppSizes.icon),
                Expanded(child: Text(r)),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Short reminders written today for tomorrow.
class TomorrowRemindersCard extends ConsumerStatefulWidget {
  const TomorrowRemindersCard({
    required this.day,
    required this.note,
    super.key,
  });

  static const title = 'Tomorrow reminders';
  static const hint = 'Remind me tomorrow to…';
  static const add = 'Add reminder';
  static const none = 'Nothing for tomorrow yet.';

  /// "Remove: Call Mom".
  static String remove(String text) => 'Remove: $text';

  final LocalDate day;
  final DailyNoteRecord? note;

  @override
  ConsumerState<TomorrowRemindersCard> createState() =>
      _TomorrowRemindersCardState();
}

class _TomorrowRemindersCardState extends ConsumerState<TomorrowRemindersCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    await ref.read(dailyNoteRepositoryProvider).addReminder(widget.day, text);
  }

  @override
  Widget build(BuildContext context) {
    final reminders = widget.note?.tomorrowReminders ?? const <String>[];
    return PlannerCard(
      title: TomorrowRemindersCard.title,
      icon: Icons.event_note_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reminders.isEmpty) const _Muted(TomorrowRemindersCard.none),
          for (final (i, r) in reminders.indexed)
            Row(
              children: [
                Expanded(child: Text(r)),
                IconButton(
                  tooltip: TomorrowRemindersCard.remove(r),
                  icon: const Icon(Icons.close, size: AppSizes.iconSm),
                  onPressed: () => ref
                      .read(dailyNoteRepositoryProvider)
                      .removeReminder(widget.day, i),
                ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: TomorrowRemindersCard.hint,
                    counterText: '',
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              IconButton(
                tooltip: TomorrowRemindersCard.add,
                icon: const Icon(Icons.add),
                onPressed: _add,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: PlannerColors.of(context).mutedText),
  );
}
