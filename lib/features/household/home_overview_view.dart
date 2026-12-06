import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/household/overview_providers.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/household/routine_views.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart' show EditorDates;
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Where the overview's cards link to.
abstract final class HouseholdPaths {
  static const projects = '/household/projects';
  static const routines = '/household/routines';
}

/// "Overdue · Dec 3", "Today", "Tomorrow", "Thu".
String dayLabel(LocalDate day, LocalDate today) {
  if (day.isBefore(today)) return 'Overdue · ${EditorDates.short(day)}';
  if (day == today) return 'Today';
  if (day == today.addDays(1)) return 'Tomorrow';
  return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day.weekday - 1];
}

/// The Home & Household overview: active projects, tasks due, upcoming
/// maintenance, household shopping, the cleaning schedule and seasonal
/// reminders. One column on compact windows, two on medium, three on
/// expanded.
class HomeOverview extends StatelessWidget {
  const HomeOverview({super.key});

  /// How many card columns each window size gets.
  static int columnsFor(WindowSize size) => switch (size) {
    WindowSize.compact => 1,
    WindowSize.medium => 2,
    WindowSize.expanded => 3,
  };

  static const cards = <Widget>[
    ActiveProjectsCard(),
    HomeTasksDueCard(),
    UpcomingMaintenanceCard(),
    HouseholdShoppingCard(),
    CleaningScheduleCard(),
    SeasonalRemindersCard(),
  ];

  @override
  Widget build(BuildContext context) {
    final size = Breakpoints.of(MediaQuery.sizeOf(context).width);
    final pad = size == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    final columns = columnsFor(size);
    Widget stack(List<Widget> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in list.indexed) ...[if (i > 0) const SizedBox(height: AppSpacing.md), c],
      ],
    );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.dashboardMaxWidth),
          child: columns == 1
              ? stack(cards)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var col = 0; col < columns; col++) ...[
                      if (col > 0) const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: stack([for (var i = col; i < cards.length; i += columns) cards[i]]),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// The link on each overview card to its full page.
const seeAll = 'See all';

/// How many rows a card shows before "N more".
const overviewRows = 5;

/// "3 more", linking to where the rest are.
class _More extends StatelessWidget {
  const _More({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => count <= 0
      ? const SizedBox.shrink()
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(onPressed: onPressed, child: Text('$count more')),
        );
}

Widget _loading() => const Padding(
  padding: EdgeInsets.all(AppSpacing.md),
  child: Center(child: CircularProgressIndicator()),
);

/// A small heading inside a card ("Today", "This week").
class _SubHeading extends StatelessWidget {
  const _SubHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xxs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: PlannerColors.of(context).mutedText),
    ),
  );
}

/// Projects in progress or planned, each with its progress.
class ActiveProjectsCard extends ConsumerWidget {
  const ActiveProjectsCard({super.key});

  static const title = 'Active projects';
  static const empty = 'No projects under way. Projects you plan or start show here.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(activeProjectsProvider);
    final progress = ref.watch(projectProgressProvider);
    void all() => context.go(HouseholdPaths.projects);
    return PlannerCard(
      title: title,
      icon: Icons.construction_outlined,
      action: PlannerCardAction(label: seeAll, onPressed: all),
      child: switch (projects) {
        null => _loading(),
        [] => const EmptyState(icon: Icons.construction_outlined, message: empty),
        final list => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final p in list.take(overviewRows))
              _ProjectRow(project: p, progress: progress[p.id] ?? const ProjectProgress(0, 0)),
            _More(count: list.length - overviewRows, onPressed: all),
          ],
        ),
      },
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project, required this.progress});

  final HomeProjectRecord project;
  final ProjectProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final where = (project.area ?? '').trim();
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: () => context.go(projectPath(project.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.name,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  project.status.label,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            LinearProgressIndicator(
              value: progress.fraction,
              semanticsLabel: '${project.name} progress',
              semanticsValue: '${progress.percent}%',
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              [if (where.isNotEmpty) where, progress.label].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Open Home tasks due by the end of this week, overdue first.
class HomeTasksDueCard extends ConsumerWidget {
  const HomeTasksDueCard({super.key});

  static const title = 'Tasks due this week';
  static const empty = 'No home tasks due this week. Tasks you add to projects show here.';

  static String completeLabel(String title) => 'Mark $title done';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(homeTasksDueProvider);
    final today = ref.watch(todayProvider);
    final error = Theme.of(context).colorScheme.error;
    return PlannerCard(
      title: title,
      icon: Icons.checklist,
      child: switch (tasks) {
        null => _loading(),
        [] => const EmptyState(icon: Icons.checklist, message: empty),
        final list => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final t in list.take(overviewRows))
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: false,
                title: Text(
                  t.title,
                  semanticsLabel: completeLabel(t.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  dayLabel(t.dueDate!, today),
                  style: t.dueDate!.isBefore(today) ? TextStyle(color: error) : null,
                ),
                secondary: IconButton(
                  tooltip: 'Edit ${t.title}',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => unawaited(showTaskEditor(context, task: t)),
                ),
                onChanged: (_) => unawaited(
                  ref.read(taskRepositoryProvider).setStatus(t.id, TaskStatus.completed),
                ),
              ),
            _More(
              count: list.length - overviewRows,
              onPressed: () => context.go(HouseholdPaths.projects),
            ),
          ],
        ),
      },
    );
  }
}

/// Maintenance due in the next 30 days, overdue first.
class UpcomingMaintenanceCard extends ConsumerWidget {
  const UpcomingMaintenanceCard({super.key});

  static const title = 'Upcoming maintenance';
  static const empty = 'Nothing due in the next 30 days.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(upcomingMaintenanceProvider);
    final today = ref.watch(todayProvider);
    final error = Theme.of(context).colorScheme.error;
    void all() => context.go(maintenanceListPath);
    return PlannerCard(
      title: title,
      icon: Icons.event_repeat_outlined,
      action: PlannerCardAction(label: seeAll, onPressed: all),
      child: switch (items) {
        null => _loading(),
        [] => const EmptyState(icon: Icons.event_repeat_outlined, message: empty),
        final list => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final i in list.take(overviewRows))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  maintenanceStatus(i, today) == MaintenanceStatus.overdue
                      ? Icons.warning_amber_rounded
                      : Icons.home_repair_service_outlined,
                  color: maintenanceStatus(i, today) == MaintenanceStatus.overdue ? error : null,
                ),
                title: Text(i.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  dueLabel(i, today),
                  style: maintenanceStatus(i, today) == MaintenanceStatus.overdue
                      ? TextStyle(color: error)
                      : null,
                ),
                onTap: () => context.go(maintenancePath(i.id)),
              ),
            _More(count: list.length - overviewRows, onPressed: all),
          ],
        ),
      },
    );
  }
}

/// What is left to buy on shopping and home project lists, by list.
class HouseholdShoppingCard extends ConsumerWidget {
  const HouseholdShoppingCard({super.key});

  static const title = 'Household shopping';
  static const empty =
      'Nothing to buy. Items on shopping lists and project materials lists show here.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(householdShoppingProvider);
    final lists = ref.watch(listRepositoryProvider);
    final theme = Theme.of(context);
    return PlannerCard(
      title: title,
      icon: Icons.shopping_bag_outlined,
      action: PlannerCardAction(label: 'Lists', onPressed: () => context.go(AppSection.lists.path)),
      child: switch (groups) {
        null => _loading(),
        [] => const EmptyState(icon: Icons.shopping_bag_outlined, message: empty),
        final all => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (:list, :open) in all) ...[
              InkWell(
                onTap: () => context.go('${AppSection.lists.path}/${list.id}'),
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    '${list.name} (${open.length})',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: PlannerColors.of(context).mutedText,
                    ),
                  ),
                ),
              ),
              for (final i in open.take(overviewRows))
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: false,
                  title: Text(
                    [i.quantity, i.unit, i.name].whereType<String>().join(' '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onChanged: (_) => unawaited(lists.setChecked(i.id, true)),
                ),
              _More(
                count: open.length - overviewRows,
                onPressed: () => context.go('${AppSection.lists.path}/${list.id}'),
              ),
            ],
          ],
        ),
      },
    );
  }
}

/// Today's routines (ticked with one tap) and the ones due later this
/// week. Seasonal routines are on the Seasonal reminders card instead.
class CleaningScheduleCard extends ConsumerWidget {
  const CleaningScheduleCard({super.key});

  static const title = 'Cleaning schedule';
  static const noRoutines = 'No routines yet. Set up chores that come round again.';
  static const nothingToday = 'Nothing due today.';
  static const nothingLater = 'Nothing else this week.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider).value;
    final today = ref.watch(todayProvider);
    final todays = [
      for (final r in ref.watch(routinesForDayProvider(today)))
        if (r.routine.frequency != RoutineFrequency.seasonal) r,
    ];
    final later = ref.watch(routinesThisWeekProvider);
    final muted = PlannerColors.of(context).mutedText;
    void all() => context.go(HouseholdPaths.routines);
    return PlannerCard(
      title: title,
      icon: Icons.cleaning_services_outlined,
      action: PlannerCardAction(label: seeAll, onPressed: all),
      child: switch (routines) {
        null => _loading(),
        [] => EmptyState(
          icon: Icons.cleaning_services_outlined,
          message: noRoutines,
          actionLabel: 'Add routines',
          onAction: all,
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SubHeading('Today'),
            if (todays.isEmpty)
              Text(nothingToday, style: TextStyle(color: muted))
            else
              for (final (:routine, :done) in todays)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: done,
                  title: Text(
                    routine.name,
                    semanticsLabel: HouseholdRoutinesCard.checkLabel(routine.name),
                    style: done
                        ? TextStyle(decoration: TextDecoration.lineThrough, color: muted)
                        : null,
                  ),
                  subtitle: (routine.area ?? '').isEmpty ? null : Text(routine.area!),
                  onChanged: (on) => unawaited(
                    ref.read(routineRepositoryProvider).setDone(routine.id, today, on ?? false),
                  ),
                ),
            const _SubHeading('This week'),
            if (later.isEmpty)
              Text(nothingLater, style: TextStyle(color: muted))
            else
              for (final (:routine, :day) in later)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(routine.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: (routine.area ?? '').isEmpty ? null : Text(routine.area!),
                  trailing: Text(dayLabel(day, today)),
                ),
          ],
        ),
      },
    );
  }
}

/// This season's seasonal routines and the maintenance coming due later in
/// the season.
class SeasonalRemindersCard extends ConsumerWidget {
  const SeasonalRemindersCard({super.key});

  static const title = 'Seasonal reminders';

  static String empty(String season) =>
      'Nothing seasonal for ${season.toLowerCase()}. Seasonal routines and '
      'maintenance due later this season show here.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(seasonalRemindersProvider);
    final today = ref.watch(todayProvider);
    final muted = PlannerColors.of(context).mutedText;
    return PlannerCard(
      title: '$title · ${r.season.label}',
      icon: Icons.eco_outlined,
      child: r.routines.isEmpty && r.laterMaintenance.isEmpty
          ? EmptyState(icon: Icons.eco_outlined, message: empty(r.season.label))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Until ${EditorFormat.date(r.seasonEnd)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
                ),
                for (final (:routine, :done) in r.routines)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: done,
                    title: Text(
                      routine.name,
                      semanticsLabel: HouseholdRoutinesCard.checkLabel(routine.name),
                      style: done
                          ? TextStyle(decoration: TextDecoration.lineThrough, color: muted)
                          : null,
                    ),
                    subtitle: Text(done ? 'Done this season' : 'Once this season'),
                    // Ticking records today; unticking is done from the
                    // Daily page or the board, on the day it was done.
                    onChanged: done
                        ? null
                        : (_) => unawaited(
                            ref.read(routineRepositoryProvider).complete(routine.id, today),
                          ),
                  ),
                for (final i in r.laterMaintenance)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.home_repair_service_outlined),
                    title: Text(i.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(dueLabel(i, today)),
                    onTap: () => context.go(maintenancePath(i.id)),
                  ),
              ],
            ),
    );
  }
}
