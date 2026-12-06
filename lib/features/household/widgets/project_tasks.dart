import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// A project's progress: a bar and "3 of 8 tasks done (38%)".
class ProjectProgressCard extends ConsumerWidget {
  const ProjectProgressCard({required this.projectId, super.key});

  final String projectId;

  static const title = 'Progress';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(projectTasksProvider(projectId)).value ?? const <TaskRecord>[];
    final progress = ProjectProgress.of(tasks);
    final theme = Theme.of(context);
    return PlannerCard(
      title: title,
      icon: Icons.trending_up,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('${progress.percent}%', style: theme.textTheme.headlineSmall),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(progress.label)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(
            value: progress.fraction,
            semanticsLabel: title,
            semanticsValue: '${progress.percent}%',
          ),
        ],
      ),
    );
  }
}

/// A project's tasks with their subtasks: tick to finish, tap to edit, the
/// menu adds a subtask or deletes. They are ordinary Home tasks, so dated
/// ones also show on the Daily and Weekly pages.
class ProjectTasksCard extends ConsumerStatefulWidget {
  const ProjectTasksCard({required this.projectId, super.key});

  final String projectId;

  static const title = 'Tasks';
  static const addHint = 'Add a task';
  static const empty = 'Break the project into tasks. Give them dates to see them on your days.';
  static const addSubtask = 'Add subtask';
  static const edit = 'Edit';
  static const delete = 'Delete';

  @override
  ConsumerState<ProjectTasksCard> createState() => _ProjectTasksCardState();
}

class _ProjectTasksCardState extends ConsumerState<ProjectTasksCard> {
  final _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final title = _add.text.trim();
    if (title.isEmpty) return;
    _add.clear();
    await ref.read(homeProjectRepositoryProvider).addTask(widget.projectId, title);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(projectTasksProvider(widget.projectId)).value ?? const <TaskRecord>[];
    final tree = taskTree(tasks);
    return PlannerCard(
      title: ProjectTasksCard.title,
      icon: Icons.checklist,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tree.isEmpty) const Text(ProjectTasksCard.empty),
          for (final node in tree) ...[
            ProjectTaskRow(projectId: widget.projectId, task: node.task),
            for (final child in node.children)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xl),
                child: ProjectTaskRow(projectId: widget.projectId, task: child.task, subtask: true),
              ),
          ],
          TextField(
            controller: _add,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: ProjectTasksCard.addHint,
              suffixIcon: IconButton(
                tooltip: ProjectTasksCard.addHint,
                icon: const Icon(Icons.add),
                onPressed: () => unawaited(_addTask()),
              ),
            ),
            onSubmitted: (_) => unawaited(_addTask()),
          ),
        ],
      ),
    );
  }
}

/// One task or subtask of a project.
class ProjectTaskRow extends ConsumerWidget {
  const ProjectTaskRow({
    required this.projectId,
    required this.task,
    this.subtask = false,
    super.key,
  });

  final String projectId;
  final TaskRecord task;
  final bool subtask;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final today = ref.watch(todayProvider);
    final done = task.status == TaskStatus.completed;
    final due = task.dueDate;
    final overdue = !done && task.status.isOpen && due != null && due.isBefore(today);
    final tasks = ref.read(taskRepositoryProvider);
    final projects = ref.read(homeProjectRepositoryProvider);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: subtask,
      leading: Checkbox(
        value: done,
        semanticLabel: done ? 'Mark ${task.title} not done' : 'Mark ${task.title} done',
        onChanged: (on) => unawaited(on ?? false ? tasks.complete(task.id) : tasks.reopen(task.id)),
      ),
      title: Text(
        task.title,
        style: done
            ? theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: muted,
              )
            : null,
      ),
      subtitle: due == null
          ? null
          : Text(
              '${due == today ? 'Today' : EditorFormat.date(due)}${overdue ? ' · overdue' : ''}',
              style: TextStyle(color: overdue ? theme.colorScheme.error : muted),
            ),
      trailing: PopupMenuButton<String>(
        tooltip: 'More for ${task.title}',
        onSelected: (choice) async {
          switch (choice) {
            case ProjectTasksCard.addSubtask:
              final title = await askTaskTitle(context, ProjectTasksCard.addSubtask);
              if (title != null) {
                await projects.addTask(projectId, title, parentTaskId: task.id);
              }
            case ProjectTasksCard.edit:
              if (context.mounted) await showTaskEditor(context, task: task);
            case ProjectTasksCard.delete:
              await projects.deleteTask(task.id);
          }
        },
        itemBuilder: (context) => [
          if (!subtask)
            const PopupMenuItem(
              value: ProjectTasksCard.addSubtask,
              child: Text(ProjectTasksCard.addSubtask),
            ),
          const PopupMenuItem(value: ProjectTasksCard.edit, child: Text(ProjectTasksCard.edit)),
          const PopupMenuItem(value: ProjectTasksCard.delete, child: Text(ProjectTasksCard.delete)),
        ],
      ),
      onTap: () => unawaited(showTaskEditor(context, task: task)),
    );
  }
}

/// Asks for a task's title; null when cancelled.
Future<String?> askTaskTitle(BuildContext context, String title) => showDialog<String>(
  context: context,
  builder: (_) => _TitleDialog(title: title),
);

class _TitleDialog extends StatefulWidget {
  const _TitleDialog({required this.title});

  final String title;

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: 'Task'),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      FilledButton(onPressed: _submit, child: const Text('Add')),
    ],
  );
}
