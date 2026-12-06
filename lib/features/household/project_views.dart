import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The route of one project.
String projectPath(String id) => '${AppSection.household.path}/projects/$id';

/// "Kitchen · High priority".
String projectSubtitle(HomeProjectRecord p) => [
  if ((p.area ?? '').trim().isNotEmpty) p.area!.trim(),
  if (p.priority != TaskPriority.none) '${_capital(p.priority.wire)} priority',
].join(' · ');

String _capital(String s) => '${s[0].toUpperCase()}${s.substring(1)}';

/// The projects grouped by room or status, as cards.
class ProjectList extends ConsumerWidget {
  const ProjectList({required this.projects, required this.grouping, super.key});

  final List<HomeProjectRecord> projects;
  final ProjectGrouping grouping;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = Breakpoints.of(width) == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    final groups = groupProjects(projects, grouping);
    final textTheme = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        for (final (title, items) in groups) ...[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, AppSpacing.sm, pad, AppSpacing.sm),
            sliver: SliverToBoxAdapter(
              child: Text('$title (${items.length})', style: textTheme.titleMedium),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: AppSizes.familyCardMaxWidth + AppSpacing.xl,
                mainAxisExtent: ProjectCard.height,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => ProjectCard(project: items[i], showStatus: true),
            ),
          ),
        ],
      ],
    );
  }
}

/// One project: name, room and priority, progress, target date; tap opens
/// it. On the board it has a "Move to" menu.
class ProjectCard extends ConsumerWidget {
  const ProjectCard({required this.project, this.showStatus = false, this.onMove, super.key});

  static const double height = 148;
  static const moveTooltip = 'Move to';

  final HomeProjectRecord project;

  /// Shows the status as a chip (in the list; the board's columns say it).
  final bool showStatus;

  /// Called with the chosen status from the "Move to" menu; no menu when
  /// null.
  final ValueChanged<ProjectStatus>? onMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final today = ref.watch(todayProvider);
    final progress = ref.watch(projectProgressProvider)[project.id] ?? const ProjectProgress(0, 0);
    final target = project.targetDate;
    final late = target != null && project.status != ProjectStatus.done && target.isBefore(today);
    final subtitle = projectSubtitle(project);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(projectPath(project.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(color: muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (showStatus)
                    Chip(
                      label: Text(project.status.label),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  if (onMove != null)
                    PopupMenuButton<ProjectStatus>(
                      tooltip: '$moveTooltip… (${project.name})',
                      icon: const Icon(Icons.more_vert),
                      onSelected: onMove,
                      itemBuilder: (context) => [
                        for (final s in ProjectStatus.values)
                          if (s != project.status)
                            PopupMenuItem(value: s, child: Text('$moveTooltip ${s.label}')),
                      ],
                    ),
                ],
              ),
              const Spacer(),
              LinearProgressIndicator(
                value: progress.fraction,
                semanticsLabel: 'Progress',
                semanticsValue: '${progress.percent}%',
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      progress.hasTasks
                          ? '${progress.label} (${progress.percent}%)'
                          : progress.label,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ),
                  if (target != null)
                    Text(
                      'Target ${EditorFormat.date(target)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: late ? theme.colorScheme.error : muted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Columns by status. On expanded windows the columns sit side by side and
/// cards drag between them; on smaller ones the board scrolls sideways and
/// each card's "Move to" menu moves it.
class ProjectBoard extends ConsumerWidget {
  const ProjectBoard({required this.projects, super.key});

  final List<HomeProjectRecord> projects;

  static const dropHere = 'Drop here';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final size = Breakpoints.of(width);
    final pad = size == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    final columns = boardColumns(projects);
    final repo = ref.read(homeProjectRepositoryProvider);
    void move(HomeProjectRecord p, ProjectStatus s) => unawaited(repo.moveTo(p.id, s));
    final drag = size == WindowSize.expanded;

    Widget column(ProjectStatus status) =>
        BoardColumn(status: status, projects: columns[status]!, draggable: drag, onMove: move);

    if (drag) {
      return Padding(
        padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, s) in ProjectStatus.values.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: column(s)),
            ],
          ],
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
      itemCount: ProjectStatus.values.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
      itemBuilder: (context, i) =>
          SizedBox(width: AppSizes.boardColumnWidth, child: column(ProjectStatus.values[i])),
    );
  }
}

/// One board column: its status, count and cards. With [draggable], cards
/// drag and the column takes cards dropped on it.
class BoardColumn extends StatelessWidget {
  const BoardColumn({
    required this.status,
    required this.projects,
    required this.draggable,
    required this.onMove,
    super.key,
  });

  final ProjectStatus status;
  final List<HomeProjectRecord> projects;
  final bool draggable;
  final void Function(HomeProjectRecord, ProjectStatus) onMove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    Widget body(bool hovering) => Material(
      color: hovering ? planner.blush : planner.card,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Text(
                '${status.label} (${projects.length})',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Expanded(
              child: projects.isEmpty
                  ? Center(
                      child: Text(
                        draggable ? ProjectBoard.dropHere : 'Nothing here',
                        style: theme.textTheme.bodySmall?.copyWith(color: planner.mutedText),
                      ),
                    )
                  : ListView.separated(
                      itemCount: projects.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, i) {
                        final p = projects[i];
                        final card = SizedBox(
                          height: ProjectCard.height,
                          child: ProjectCard(project: p, onMove: (s) => onMove(p, s)),
                        );
                        return draggable ? _Movable(project: p, child: card) : card;
                      },
                    ),
            ),
          ],
        ),
      ),
    );
    if (!draggable) return body(false);
    return DragTarget<HomeProjectRecord>(
      onWillAcceptWithDetails: (d) => d.data.status != status,
      onAcceptWithDetails: (d) => onMove(d.data, status),
      builder: (context, candidates, _) => body(candidates.isNotEmpty),
    );
  }
}

class _Movable extends StatelessWidget {
  const _Movable({required this.project, required this.child});

  final HomeProjectRecord project;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final feedback = Material(
      elevation: AppElevation.overlay,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: SizedBox(width: AppSizes.dragPreviewWidth, child: Text(project.name)),
      ),
    );
    final placeholder = Opacity(opacity: 0.35, child: child);
    return dragNeedsLongPress
        ? LongPressDraggable<HomeProjectRecord>(
            data: project,
            feedback: feedback,
            childWhenDragging: placeholder,
            child: child,
          )
        : Draggable<HomeProjectRecord>(
            data: project,
            feedback: feedback,
            childWhenDragging: placeholder,
            child: child,
          );
  }
}
