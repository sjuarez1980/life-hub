import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';
import 'package:life_hub/features/family/domain/family_hub.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Family Calendar on [day] in [view].
void openFamilyCalendar(
  BuildContext context,
  WidgetRef ref, {
  required LocalDate day,
  CalendarView view = CalendarView.month,
}) {
  ref.read(familyCalendarViewProvider.notifier)
    ..select(day)
    ..setView(view);
  context.go(FamilyPage.calendarPath);
}

/// [children] in as many columns as fit [minWidth] each (up to
/// [maxColumns]), filled row by row; one column on narrow windows.
class CardColumns extends StatelessWidget {
  const CardColumns({
    required this.children,
    this.minWidth = AppSizes.familyOverviewMinWidth,
    this.maxColumns = 3,
    super.key,
  });

  final List<Widget> children;
  final double minWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final columns = ((width + AppSpacing.md) / (minWidth + AppSpacing.md)).floor().clamp(
        1,
        maxColumns,
      );
      final each = (width - AppSpacing.md * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [for (final c in children) SizedBox(width: each, child: c)],
      );
    },
  );
}

/// This week's family activities, by day.
class FamilyWeekCard extends ConsumerWidget {
  const FamilyWeekCard({super.key});

  static const title = 'This week';
  static const empty = 'Nothing on the family calendar this week.';
  static const openLabel = 'Open week';

  /// The most rows shown; the rest are on the Family Calendar.
  static const maxRows = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final colors = ref.watch(categoryColorsProvider);
    final week = ref.watch(familyWeekActivitiesProvider).value ?? const <Occurrence>[];
    final more = week.length - maxRows;
    return PlannerCard(
      title: title,
      icon: Icons.view_week_outlined,
      action: PlannerCardAction(
        label: openLabel,
        onPressed: () => openFamilyCalendar(context, ref, day: today, view: CalendarView.week),
      ),
      child: week.isEmpty
          ? const Text(empty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in week.take(maxRows))
                  OccurrenceTile(
                    occurrence: o,
                    category: categoryOf(o, colors),
                    trailing: Text(_weekday(o.firstDay, today)),
                    onTap: () => unawaited(openOccurrence(context, o)),
                  ),
                if (more > 0)
                  Text(
                    '$more more on the Family Calendar',
                    style: TextStyle(color: PlannerColors.of(context).mutedText),
                  ),
              ],
            ),
    );
  }

  static String _weekday(LocalDate day, LocalDate today) {
    if (day == today) return 'Today';
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[day.weekday - 1];
  }
}

/// Birthdays in the next [familyLookAheadDays] days; each opens the
/// profile.
class UpcomingBirthdaysCard extends ConsumerWidget {
  const UpcomingBirthdaysCard({super.key});

  static const title = 'Birthdays';
  static const empty = 'No birthdays in the next $familyLookAheadDays days.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final birthdays = ref.watch(upcomingBirthdaysProvider);
    final muted = PlannerColors.of(context).mutedText;
    return PlannerCard(
      title: title,
      icon: Icons.cake_outlined,
      child: birthdays.isEmpty
          ? const Text(empty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final b in birthdays)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: MemberAvatar.of(b.member, size: AppSizes.iconLg),
                    title: Text(OccurrenceService.birthdayTitle(b.member, b.date.year)),
                    subtitle: Text(
                      '${EditorFormat.date(b.date)} · ${daysAwayLabel(b.date, today)}',
                      style: TextStyle(color: muted),
                    ),
                    onTap: () => context.go(FamilyPage.pathOf(b.member.id)),
                  ),
              ],
            ),
    );
  }
}

/// School calendar dates in the next [familyLookAheadDays] days: all-day
/// events in a School category (or with the School type).
class ImportantDatesCard extends ConsumerWidget {
  const ImportantDatesCard({super.key});

  static const title = 'Important dates';
  static const addLabel = 'Add date';
  static const empty =
      'Add school calendar dates (no school, early release, picture day) as '
      'all-day events in a School category.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final dates = ref.watch(importantDatesProvider).value ?? const <Occurrence>[];
    final muted = PlannerColors.of(context).mutedText;
    return PlannerCard(
      title: title,
      icon: Icons.school_outlined,
      action: PlannerCardAction(
        label: addLabel,
        onPressed: () => unawaited(showEventEditor(context, type: EventType.school)),
      ),
      child: dates.isEmpty
          ? const Text(empty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in dates)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(o.title),
                    subtitle: Text(
                      [
                        if (o.lastDay == o.firstDay)
                          EditorFormat.date(o.firstDay)
                        else
                          '${EditorFormat.date(o.firstDay)} – ${EditorFormat.date(o.lastDay)}',
                        daysAwayLabel(o.firstDay.isBefore(today) ? today : o.firstDay, today),
                      ].join(' · '),
                      style: TextStyle(color: muted),
                    ),
                    onTap: () => unawaited(openOccurrence(context, o)),
                  ),
              ],
            ),
    );
  }
}
