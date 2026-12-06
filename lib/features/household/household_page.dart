import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/home_overview_view.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/inventory_views.dart';
import 'package:life_hub/features/household/maintenance_detail.dart';
import 'package:life_hub/features/household/maintenance_editor.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/household/project_detail.dart';
import 'package:life_hub/features/household/project_editor.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:life_hub/features/household/routine_editor.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/household/routine_views.dart';
import 'package:material_ui/material_ui.dart';

/// The Household page's tabs, each with its route.
enum HouseholdTab {
  overview('Overview', Icons.dashboard_outlined, '/household'),
  projects('Projects', Icons.construction_outlined, HouseholdPaths.projects),
  maintenance('Maintenance', Icons.event_repeat_outlined, '/household/maintenance'),
  routines('Routines', Icons.cleaning_services_outlined, HouseholdPaths.routines),
  inventory('Inventory', Icons.inventory_2_outlined, inventoryListPath);

  const HouseholdTab(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}

/// The Home & Household page: the Overview (`/household`), Projects (a list by room or status, or a
/// board by status), Maintenance (recurring jobs by when they're due),
/// Routines (a board by how often) and, when turned on in Settings, the
/// Inventory. A project opens at `/household/projects/<id>` and a
/// maintenance item at `/household/maintenance/<id>`.
class HouseholdPage extends ConsumerWidget {
  const HouseholdPage({this.projectId, this.tab = HouseholdTab.overview, this.itemId, super.key});

  static const addLabel = 'New project';
  static const addItemLabel = 'Add item';
  static const starterLabel = 'Starter checklist';
  static const listLabel = 'List';
  static const boardLabel = 'Board';
  static const groupLabel = 'Group by';
  static const projectsLabel = 'Projects';
  static const maintenanceLabel = 'Maintenance';
  static const addRoutineLabel = 'New routine';
  static const addInventoryLabel = 'Add to inventory';
  static const routinesEmpty =
      'Set up chores that come round again: trash night, weekly vacuuming, '
      'a monthly deep clean. Due ones show on the Daily page.';
  static const inventoryEmpty =
      'List what you own, where it is, what it cost and when its warranty '
      'ends. Warranties ending soon show in the reminder center.';
  static const inventoryOff =
      'The home inventory is turned off. Turn it on in Settings, under '
      'Optional sections.';
  static const maintenanceEmpty =
      'Keep track of filters, gutters, detectors and other upkeep. Start '
      'from the starter checklist or add your own.';

  /// The project open, from the route.
  final String? projectId;

  /// The tab shown, from the route.
  final HouseholdTab tab;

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
          onBack: () => context.go(HouseholdPaths.projects),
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

    final showInventory = ref.watch(showInventoryProvider);
    final tabs = Padding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
      child: Align(
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<HouseholdTab>(
            showSelectedIcon: false,
            segments: [
              for (final t in HouseholdTab.values)
                if (t != HouseholdTab.inventory || showInventory || tab == t)
                  ButtonSegment(value: t, icon: Icon(t.icon), label: Text(t.label)),
            ],
            selected: {tab},
            onSelectionChanged: (s) => context.go(s.first.path),
          ),
        ),
      ),
    );
    return switch (tab) {
      HouseholdTab.overview => _OverviewTab(tabs: tabs),
      HouseholdTab.projects => _ProjectsTab(tabs: tabs, pad: pad),
      HouseholdTab.maintenance => _MaintenanceTab(tabs: tabs),
      HouseholdTab.routines => _RoutinesTab(tabs: tabs),
      HouseholdTab.inventory => _InventoryTab(tabs: tabs, enabled: showInventory),
    };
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

class _RoutinesTab extends ConsumerWidget {
  const _RoutinesTab({required this.tabs});

  final Widget tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void add() => unawaited(showRoutineEditor(context));
    final routines = ref.watch(routinesProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          section: AppSection.household,
          actions: [
            if (routines != null && routines.isNotEmpty)
              FilledButton.icon(
                onPressed: add,
                icon: const Icon(Icons.add),
                label: const Text(HouseholdPage.addRoutineLabel),
              ),
          ],
        ),
        tabs,
        Expanded(
          child: switch (routines) {
            null => const Center(child: CircularProgressIndicator()),
            [] => Center(
              child: EmptyState(
                icon: HouseholdTab.routines.icon,
                message: HouseholdPage.routinesEmpty,
                actionLabel: HouseholdPage.addRoutineLabel,
                onAction: add,
              ),
            ),
            final all => RoutineBoard(routines: all),
          },
        ),
      ],
    );
  }
}

class _InventoryTab extends ConsumerWidget {
  const _InventoryTab({required this.tabs, required this.enabled});

  final Widget tabs;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void add() => unawaited(showInventoryEditor(context));
    final items = ref.watch(inventoryItemsProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          section: AppSection.household,
          actions: [
            if (enabled && items != null && items.isNotEmpty)
              FilledButton.icon(
                onPressed: add,
                icon: const Icon(Icons.add),
                label: const Text(HouseholdPage.addInventoryLabel),
              ),
          ],
        ),
        tabs,
        Expanded(
          child: !enabled
              ? Center(
                  child: EmptyState(
                    icon: HouseholdTab.inventory.icon,
                    message: HouseholdPage.inventoryOff,
                  ),
                )
              : switch (items) {
                  null => const Center(child: CircularProgressIndicator()),
                  [] => Center(
                    child: EmptyState(
                      icon: HouseholdTab.inventory.icon,
                      message: HouseholdPage.inventoryEmpty,
                      actionLabel: HouseholdPage.addInventoryLabel,
                      onAction: add,
                    ),
                  ),
                  final all => InventoryList(items: all),
                },
        ),
      ],
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.tabs});

  final Widget tabs;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeader(section: AppSection.household),
      tabs,
      const Expanded(child: HomeOverview()),
    ],
  );
}
