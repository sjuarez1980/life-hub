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
import 'package:life_hub/features/household/maintenance_detail.dart';
import 'package:life_hub/features/household/maintenance_editor.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/household/project_detail.dart';
import 'package:life_hub/features/household/project_editor.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:material_ui/material_ui.dart';

/// The Home & Household page: Projects (a list by room or status, or a
/// board by status) and Maintenance (recurring jobs by when they're due).
/// A project opens at `/household/projects/<id>`, the maintenance list is
/// `/household/maintenance` and an item opens at
/// `/household/maintenance/<id>`.
class HouseholdPage extends ConsumerWidget {
  const HouseholdPage({this.projectId, this.maintenance = false, this.itemId, super.key});

  static const addLabel = 'New project';
  static const addItemLabel = 'Add item';
  static const starterLabel = 'Starter checklist';
  static const listLabel = 'List';
  static const boardLabel = 'Board';
  static const groupLabel = 'Group by';
  static const projectsLabel = 'Projects';
  static const maintenanceLabel = 'Maintenance';
  static const maintenanceEmpty =
      'Keep track of filters, gutters, detectors and other upkeep. Start '
      'from the starter checklist or add your own.';

  /// The project open, from the route.
  final String? projectId;

  /// Shows Maintenance instead of Projects.
  final bool maintenance;

  /// The maintenance item open, from the route.
  final String? itemId;

  Widget _detail(double pad, Widget child) => Padding(
    padding: EdgeInsets.fromLTRB(pad, AppSpacing.sm, pad, 0),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.projectDetailMaxWidth),
        child: child,
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = Breakpoints.of(width) == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    if (projectId case final id?) {
      return _detail(
        pad,
        ProjectDetail(
          key: ValueKey(id),
          projectId: id,
          onBack: () => context.go(AppSection.household.path),
        ),
      );
    }
    if (itemId case final id?) {
      return _detail(
        pad,
        MaintenanceDetail(
          key: ValueKey(id),
          itemId: id,
          onBack: () => context.go(maintenanceListPath),
        ),
      );
    }

    final tabs = Padding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
      child: Align(
        alignment: Alignment.centerLeft,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: false,
              icon: Icon(Icons.construction_outlined),
              label: Text(projectsLabel),
            ),
            ButtonSegment(
              value: true,
              icon: Icon(Icons.event_repeat_outlined),
              label: Text(maintenanceLabel),
            ),
          ],
          selected: {maintenance},
          onSelectionChanged: (s) =>
              context.go(s.first ? maintenanceListPath : AppSection.household.path),
        ),
      ),
    );
    return maintenance ? _MaintenanceTab(tabs: tabs) : _ProjectsTab(tabs: tabs, pad: pad);
  }
}

class _ProjectsTab extends ConsumerWidget {
  const _ProjectsTab({required this.tabs, required this.pad});

  final Widget tabs;
  final double pad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                label: const Text(HouseholdPage.addLabel),
              ),
          ],
        ),
        tabs,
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
                      label: Text(HouseholdPage.listLabel),
                    ),
                    ButtonSegment(
                      value: ProjectView.board,
                      icon: Icon(Icons.view_kanban_outlined),
                      label: Text(HouseholdPage.boardLabel),
                    ),
                  ],
                  selected: {view},
                  onSelectionChanged: (s) => views.show(s.first),
                ),
                if (view == ProjectView.list)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('${HouseholdPage.groupLabel} '),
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
                actionLabel: HouseholdPage.addLabel,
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

class _MaintenanceTab extends ConsumerWidget {
  const _MaintenanceTab({required this.tabs});

  final Widget tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> add() async {
      final created = await showMaintenanceEditor(context);
      if (created != null && context.mounted) context.go(maintenancePath(created));
    }

    final items = ref.watch(maintenanceItemsProvider).value;
    final starter = OutlinedButton.icon(
      onPressed: () => unawaited(showStarterChecklist(context)),
      icon: const Icon(Icons.checklist),
      label: const Text(HouseholdPage.starterLabel),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          section: AppSection.household,
          actions: [
            if (items != null && items.isNotEmpty) ...[
              starter,
              FilledButton.icon(
                onPressed: () => unawaited(add()),
                icon: const Icon(Icons.add),
                label: const Text(HouseholdPage.addItemLabel),
              ),
            ],
          ],
        ),
        tabs,
        Expanded(
          child: switch (items) {
            null => const Center(child: CircularProgressIndicator()),
            [] => Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EmptyState(
                      icon: Icons.event_repeat_outlined,
                      message: HouseholdPage.maintenanceEmpty,
                      actionLabel: HouseholdPage.addItemLabel,
                      onAction: () => unawaited(add()),
                    ),
                    starter,
                  ],
                ),
              ),
            ),
            final all => MaintenanceList(items: all),
          },
        ),
      ],
    );
  }
}
