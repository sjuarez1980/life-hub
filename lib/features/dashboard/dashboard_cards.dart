import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/stat_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/calendar/monthly/day_agenda.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/daily/daily_providers.dart';
import 'package:life_hub/features/daily/daily_task_row.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/family/widgets/family_overview.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/data/weekly_plan_repository.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Daily page on [day].
void openDay(BuildContext context, WidgetRef ref, LocalDate day) {
  ref.read(shownDayProvider.notifier).show(day);
  context.go(AppSection.daily.path);
}

/// Opens the Weekly page on the week [day] is in.
void openWeek(BuildContext context, WidgetRef ref, LocalDate day) {
  ref.read(shownWeekProvider.notifier).show(day);
  context.go(AppSection.weekly.path);
}

/// "Mon 12/1" (in the planner's date order).
String shortDay(LocalDate d, DateOrder order) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final date = switch (order) {
    DateOrder.mdy => '${d.month}/${d.day}',
    DateOrder.dmy => '${d.day}/${d.month}',
    DateOrder.ymd => '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
  };
  return '${weekdays[d.weekday - 1]} $date';
}

// ---------------------------------------------------------------------------
// Summary

/// The counts across the top: tasks due on the Dashboard's day, events in
/// the next seven days and family activities in the next seven days. Each
/// opens the matching page.
class SummaryCards extends ConsumerWidget {
  const SummaryCards({super.key});

  static const tasksToday = 'Tasks Today';
  static const tasksDue = 'Tasks Due';
  static const upcomingEvents = 'Upcoming Events';
  static const familyActivities = 'Family Activities';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(dashboardDateProvider);
    final today = ref.watch(todayProvider);
    final tasks = ref.watch(dashboardTasksDueProvider).value?.length;
    final events = ref.watch(dashboardUpcomingEventsProvider).value?.length;
    final family = ref.watch(dashboardFamilyActivitiesProvider).value?.length;
    final private = ref.watch(dashboardSettingsProvider.select((s) => s.privacyMode));
    return Row(
      children: [
        Expanded(
          child: StatCard(
            value: tasks?.toString() ?? '–',
            label: day == today ? tasksToday : tasksDue,
            icon: Icons.check_circle_outline,
            private: private,
            onTap: () => openDay(context, ref, day),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatCard(
            value: events?.toString() ?? '–',
            label: upcomingEvents,
            icon: Icons.event_outlined,
            tone: StatCardTone.sand,
            private: private,
            onTap: () {
              ref.read(calendarViewProvider.notifier)
                ..select(day)
                ..setView(CalendarView.agenda);
              context.go(AppSection.monthly.path);
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatCard(
            value: family?.toString() ?? '–',
            label: familyActivities,
            icon: Icons.favorite_border,
            private: private,
            onTap: () => openFamilyCalendar(context, ref, day: day, view: CalendarView.agenda),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Calendar

/// A compact month around the Dashboard's day. Tapping a day opens its
/// agenda; "View month" opens the Monthly page.
class CalendarCard extends ConsumerStatefulWidget {
  const CalendarCard({super.key});

  static const emptyMonth = 'Nothing on the calendar this month.';

  @override
  ConsumerState<CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends ConsumerState<CalendarCard> {
  late LocalDate _month = ref.read(dashboardDateProvider);

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    ref.listen(dashboardDateProvider, (_, day) => setState(() => _month = day));
    final day = ref.watch(dashboardDateProvider);
    final weekStart = ref.watch(weekStartProvider).weekday;
    final days = CalendarLayout.monthGridDays(_month, weekStart);
    final colors = ref.watch(categoryColorsProvider);
    final all = ref.watch(occurrencesProvider((from: days.first, to: days.last))).value ?? const [];
    final first = CalendarLayout.monthOf(_month);
    final inMonth = all.any((o) => !o.lastDay.isBefore(first) && o.firstDay.month == first.month);
    return PlannerCard(
      title: '${_months[_month.month - 1]} ${_month.year}',
      icon: Icons.calendar_month_outlined,
      action: PlannerCardAction(
        label: 'View month',
        onPressed: () {
          ref.read(calendarViewProvider.notifier)
            ..select(_month)
            ..setView(CalendarView.month);
          context.go(AppSection.monthly.path);
        },
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final roomy = constraints.maxWidth >= 520;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => setState(
                      () => _month = CalendarLayout.addMonthsKeepingDay(_month, -1),
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => setState(
                      () => _month = CalendarLayout.addMonthsKeepingDay(_month, 1),
                    ),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  const Spacer(),
                ],
              ),
              MonthGrid(
                month: _month,
                weekStart: weekStart,
                today: ref.watch(todayProvider),
                selected: day,
                occurrences: all,
                categoryOf: (o) => categoryOf(o, colors),
                rowHeight: roomy ? AppSizes.dashboardCalendarRow : AppSizes.calendarRowCompact,
                dotsOnly: !roomy,
                onSelect: (d) => showDayAgendaSheet(context, d),
              ),
              if (!inMonth) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  CalendarCard.emptyMonth,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PlannerColors.of(context).mutedText,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Today's Focus

/// The tasks chosen as the day's focus (the same tasks as everywhere else),
/// with a box to add one and a word of encouragement.
class FocusCard extends ConsumerStatefulWidget {
  const FocusCard({super.key});

  static const empty = 'Pick the few things that matter most today.';
  static const addHint = "Add to Today's Focus";
  static const allDone = 'All done!';

  /// The line under the list (shown with a small heart).
  static String message(int done, int total) {
    if (total == 0) return '';
    if (done == total) return '$allDone You finished all $total.';
    if (done == 0) return "You've got this!";
    return "You're doing amazing! $done of $total done";
  }

  @override
  ConsumerState<FocusCard> createState() => _FocusCardState();
}

class _FocusCardState extends ConsumerState<FocusCard> {
  final _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _submit(LocalDate day) async {
    final title = _add.text.trim();
    if (title.isEmpty) return;
    _add.clear();
    await ref
        .read(taskRepositoryProvider)
        .add(TasksCompanion(title: Value(title), focusDate: Value(day)));
  }

  @override
  Widget build(BuildContext context) {
    final day = ref.watch(dashboardDateProvider);
    final tasks = ref.watch(focusTasksProvider(day)).value ?? const <TaskRecord>[];
    final done = tasks.where((t) => t.status == TaskStatus.completed).length;
    return PlannerCard(
      title: "Today's Focus",
      icon: Icons.star_outline,
      action: PlannerCardAction(label: 'Open day', onPressed: () => openDay(context, ref, day)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tasks.isEmpty)
            const EmptyState(icon: Icons.star_outline, message: FocusCard.empty)
          else ...[
            for (final t in tasks) DailyTaskRow(task: t, day: day, showDate: t.dueDate != day),
            const SizedBox(height: AppSpacing.sm),
            Text.rich(
              TextSpan(
                text: '${FocusCard.message(done, tasks.length)} ',
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.favorite,
                      size: AppSizes.iconSm,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: PlannerColors.of(context).mutedText,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _AddField(
            controller: _add,
            hint: FocusCard.addHint,
            onSubmit: () => _submit(day),
          ),
        ],
      ),
    );
  }
}

/// A one-line "add" box with a button; Enter adds and keeps the focus.
class _AddField extends StatelessWidget {
  const _AddField({required this.controller, required this.hint, required this.onSubmit});

  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(
      hintText: hint,
      isDense: true,
      suffixIcon: IconButton(tooltip: hint, onPressed: onSubmit, icon: const Icon(Icons.add)),
    ),
    onSubmitted: (_) => onSubmit(),
    onEditingComplete: () {}, // Keeps the keyboard open after Enter.
  );
}

// ---------------------------------------------------------------------------
// This Week

/// The seven days of the Dashboard's week: what is on each, with the first
/// item's category color. A day opens the Weekly page.
class ThisWeekCard extends ConsumerWidget {
  const ThisWeekCard({super.key});

  static const empty = 'Nothing planned this week yet.';
  static const free = 'Free';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(dashboardWeekDaysProvider);
    final all = ref.watch(dashboardWeekOccurrencesProvider).value ?? const <Occurrence>[];
    final colors = ref.watch(categoryColorsProvider);
    final order = ref.watch(dashboardSettingsProvider).dateOrder;
    final planner = PlannerColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return PlannerCard(
      title: 'This Week',
      icon: Icons.view_week_outlined,
      action: PlannerCardAction(label: 'View week', onPressed: () => openWeek(context, ref, days.first)),
      child: all.isEmpty
          ? EmptyState(
              icon: Icons.view_week_outlined,
              message: empty,
              actionLabel: 'Plan your week',
              onAction: () => openWeek(context, ref, days.first),
            )
          : Column(
              children: [
                for (final d in days)
                  () {
                    final items = [
                      for (final o in all)
                        if (!d.isBefore(o.firstDay) && !d.isAfter(o.lastDay)) o,
                    ]..sort(_byRank);
                    final category = items.isEmpty ? null : categoryOf(items.first, colors);
                    return InkWell(
                      onTap: () => openWeek(context, ref, d),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
                        child: Row(
                          children: [
                            Container(
                              width: AppSpacing.xs,
                              height: AppSizes.icon,
                              decoration: BoxDecoration(
                                color: category == null
                                    ? scheme.outlineVariant
                                    : planner.category(category),
                                borderRadius: BorderRadius.circular(AppRadii.sm),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            SizedBox(
                              width: AppSizes.weekDayLabelWidth,
                              child: Text(shortDay(d, order), style: textTheme.titleSmall),
                            ),
                            Expanded(
                              child: Text(
                                items.isEmpty ? free : items.map((o) => o.title).join(', '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: items.isEmpty
                                    ? textTheme.bodyMedium?.copyWith(color: planner.mutedText)
                                    : textTheme.bodyMedium,
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: AppSizes.iconSm),
                          ],
                        ),
                      ),
                    );
                  }(),
              ],
            ),
    );
  }

  /// Events first (by time), then tasks, then holidays.
  static int _byRank(Occurrence a, Occurrence b) {
    int kind(Occurrence o) => switch (o.kind) {
      OccurrenceKind.event => 0,
      OccurrenceKind.task => 1,
      _ => 2,
    };
    final byKind = kind(a).compareTo(kind(b));
    if (byKind != 0) return byKind;
    return (a.start?.millisecondsSinceEpoch ?? 0).compareTo(b.start?.millisecondsSinceEpoch ?? 0);
  }
}

// ---------------------------------------------------------------------------
// Grocery List

/// The active grocery list: items still to buy, check off, add.
class GroceryCard extends ConsumerStatefulWidget {
  const GroceryCard({super.key});

  static const empty = 'Your grocery list is empty.';
  static const addHint = 'Add an item';

  /// How many items show before "N more".
  static const shown = 6;

  @override
  ConsumerState<GroceryCard> createState() => _GroceryCardState();
}

class _GroceryCardState extends ConsumerState<GroceryCard> {
  final _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _add.text.trim();
    if (text.isEmpty) return;
    _add.clear();
    final lists = ref.read(listRepositoryProvider);
    await lists.quickAdd(await lists.activeGroceryList(), text);
  }

  Future<void> _openList() async {
    final id = await ref.read(listRepositoryProvider).activeGroceryList();
    if (mounted) context.go('${AppSection.lists.path}/$id');
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(dashboardGroceryItemsProvider).value ?? const <ListItemRecord>[];
    final open = [
      for (final i in items)
        if (!i.checked) i,
    ];
    final lists = ref.watch(listRepositoryProvider);
    return PlannerCard(
      title: 'Grocery List',
      icon: Icons.shopping_cart_outlined,
      action: PlannerCardAction(label: 'View list', onPressed: _openList),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (open.isEmpty)
            const EmptyState(icon: Icons.shopping_cart_outlined, message: GroceryCard.empty)
          else ...[
            for (final i in open.take(GroceryCard.shown))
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
                onChanged: (_) => lists.setChecked(i.id, true),
              ),
            if (open.length > GroceryCard.shown)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: _openList,
                  child: Text('${open.length - GroceryCard.shown} more'),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _AddField(controller: _add, hint: GroceryCard.addHint, onSubmit: _submit),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top Priorities

/// The week's top three priorities from the Weekly plan, ticked off here
/// or there, and the week's focus statement.
class PrioritiesCard extends ConsumerWidget {
  const PrioritiesCard({super.key});

  static const empty = 'No priorities set for this week.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(dashboardWeekDaysProvider);
    final plan = ref.watch(dashboardWeekPlanProvider).value;
    final priorities = WeeklyPlanRepository.prioritiesOf(plan);
    final focus = plan?.focus;
    final repository = ref.watch(weeklyPlanRepositoryProvider);
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    final set = [
      for (var i = 0; i < priorities.length; i++)
        if (!priorities[i].isEmpty) (i, priorities[i]),
    ];
    return PlannerCard(
      title: 'Top Priorities',
      icon: Icons.flag_outlined,
      action: PlannerCardAction(label: 'View week', onPressed: () => openWeek(context, ref, days.first)),
      child: set.isEmpty
          ? EmptyState(
              icon: Icons.flag_outlined,
              message: empty,
              actionLabel: 'Set priorities',
              onAction: () => openWeek(context, ref, days.first),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, p) in set)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: p.done,
                    secondary: CircleAvatar(
                      radius: AppSizes.iconSm * 0.75,
                      backgroundColor: planner.blush,
                      child: Text(
                        '${index + 1}',
                        style: textTheme.labelMedium?.copyWith(color: planner.onHighlight),
                      ),
                    ),
                    title: Text(
                      p.title,
                      style: p.done
                          ? textTheme.bodyMedium?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: planner.mutedText,
                            )
                          : textTheme.bodyMedium,
                    ),
                    onChanged: (done) => repository.setPriority(
                      days.first,
                      index,
                      p.copyWith(done: done ?? false),
                    ),
                  ),
                if (focus != null && focus.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    focus,
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: planner.mutedText,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
