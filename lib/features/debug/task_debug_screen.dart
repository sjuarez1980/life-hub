import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/shell/sync_status_indicator.dart';
import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/tasks/domain/recurrence.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// How a task made on the debug screen repeats.
enum DebugRepeat {
  never('Never'),
  daily('Daily'),
  weekly('Weekly on this weekday'),
  monthlyByDate('Monthly on this date'),
  monthlyByWeekday('Monthly on this weekday'),
  yearly('Yearly');

  const DebugRepeat(this.label);

  final String label;

  /// The rule for a task starting on [date], or null.
  String? ruleFor(LocalDate date) => switch (this) {
    never => null,
    daily => Recurrence.daily(),
    weekly => Recurrence.weekly({date.weekday}),
    monthlyByDate => Recurrence.monthlyByDate(date.day),
    monthlyByWeekday => Recurrence.monthlyByWeekday(
      date.day > 28 ? -1 : (date.day - 1) ~/ 7 + 1,
      date.weekday,
    ),
    yearly => Recurrence.yearly(),
  };
}

/// Debug only: the task data layer through its providers. Add tasks
/// (optionally due today and repeating), complete them, put them on
/// Today's Focus, and see the default categories.
class TaskDebugScreen extends ConsumerStatefulWidget {
  const TaskDebugScreen({super.key});

  static const title = 'Tasks (debug)';
  static const noTasks = 'No tasks yet. Add one above.';
  static const noCategories = 'No categories yet.';

  @override
  ConsumerState<TaskDebugScreen> createState() => _TaskDebugScreenState();
}

class _TaskDebugScreenState extends ConsumerState<TaskDebugScreen> {
  final _newTitle = TextEditingController();
  bool _dueToday = true;
  DebugRepeat _repeat = DebugRepeat.never;

  @override
  void dispose() {
    _newTitle.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final title = _newTitle.text.trim();
    if (title.isEmpty) return;
    final today = ref.read(todayProvider);
    await ref
        .read(taskRepositoryProvider)
        .add(
          TasksCompanion(
            title: Value(title),
            dueDate: Value(_dueToday ? today : null),
            recurrence: Value(_repeat.ruleFor(today)),
          ),
        );
    _newTitle.clear();
  }

  @override
  Widget build(BuildContext context) {
    final sync = SyncScope.of(context);
    final today = ref.watch(todayProvider);
    return Material(
      child: SubPage(
        title: TaskDebugScreen.title,
        onBack: () => context.canPop() ? context.pop() : context.go('/settings'),
        children: [
          Row(
            children: [
              const SyncStatusIndicator(),
              const Spacer(),
              TextButton.icon(
                onPressed: () => sync.syncNow(retryFailed: true),
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _newTitle,
            decoration: const InputDecoration(labelText: 'New task title'),
            maxLength: 500,
            onSubmitted: (_) => _add(),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                label: const Text('Due today'),
                selected: _dueToday,
                onSelected: (value) => setState(() => _dueToday = value),
              ),
              DropdownButton<DebugRepeat>(
                value: _repeat,
                onChanged: (value) => setState(() => _repeat = value ?? _repeat),
                items: [
                  for (final repeat in DebugRepeat.values)
                    DropdownMenuItem(
                      value: repeat,
                      child: Text('Repeats: ${repeat.label}'),
                    ),
                ],
              ),
              FilledButton(onPressed: _add, child: const Text('Add task')),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Heading('Categories'),
          const _CategoryChips(),
          const SizedBox(height: AppSpacing.lg),
          _TaskSection(heading: 'Overdue', tasks: ref.watch(overdueTasksProvider)),
          _TaskSection(
            heading: "Today's focus",
            tasks: ref.watch(focusTasksProvider(today)),
          ),
          _TaskSection(heading: 'Due today', tasks: ref.watch(tasksDueOnProvider(today))),
          _TaskSection(
            heading: 'All tasks',
            tasks: ref.watch(allTasksProvider),
            empty: TaskDebugScreen.noTasks,
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    if (categories.isEmpty) return const Text(TaskDebugScreen.noCategories);
    final colors = PlannerCategory.values.asNameMap();
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final category in categories)
          Chip(
            avatar: colors[category.color] == null
                ? null
                // The chip's label already names it.
                : ExcludeSemantics(child: CategoryDot(colors[category.color]!)),
            label: Text(category.name),
          ),
      ],
    );
  }
}

/// A heading and its tasks. Sections other than "All tasks" are hidden
/// when empty.
class _TaskSection extends StatelessWidget {
  const _TaskSection({required this.heading, required this.tasks, this.empty});

  final String heading;
  final AsyncValue<List<TaskRecord>> tasks;
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final list = tasks.value ?? const <TaskRecord>[];
    if (list.isEmpty && empty == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading('$heading (${list.length})'),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(empty!, textAlign: TextAlign.center),
            ),
          for (final task in list) _TaskTile(task: task),
        ],
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({required this.task});

  final TaskRecord task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(taskRepositoryProvider);
    final today = ref.watch(todayProvider);
    final muted = PlannerColors.of(context).mutedText;
    final done = task.status == TaskStatus.completed;
    final onFocus = task.focusDate == today;
    final details = [
      if (task.dueDate != null) 'due ${task.dueDate}',
      if (task.recurrence != null) 'repeats',
      task.status.wire.replaceAll('_', ' '),
      switch (task.syncState) {
        SyncState.synced => 'synced',
        SyncState.pending => 'waiting to sync',
        SyncState.error => 'refused by the server',
      },
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: done,
        semanticLabel: done ? 'Reopen ${task.title}' : 'Complete ${task.title}',
        onChanged: (_) => done ? repo.reopen(task.id) : repo.complete(task.id),
      ),
      onTap: () => showTaskEditor(context, task: task),
      title: Text(
        task.title,
        style: done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: Text(details, style: TextStyle(color: muted)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: onFocus
                ? 'Take ${task.title} off today\'s focus'
                : 'Add ${task.title} to today\'s focus',
            onPressed: () => repo.setFocus(task.id, onFocus ? null : today),
            icon: Icon(onFocus ? Icons.star : Icons.star_outline),
          ),
          IconButton(
            tooltip: 'Delete ${task.title}',
            onPressed: () => repo.delete(task.id),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
