import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/week_days.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';
import 'package:life_hub/features/weekly/weekly_side.dart';
import 'package:material_ui/material_ui.dart';

/// The Weekly page: the week's days with their events and tasks, and a
/// planning area (top three priorities, deadlines, errands, notes, meal and
/// workout plans, planned vs completed and the reflection).
///
/// Expanded: seven columns with the planning area beside them. Medium: the
/// days in two rows, the planning area below. Compact: a day-by-day list
/// with headings that stay at the top while their day scrolls past. See
/// [WeeklyPage.layoutFor].
class WeeklyPage extends ConsumerWidget {
  const WeeklyPage({super.key});

  static const previousWeek = 'Previous week';
  static const nextWeek = 'Next week';
  static const thisWeek = 'This week';

  /// "Carry forward 3 unfinished".
  static String carryForward(int count) => 'Carry forward $count unfinished';

  /// "Moved 3 tasks from last week." / "Moved 1 task from last week."
  static String carried(int count) =>
      'Moved $count ${count == 1 ? 'task' : 'tasks'} from last week.';

  /// "Moved to Fri, Dec 11."
  static String moved(LocalDate day) =>
      'Moved to ${CalendarLayout.shortDay(day)}.';

  /// How the page lays out in [width] (its own width, without the
  /// navigation menu): compact below the medium breakpoint; seven columns
  /// with the planning area beside them only when both fit.
  static WindowSize layoutFor(double width) {
    if (width < Breakpoints.medium) return WindowSize.compact;
    const wide =
        AppSizes.weekColumnMinWidth * 7 +
        AppSizes.agendaPanelWidth +
        AppSpacing.md +
        AppSpacing.lg * 2;
    return width >= wide ? WindowSize.expanded : WindowSize.medium;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeader(section: AppSection.weekly),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _Body(size: layoutFor(constraints.maxWidth)),
        ),
      ),
    ],
  );
}

class _Body extends ConsumerWidget {
  const _Body({required this.size});

  final WindowSize size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(shownWeekDaysProvider);
    final today = ref.watch(todayProvider);
    final colors = ref.watch(categoryColorsProvider);
    final occurrences = ref.watch(shownWeekOccurrencesProvider);
    final plan = ref.watch(shownWeekPlanProvider).value;
    final items = occurrences.value ?? const <Occurrence>[];
    final weekStart = days.first;
    final compact = size == WindowSize.compact;
    final pad = compact ? AppSpacing.md : AppSpacing.lg;

    void say(String message) => ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    Future<void> move(TaskRecord task, LocalDate day) async {
      if (task.dueDate == day) return;
      await ref.read(taskRepositoryProvider).moveTo(task.id, day);
      say(WeeklyPage.moved(day));
    }

    Future<void> complete(TaskRecord task, bool done) async {
      final tasks = ref.read(taskRepositoryProvider);
      done ? await tasks.complete(task.id) : await tasks.reopen(task.id);
    }

    final actions = WeekDayActions(
      week: days,
      categoryOf: (o) => categoryOf(o, colors),
      onMove: move,
      onComplete: complete,
      onOpen: (o) => openOccurrence(context, o),
      draggable: !compact,
    );

    if (occurrences.hasError) {
      return Center(
        child: Text('The week could not load: ${occurrences.error}'),
      );
    }

    final weekTasks = [for (final o in items) ?o.task];
    final side = <Widget>[
      PrioritiesCard(weekStart: weekStart, plan: plan),
      ReflectionCard(
        weekStart: weekStart,
        plan: plan,
        tasksDone: weekTasks
            .where((t) => t.status == TaskStatus.completed)
            .length,
        tasksPlanned: weekTasks.length,
      ),
      DeadlinesCard(tasks: DeadlinesCard.pick(weekTasks), onComplete: complete),
      ErrandsCard(onComplete: complete),
      WeekNotesCard(weekStart: weekStart, plan: plan),
      const ComingLaterCard(
        title: ComingLaterCard.mealPlan,
        icon: Icons.restaurant_menu,
        message: ComingLaterCard.mealMessage,
      ),
      const ComingLaterCard(
        title: ComingLaterCard.workoutPlan,
        icon: Icons.fitness_center,
        message: ComingLaterCard.workoutMessage,
      ),
    ];

    List<Occurrence> on(LocalDate day) => OccurrenceService.onDay(items, day);
    Widget column(LocalDate day, {bool scrollable = false}) => WeekDayColumn(
      key: ValueKey('week-day-$day'),
      day: day,
      isToday: day == today,
      items: on(day),
      actions: actions,
      scrollable: scrollable,
    );
    final toolbar = _Toolbar(compact: compact, say: say);

    switch (size) {
      case WindowSize.compact:
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.sm),
              sliver: SliverToBoxAdapter(child: toolbar),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              sliver: SliverToBoxAdapter(child: side.first),
            ),
            for (final day in days)
              SliverMainAxisGroup(
                key: ValueKey('week-day-$day'),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _DayHeadingDelegate(
                      day: day,
                      isToday: day == today,
                      pad: pad,
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: pad - AppSpacing.sm,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: WeekDayItems(
                        day: day,
                        items: on(day),
                        actions: actions,
                        showEmpty: true,
                      ),
                    ),
                  ),
                ],
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                pad,
                AppSpacing.md,
                pad,
                AppSpacing.xl,
              ),
              sliver: SliverList.separated(
                itemCount: side.length - 1,
                itemBuilder: (context, i) => side[i + 1],
                separatorBuilder: (context, i) =>
                    const SizedBox(height: AppSpacing.sm),
              ),
            ),
          ],
        );

      case WindowSize.medium:
        Widget row(List<LocalDate> rowDays, {Widget? extra}) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.weekRowMin),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in rowDays) Expanded(child: column(day)),
                if (extra != null) Expanded(child: extra),
              ],
            ),
          ),
        );
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              toolbar,
              const SizedBox(height: AppSpacing.sm),
              row(days.sublist(0, 4)),
              row(days.sublist(4), extra: const SizedBox.shrink()),
              const SizedBox(height: AppSpacing.md),
              _SideGrid(children: side),
            ],
          ),
        );

      case WindowSize.expanded:
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              toolbar,
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final day in days)
                            Expanded(child: column(day, scrollable: true)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(
                      width: AppSizes.agendaPanelWidth,
                      child: ListView.separated(
                        key: const Key('weekly-side'),
                        itemCount: side.length,
                        itemBuilder: (context, i) => side[i],
                        separatorBuilder: (context, i) =>
                            const SizedBox(height: AppSpacing.sm),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}

/// The planning cards two to a row (one when narrow).
class _SideGrid extends StatelessWidget {
  const _SideGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final two = constraints.maxWidth >= AppSizes.agendaPanelWidth * 2;
      if (!two) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in children) ...[
              c,
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      }
      final left = [for (var i = 0; i < children.length; i += 2) children[i]];
      final right = [for (var i = 1; i < children.length; i += 2) children[i]];
      Widget stack(List<Widget> cards) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in cards) ...[c, const SizedBox(height: AppSpacing.sm)],
        ],
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: stack(left)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: stack(right)),
        ],
      );
    },
  );
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.compact, required this.say});

  final bool compact;
  final void Function(String message) say;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(shownWeekProvider.notifier);
    final days = ref.watch(shownWeekDaysProvider);
    final week = ref.watch(shownWeekRangeProvider);
    final today = ref.watch(todayProvider);
    final unfinished = ref.watch(unfinishedLastWeekProvider).value ?? const [];

    Future<void> carry() async {
      final moved = await ref
          .read(taskRepositoryProvider)
          .carryForward(
            from: week.from.addDays(-7),
            to: week.from.addDays(-1),
            target: carryTarget(week, today),
          );
      say(WeeklyPage.carried(moved.length));
    }

    final title = CalendarLayout.weekTitle(days);
    final heading = Semantics(
      liveRegion: true,
      // A week's dates are long: plain text fits a phone's width.
      child: compact
          ? Text(title, style: Theme.of(context).textTheme.titleLarge)
          : ScriptTitle(title, level: ScriptTitleLevel.card),
    );
    final navigation = [
      IconButton(
        tooltip: WeeklyPage.previousWeek,
        icon: const Icon(Icons.chevron_left),
        onPressed: () => controller.step(-1),
      ),
      IconButton(
        tooltip: WeeklyPage.nextWeek,
        icon: const Icon(Icons.chevron_right),
        onPressed: () => controller.step(1),
      ),
      TextButton(
        onPressed: controller.goToThisWeek,
        child: const Text(WeeklyPage.thisWeek),
      ),
    ];
    final carryButton = unfinished.isEmpty
        ? null
        : FilledButton.tonalIcon(
            onPressed: carry,
            icon: const Icon(Icons.redo),
            label: Text(WeeklyPage.carryForward(unfinished.length)),
          );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: heading),
              ...navigation,
            ],
          ),
          if (carryButton != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(alignment: Alignment.centerLeft, child: carryButton),
          ],
        ],
      );
    }
    return Row(
      children: [
        Flexible(child: heading),
        const SizedBox(width: AppSpacing.sm),
        ...navigation,
        const Spacer(),
        ?carryButton,
      ],
    );
  }
}

/// A day's heading in the compact day-by-day list. It stays at the top
/// while its day's items scroll past.
class _DayHeadingDelegate extends SliverPersistentHeaderDelegate {
  _DayHeadingDelegate({
    required this.day,
    required this.isToday,
    required this.pad,
  });

  final LocalDate day;
  final bool isToday;
  final double pad;

  @override
  double get minExtent => AppSizes.weekDayHeading;

  @override
  double get maxExtent => AppSizes.weekDayHeading;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: PlannerColors.of(context).card,
      elevation: overlapsContent ? AppElevation.raised : AppElevation.flat,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: pad),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: scheme.outlineVariant, width: 0.5),
          ),
        ),
        child: WeekDayHeading(day: day, isToday: isToday, long: true),
      ),
    );
  }

  @override
  bool shouldRebuild(_DayHeadingDelegate old) =>
      old.day != day || old.isToday != isToday || old.pad != pad;
}
