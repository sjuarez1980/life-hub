import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Every task for [personId] (not archived): open ones by due date (no
/// date last), then done ones, newest first.
final personTasksProvider = StreamProvider.autoDispose
    .family<List<TaskRecord>, String>(
      (ref, personId) => ref
          .watch(taskRepositoryProvider)
          .watchByPerson(personId)
          .map(sortFamilyTasks),
    );

/// Open tasks by due date and time (undated last), then completed ones.
List<TaskRecord> sortFamilyTasks(List<TaskRecord> tasks) {
  int byDue(TaskRecord a, TaskRecord b) {
    final da = a.dueDate;
    final db = b.dueDate;
    if (da == null || db == null) {
      if (da == db) return a.title.compareTo(b.title);
      return da == null ? 1 : -1;
    }
    final byDay = da.compareTo(db);
    if (byDay != 0) return byDay;
    return (a.dueTime ?? '99').compareTo(b.dueTime ?? '99');
  }

  bool done(TaskRecord t) => t.status == TaskStatus.completed;
  return [
    ...tasks.where((t) => !done(t)).toList()..sort(byDue),
    ...tasks.where(done).toList()
      ..sort((a, b) => (b.completedAt ?? b.clientUpdated).compareTo(a.completedAt ?? a.clientUpdated)),
  ];
}

/// "Not started", "In progress"...
String taskStatusLabel(TaskStatus s) {
  final text = s.wire.replaceAll('_', ' ');
  return '${text[0].toUpperCase()}${text.substring(1)}';
}

/// "1 hour before", "At the time".
String taskReminderLabel(int minutes) =>
    reminderChoices[minutes] ??
    (minutes % 60 == 0 ? '${minutes ~/ 60} h before' : '$minutes min before');

/// A profile's tasks: who it is for, due date, status and reminder; tick
/// to finish, tap to edit.
class FamilyTasksCard extends ConsumerStatefulWidget {
  const FamilyTasksCard({required this.member, super.key});

  final FamilyMemberRecord member;

  static const showDone = 'Show done';
  static const hideDone = 'Hide done';

  @override
  ConsumerState<FamilyTasksCard> createState() => _FamilyTasksCardState();
}

class _FamilyTasksCardState extends ConsumerState<FamilyTasksCard> {
  bool _showDone = false;

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final all = ref.watch(personTasksProvider(member.id)).value ?? const <TaskRecord>[];
    final done = all.where((t) => t.status == TaskStatus.completed).length;
    final shown = [
      for (final t in all)
        if (_showDone || t.status != TaskStatus.completed) t,
    ];
    return PlannerCard(
      title: 'Tasks for ${member.name}',
      icon: Icons.check_circle_outline,
      action: PlannerCardAction(
        label: 'Add task',
        onPressed: () => unawaited(showTaskEditor(context, personId: member.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shown.isEmpty)
            Text(
              all.isEmpty
                  ? 'No tasks for ${member.name} yet.'
                  : 'All done!',
            ),
          for (final t in shown) FamilyTaskTile(task: t, member: member),
          if (done > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _showDone = !_showDone),
                child: Text(
                  _showDone ? FamilyTasksCard.hideDone : '${FamilyTasksCard.showDone} ($done)',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One task on a profile.
class FamilyTaskTile extends ConsumerWidget {
  const FamilyTaskTile({required this.task, required this.member, super.key});

  final TaskRecord task;
  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final today = ref.watch(todayProvider);
    final done = task.status == TaskStatus.completed;
    final due = task.dueDate;
    final overdue = !done && task.status.isOpen && due != null && due.isBefore(today);
    final reminder = due == null || task.reminderMinutes.isEmpty ? null : task.reminderMinutes.first;
    final repo = ref.read(taskRepositoryProvider);
    final details = <Widget>[
      _Detail(
        icon: Icons.person_outline,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MemberAvatar.of(member, size: AppSizes.iconSm + AppSpacing.xs),
            const SizedBox(width: AppSpacing.xs),
            Text('For ${member.name}'),
          ],
        ),
      ),
      _Detail(
        icon: Icons.event_outlined,
        color: overdue ? theme.colorScheme.error : null,
        child: Text(
          due == null
              ? 'No due date'
              : '${due == today ? 'Today' : EditorFormat.date(due)}'
                    '${task.dueTime == null ? '' : ' · ${EditorFormat.time(context, task.dueTime!)}'}'
                    '${overdue ? ' · overdue' : ''}',
        ),
      ),
      _Detail(icon: Icons.flag_outlined, child: Text(taskStatusLabel(task.status))),
      if (reminder != null)
        _Detail(icon: Icons.notifications_outlined, child: Text(taskReminderLabel(reminder))),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: done,
        semanticLabel: done ? 'Mark ${task.title} not done' : 'Mark ${task.title} done',
        onChanged: (on) => unawaited(on ?? false ? repo.complete(task.id) : repo.reopen(task.id)),
      ),
      title: Text(
        task.title,
        style: done ? theme.textTheme.bodyLarge?.copyWith(decoration: TextDecoration.lineThrough, color: muted) : null,
      ),
      subtitle: DefaultTextStyle.merge(
        style: theme.textTheme.bodySmall?.copyWith(color: muted),
        child: Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.xs, children: details),
      ),
      onTap: () => unawaited(showTaskEditor(context, task: task)),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.child, this.color});

  final IconData icon;
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = color == null ? null : TextStyle(color: color);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconSm, color: color),
        const SizedBox(width: AppSpacing.xs),
        if (style == null) child else DefaultTextStyle.merge(style: style, child: child),
      ],
    );
  }
}

