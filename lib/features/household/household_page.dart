import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/project_detail.dart';
import 'package:life_hub/features/household/project_editor.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:material_ui/material_ui.dart';

/// The Home & Household page: home projects as a list (by room or status)
/// or a board (by status). A project opens as its own screen
/// (`/household/projects/<id>`).
class HouseholdPage extends ConsumerWidget {
  const HouseholdPage({this.projectId, super.key});

  static const addLabel = 'New project';
  static const listLabel = 'List';
  static const boardLabel = 'Board';
  static const groupLabel = 'Group by';

  /// The project open, from the route.
  final String? projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = Breakpoints.of(width) == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    final id = projectId;
    if (id != null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(pad, AppSpacing.sm, pad, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.projectDetailMaxWidth),
            child: ProjectDetail(
              key: ValueKey(id),
              projectId: id,
              onBack: () => context.go(AppSection.household.path),
            ),
          ),
        ),
      );
    }

    Future<void> add() async {
      final created = await showProjectEditor(context);
      if (created != null && context.mounted) context.go(projectPath(created));
    }

    final projects = ref.watch(homeProjectsProvider).value;
    final (view, grouping) = ref.watch(projectViewProvider);
    final views = ref.read(projectViewProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          section: AppSection.household,
          actions: [
            if (projects != null && projects.isNotEmpty)
              FilledButton.icon(
                onPressed: () => unawaited(add()),
                icon: const Icon(Icons.add),
                label: const Text(addLabel),
              ),
          ],
        ),
        if (projects != null && projects.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<ProjectView>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ProjectView.list,
                      icon: Icon(Icons.view_list_outlined),
                      label: Text(listLabel),
                    ),
                    ButtonSegment(
                      value: ProjectView.board,
                      icon: Icon(Icons.view_kanban_outlined),
                      label: Text(boardLabel),
                    ),
                  ],
                  selected: {view},
                  onSelectionChanged: (s) => views.show(s.first),
                ),
                if (view == ProjectView.list)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('$groupLabel '),
                      SegmentedButton<ProjectGrouping>(
                        showSelectedIcon: false,
                        segments: [
                          for (final g in ProjectGrouping.values)
                            ButtonSegment(value: g, label: Text(g.label)),
                        ],
                        selected: {grouping},
                        onSelectionChanged: (s) => views.groupBy(s.first),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        Expanded(
          child: switch (projects) {
            null => const Center(child: CircularProgressIndicator()),
            [] => Center(
              child: EmptyState(
                icon: AppSection.household.icon,
                message: AppSection.household.emptyMessage,
                actionLabel: addLabel,
                onAction: () => unawaited(add()),
              ),
            ),
            final all =>
              view == ProjectView.board
                  ? ProjectBoard(projects: all)
                  : ProjectList(projects: all, grouping: grouping),
          },
        ),
      ],
    );
  }
}
