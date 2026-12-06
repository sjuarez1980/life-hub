import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';
import 'package:life_hub/features/household/routine_editor.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// "Kitchen · Corbin · Mon, Thu": a routine's room, who it is for, and
/// when.
String routineSubtitle(RoutineRecord r, Map<String, String> names) => [
  if ((r.area ?? '').isNotEmpty) r.area!,
  ?names[r.personId],
  scheduleLabel(r),
].join(' · ');

/// Family member names by id, for routine subtitles.
final _namesProvider = Provider.autoDispose<Map<String, String>>(
  (ref) => {
    for (final m in ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[])
      m.id: m.name,
  },
);

/// Routines in a column per frequency: side by side on wide windows,
/// scrolling sideways otherwise.
class RoutineBoard extends ConsumerWidget {
  const RoutineBoard({required this.routines, super.key});

  final List<RoutineRecord> routines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final size = Breakpoints.of(width);
    final pad = size == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    Widget column(RoutineFrequency f) => RoutineColumn(
      frequency: f,
      routines: [
        for (final r in routines)
          if (r.frequency == f) r,
      ],
    );
    if (size == WindowSize.expanded) {
      return Padding(
        padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, f) in RoutineFrequency.values.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: column(f)),
            ],
          ],
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
      itemCount: RoutineFrequency.values.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
      itemBuilder: (context, i) =>
          SizedBox(width: AppSizes.boardColumnWidth, child: column(RoutineFrequency.values[i])),
    );
  }
}

/// One frequency's routines with their count.
class RoutineColumn extends StatelessWidget {
  const RoutineColumn({required this.frequency, required this.routines, super.key});

  final RoutineFrequency frequency;
  final List<RoutineRecord> routines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    return Material(
      color: planner.card,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Text(
                '${frequency.label} (${routines.length})',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Expanded(
              child: routines.isEmpty
                  ? Center(
                      child: Text(
                        'Nothing here',
                        style: theme.textTheme.bodySmall?.copyWith(color: planner.mutedText),
                      ),
                    )
                  : ListView.separated(
                      itemCount: routines.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, i) => RoutineCard(routine: routines[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A routine: name, room, who and when, its last 30 days as dots, its
/// streak, and a tick for today when it is due or done today.
class RoutineCard extends ConsumerWidget {
  const RoutineCard({required this.routine, super.key});

  final RoutineRecord routine;

  static String doneTodayLabel(String name) => 'Mark $name done today';

  /// "4 in a row", "Done 9 times in 30 days", "Not done in 30 days".
  static String historyLabel(int streak, int doneIn30) => [
    if (streak > 1) '$streak in a row',
    doneIn30 == 0
        ? 'Not done in 30 days'
        : doneIn30 == 1
        ? 'Done once in 30 days'
        : 'Done $doneIn30 times in 30 days',
  ].join(' · ');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final done = ref.watch(routineDoneDaysProvider)[routine.id] ?? const <LocalDate>{};
    final names = ref.watch(_namesProvider);
    final dots = recentDots(routine, done, today);
    final doneIn30 = dots.where((d) => d.$2 == DotState.done).length;
    final doneToday = done.contains(today);
    final showTick = doneToday || isDue(routine, today, done);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => unawaited(showRoutineEditor(context, routine: routine)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(routine.name, style: theme.textTheme.titleSmall),
                        Text(
                          routineSubtitle(routine, names),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: PlannerColors.of(context).mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showTick)
                    Checkbox(
                      value: doneToday,
                      semanticLabel: doneTodayLabel(routine.name),
                      onChanged: (on) => unawaited(
                        ref.read(routineRepositoryProvider).setDone(routine.id, today, on ?? false),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              StreakDots(dots: dots),
              const SizedBox(height: AppSpacing.xs),
              Text(
                historyLabel(streak(routine, done, today), doneIn30),
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of dots, oldest on the left: filled when done, ringed when a due
/// day was missed (or is today), faint when it wasn't due.
class StreakDots extends StatelessWidget {
  const StreakDots({required this.dots, super.key});

  final List<(LocalDate, DotState)> dots;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = dots.where((d) => d.$2 == DotState.done).length;
    return Semantics(
      label: 'Done $done of the last ${dots.length} days',
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (_, state) in dots)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs / 2),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: switch (state) {
                        DotState.done => scheme.primary,
                        DotState.off => scheme.surfaceContainerHighest,
                        DotState.missed || DotState.today => null,
                      },
                      border: switch (state) {
                        DotState.missed => Border.all(color: scheme.outline),
                        DotState.today => Border.all(color: scheme.primary, width: 2),
                        _ => null,
                      },
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The Daily page's Household group: the routines due on [day] (and those
/// done that day), each ticked with one tap. Hidden until there are
/// routines.
class HouseholdRoutinesCard extends ConsumerWidget {
  const HouseholdRoutinesCard({required this.day, super.key});

  final LocalDate day;

  static const title = 'Household';
  static const none = 'No routines due.';

  static String checkLabel(String name) => 'Mark $name done';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(routinesProvider).value ?? const <RoutineRecord>[];
    if (all.isEmpty) return const SizedBox.shrink();
    final items = ref.watch(routinesForDayProvider(day));
    final names = ref.watch(_namesProvider);
    final muted = PlannerColors.of(context).mutedText;
    return PlannerCard(
      title: title,
      icon: Icons.cleaning_services_outlined,
      child: items.isEmpty
          ? Text(none, style: TextStyle(color: muted))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (:routine, :done) in items)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: done,
                    title: Text(
                      routine.name,
                      semanticsLabel: checkLabel(routine.name),
                      style: done
                          ? TextStyle(decoration: TextDecoration.lineThrough, color: muted)
                          : null,
                    ),
                    subtitle: Text(routineSubtitle(routine, names)),
                    onChanged: (on) => unawaited(
                      ref.read(routineRepositoryProvider).setDone(routine.id, day, on ?? false),
                    ),
                  ),
              ],
            ),
    );
  }
}
