import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/card_columns.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/project_editor.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:life_hub/features/household/widgets/project_materials.dart';
import 'package:life_hub/features/household/widgets/project_photos.dart';
import 'package:life_hub/features/household/widgets/project_tasks.dart';
import 'package:material_ui/material_ui.dart';

/// One project: its details, progress, tasks with subtasks, photos,
/// materials and spending.
class ProjectDetail extends ConsumerWidget {
  const ProjectDetail({required this.projectId, required this.onBack, super.key});

  static const gone = 'This project was deleted.';
  static const backTooltip = 'Back to Home';
  static const statusTooltip = 'Change status';

  final String projectId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(homeProjectProvider(projectId));
    final project = value.value;
    final back = IconButton(
      tooltip: backTooltip,
      icon: const Icon(Icons.arrow_back),
      onPressed: onBack,
    );
    if (project == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          back,
          Expanded(
            child: Center(
              child: value.isLoading ? const CircularProgressIndicator() : const Text(gone),
            ),
          ),
        ],
      );
    }
    final theme = Theme.of(context);
    final subtitle = projectSubtitle(project);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        Row(
          children: [
            back,
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.name, style: theme.textTheme.headlineSmall),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: PlannerColors.of(context).mutedText,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<ProjectStatus>(
              tooltip: statusTooltip,
              onSelected: (s) =>
                  unawaited(ref.read(homeProjectRepositoryProvider).moveTo(project.id, s)),
              itemBuilder: (context) => [
                for (final s in ProjectStatus.values)
                  CheckedPopupMenuItem(
                    value: s,
                    checked: s == project.status,
                    child: Text(s.label),
                  ),
              ],
              child: Chip(
                avatar: const Icon(Icons.swap_horiz, size: AppSizes.iconSm),
                label: Text(project.status.label),
              ),
            ),
            IconButton(
              tooltip: ProjectEditor.editTitle,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => unawaited(showProjectEditor(context, project: project)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        CardColumns(
          children: [
            ProjectProgressCard(projectId: project.id),
            ProjectTasksCard(projectId: project.id),
            ProjectAboutCard(project: project),
            ProjectPhotosCard(projectId: project.id),
            ProjectMaterialsCard(project: project),
            ProjectSpendingCard(project: project),
          ],
        ),
      ],
    );
  }
}

/// A project's details: dates, budget, description and notes.
class ProjectAboutCard extends StatelessWidget {
  const ProjectAboutCard({required this.project, super.key});

  final HomeProjectRecord project;

  static const title = 'About';

  @override
  Widget build(BuildContext context) {
    final p = project;
    final rows = <(IconData, String, String)>[
      if (p.startDate != null)
        (Icons.play_arrow_outlined, 'Start', EditorFormat.date(p.startDate!)),
      if (p.targetDate != null) (Icons.flag_outlined, 'Target', EditorFormat.date(p.targetDate!)),
      if (p.budgetCents != null) (Icons.savings_outlined, 'Budget', formatCents(p.budgetCents!)),
      if ((p.description ?? '').isNotEmpty) (Icons.notes, 'Description', p.description!),
      if ((p.notes ?? '').isNotEmpty) (Icons.sticky_note_2_outlined, 'Notes', p.notes!),
    ];
    return PlannerCard(
      title: title,
      icon: Icons.info_outline,
      action: PlannerCardAction(
        label: 'Edit',
        onPressed: () => unawaited(showProjectEditor(context, project: project)),
      ),
      child: rows.isEmpty
          ? const Text('Add dates, a budget or notes with Edit.')
          : Column(
              children: [
                for (final (icon, label, value) in rows)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: Icon(icon),
                    title: Text(label),
                    subtitle: Text(value),
                  ),
              ],
            ),
    );
  }
}
