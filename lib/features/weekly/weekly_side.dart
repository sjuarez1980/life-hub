import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/checklist_row.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/progress_ring.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/data/weekly_plan_repository.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';
import 'package:material_ui/material_ui.dart';

/// How many of a week's priorities were written down, and how many of
/// those are done.
({int planned, int done}) priorityProgress(List<WeeklyPriority> priorities) {
  final planned = priorities.where((p) => !p.isEmpty).toList();
  return (planned: planned.length, done: planned.where((p) => p.done).length);
}

/// "2 of 3 priorities done" or "No priorities set yet."
String priorityProgressText(({int planned, int done}) progress) =>
    progress.planned == 0
    ? 'No priorities set yet.'
    : '${progress.done} of ${progress.planned} '
          '${progress.planned == 1 ? 'priority' : 'priorities'} done';

/// A text field that saves what is typed: shortly after typing stops, when
/// it loses focus, and when it goes away. Shows changes made elsewhere
/// (another device) while it isn't being edited.
class SavedTextField extends StatefulWidget {
  const SavedTextField({
    required this.value,
    required this.onSave,
    this.label,
    this.hint,
    this.maxLines = 1,
    this.dense = false,
    super.key,
  });

  /// How long typing must pause before saving.
  static const saveDelay = Duration(milliseconds: 600);

  final String value;
  final void Function(String text) onSave;
  final String? label;
  final String? hint;
  final int? maxLines;
  final bool dense;

  @override
  State<SavedTextField> createState() => _SavedTextFieldState();
}

class _SavedTextFieldState extends State<SavedTextField> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  Timer? _timer;
  late String _saved = widget.value;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _save();
    });
  }

  @override
  void didUpdateWidget(SavedTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && !_focus.hasFocus && _timer == null) {
      _controller.text = widget.value;
      _saved = widget.value;
    }
  }

  void _save() {
    _timer?.cancel();
    _timer = null;
    final text = _controller.text;
    if (text.trim() == _saved.trim()) return;
    _saved = text;
    widget.onSave(text);
  }

  @override
  void dispose() {
    _save();
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    maxLines: widget.maxLines,
    minLines: 1,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      isDense: widget.dense,
    ),
    onChanged: (_) {
      _timer?.cancel();
      _timer = Timer(SavedTextField.saveDelay, _save);
    },
    onSubmitted: (_) => _save(),
  );
}

/// The week's top three priorities and focus statement.
class PrioritiesCard extends ConsumerWidget {
  const PrioritiesCard({
    required this.weekStart,
    required this.plan,
    super.key,
  });

  static const title = 'Top 3 priorities';
  static const focusLabel = "This week's focus";

  /// "Priority 1" ... the label of each line.
  static String priorityLabel(int index) => 'Priority ${index + 1}';

  final LocalDate weekStart;
  final WeeklyPlanRecord? plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(weeklyPlanRepositoryProvider);
    final priorities = WeeklyPlanRepository.prioritiesOf(plan);
    final progress = priorityProgress(priorities);
    return PlannerCard(
      key: ValueKey('priorities-$weekStart'),
      title: title,
      icon: Icons.flag_outlined,
      tone: PlannerCardTone.blush,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            priorityProgressText(progress),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          for (final (i, p) in priorities.indexed)
            Row(
              children: [
                Checkbox(
                  value: p.done,
                  semanticLabel: priorityLabel(i),
                  onChanged: p.isEmpty
                      ? null
                      : (done) => repo.setPriority(
                          weekStart,
                          i,
                          p.copyWith(done: done ?? false),
                        ),
                ),
                Expanded(
                  child: SavedTextField(
                    key: ValueKey('priority-$weekStart-$i'),
                    value: p.title,
                    hint: priorityLabel(i),
                    dense: true,
                    onSave: (text) => repo.setPriority(
                      weekStart,
                      i,
                      WeeklyPriority(text, done: p.done),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
          SavedTextField(
            key: ValueKey('focus-$weekStart'),
            value: plan?.focus ?? '',
            label: focusLabel,
            maxLines: 3,
            onSave: (text) => repo.setFocus(weekStart, text),
          ),
        ],
      ),
    );
  }
}

/// Open high-priority tasks due this week.
class DeadlinesCard extends StatelessWidget {
  const DeadlinesCard({
    required this.tasks,
    required this.onComplete,
    super.key,
  });

  static const title = 'Deadlines';
  static const none = 'No high-priority deadlines this week.';

  /// The deadlines among [weekTasks].
  static List<TaskRecord> pick(List<TaskRecord> weekTasks) => [
    for (final t in weekTasks)
      if (t.priority == TaskPriority.high && t.status != TaskStatus.archived) t,
  ];

  final List<TaskRecord> tasks;
  final void Function(TaskRecord task, bool done) onComplete;

  @override
  Widget build(BuildContext context) => PlannerCard(
    title: title,
    icon: Icons.alarm,
    child: tasks.isEmpty
        ? const _Muted(none)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in tasks)
                ChecklistRow(
                  label: t.title,
                  checked: t.status == TaskStatus.completed,
                  time: t.dueDate == null
                      ? null
                      : CalendarLayout.shortDay(t.dueDate!),
                  onChanged: (done) => onComplete(t, done),
                ),
            ],
          ),
  );
}

/// Tasks in the Errands category.
class ErrandsCard extends ConsumerWidget {
  const ErrandsCard({required this.onComplete, super.key});

  static const title = 'Errands';
  static const noCategory =
      'Errands are tasks in an "Errands" category. Add one to start.';
  static const addCategory = 'Add Errands category';
  static const none = 'No errands this week.';
  static const addErrand = 'Add errand';

  final void Function(TaskRecord task, bool done) onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(errandsCategoryProvider);
    final errands = ref.watch(shownWeekErrandsProvider).value ?? const [];
    final week = ref.watch(shownWeekRangeProvider);
    final today = ref.watch(todayProvider);
    if (category == null) {
      return PlannerCard(
        title: title,
        icon: Icons.shopping_bag_outlined,
        child: EmptyState(
          icon: Icons.shopping_bag_outlined,
          message: noCategory,
          actionLabel: addCategory,
          onAction: () => ref
              .read(categoryRepositoryProvider)
              .add(
                CategoriesCompanion(
                  name: const Value(errandsName),
                  color: Value(PlannerCategory.home.name),
                  icon: const Value('shopping_bag'),
                  sort: const Value(100),
                ),
              ),
        ),
      );
    }
    return PlannerCard(
      title: title,
      icon: Icons.shopping_bag_outlined,
      action: PlannerCardAction(
        label: addErrand,
        onPressed: () => showTaskEditor(
          context,
          due: carryTarget(week, today),
          category: category.id,
        ),
      ),
      child: errands.isEmpty
          ? const _Muted(none)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final t in errands)
                  ChecklistRow(
                    label: t.title,
                    checked: t.status == TaskStatus.completed,
                    time: t.dueDate == null
                        ? null
                        : CalendarLayout.shortDay(t.dueDate!),
                    onChanged: (done) => onComplete(t, done),
                  ),
              ],
            ),
    );
  }
}

/// The week's notes and reminders.
class WeekNotesCard extends ConsumerWidget {
  const WeekNotesCard({required this.weekStart, required this.plan, super.key});

  static const title = 'Notes';
  static const hint = 'Notes and reminders for the week';

  final LocalDate weekStart;
  final WeeklyPlanRecord? plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PlannerCard(
    title: title,
    icon: Icons.sticky_note_2_outlined,
    tone: PlannerCardTone.sand,
    child: SavedTextField(
      key: ValueKey('notes-$weekStart'),
      value: plan?.notes ?? '',
      hint: hint,
      maxLines: null,
      onSave: (text) =>
          ref.read(weeklyPlanRepositoryProvider).setNotes(weekStart, text),
    ),
  );
}

/// A part of the week that a later section fills (meal plan, workouts).
class ComingLaterCard extends StatelessWidget {
  const ComingLaterCard({
    required this.title,
    required this.icon,
    required this.message,
    super.key,
  });

  static const mealPlan = 'Meal plan';
  static const mealMessage =
      'Your meals for the week will show here once the Meal Planner is ready.';
  static const workoutPlan = 'Workout plan';
  static const workoutMessage =
      'Your workouts for the week will show here once Fitness is ready.';

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => PlannerCard(
    title: title,
    icon: icon,
    child: EmptyState(icon: icon, message: message),
  );
}

/// Planned vs completed, and the link to the week's reflection.
class ReflectionCard extends ConsumerWidget {
  const ReflectionCard({
    required this.weekStart,
    required this.plan,
    required this.tasksDone,
    required this.tasksPlanned,
    super.key,
  });

  static const title = 'Planned vs completed';
  static const write = "Write this week's reflection";
  static const edit = 'Edit reflection';
  static const dialogTitle = 'Weekly reflection';
  static const dialogHint = 'What went well? What would you change next week?';
  static const save = 'Save';
  static const cancel = 'Cancel';

  /// "5 of 8 tasks done" or "No tasks this week."
  static String tasksText(int done, int planned) => planned == 0
      ? 'No tasks this week.'
      : '$done of $planned ${planned == 1 ? 'task' : 'tasks'} done';

  final LocalDate weekStart;
  final WeeklyPlanRecord? plan;
  final int tasksDone;
  final int tasksPlanned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progress = priorityProgress(WeeklyPlanRepository.prioritiesOf(plan));
    final reflection = plan?.reflection;
    return PlannerCard(
      title: title,
      icon: Icons.insights_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceEvenly,
            children: [
              ProgressRing(
                value: progress.planned == 0
                    ? null
                    : progress.done / progress.planned,
                caption: 'Priorities',
                centerLabel: '${progress.done}/${progress.planned}',
                detail: priorityProgressText(progress),
              ),
              ProgressRing(
                value: tasksPlanned == 0 ? null : tasksDone / tasksPlanned,
                caption: 'Tasks',
                centerLabel: '$tasksDone/$tasksPlanned',
                detail: tasksText(tasksDone, tasksPlanned),
              ),
            ],
          ),
          if (reflection != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              reflection,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.edit_note),
              label: Text(reflection == null ? write : edit),
              onPressed: () => _openReflection(context, ref, reflection ?? ''),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openReflection(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final repo = ref.read(weeklyPlanRepositoryProvider);
    final text = await showDialog<String>(
      context: context,
      builder: (context) => _ReflectionDialog(initial: current),
    );
    if (text != null) await repo.setReflection(weekStart, text);
  }
}

class _ReflectionDialog extends StatefulWidget {
  const _ReflectionDialog({required this.initial});

  final String initial;

  @override
  State<_ReflectionDialog> createState() => _ReflectionDialogState();
}

class _ReflectionDialogState extends State<_ReflectionDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(ReflectionCard.dialogTitle),
    content: ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: AppSizes.dialogMinWidth,
        maxWidth: AppSizes.dialogMaxWidth,
      ),
      child: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 5,
        maxLines: 12,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: ReflectionCard.dialogHint),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(ReflectionCard.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text(ReflectionCard.save),
      ),
    ],
  );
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
