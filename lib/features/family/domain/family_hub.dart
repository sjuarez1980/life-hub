import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';
import 'package:life_hub/features/family/domain/family_logic.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// How far ahead the Family page looks for birthdays and important dates.
const familyLookAheadDays = 60;

/// One upcoming birthday: whose, which day, and the age they turn (null
/// when their age is not shown).
typedef UpcomingBirthday = ({FamilyMemberRecord member, LocalDate date, int? turns});

/// The family's birthdays from [today] for [days] days (today included),
/// soonest first. February 29 birthdays fall on March 1 in other years.
List<UpcomingBirthday> upcomingBirthdays(
  Iterable<FamilyMemberRecord> members,
  LocalDate today, {
  int days = familyLookAheadDays,
}) {
  final last = today.addDays(days - 1);
  final found = <UpcomingBirthday>[
    for (final m in members)
      if (m.birthday case final birthday?)
        if (FamilyDates.nextBirthday(birthday, today) case final next when !next.isAfter(last))
          (member: m, date: next, turns: m.showAge ? FamilyDates.ageOn(birthday, next) : null),
  ];
  return found..sort((a, b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0 ? byDate : a.member.name.compareTo(b.member.name);
  });
}

/// "Today", "Tomorrow", "In 12 days".
String daysAwayLabel(LocalDate date, LocalDate today) {
  final days = date.toUtcMidnight().difference(today.toUtcMidnight()).inDays;
  return switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    _ => 'In $days days',
  };
}

/// "9 yrs", "1 yr", "Under 1": a short age for cards.
String shortAgeLabel(int age) => switch (age) {
  0 => 'Under 1',
  1 => '1 yr',
  _ => '$age yrs',
};

/// An important date: a school calendar date (no school, early release,
/// first day), entered as an all-day event in a School category or with
/// the School type.
bool isImportantDate(Occurrence o, PlannerCategory? category) =>
    o.kind == OccurrenceKind.event &&
    o.allDay &&
    (category == PlannerCategory.school || o.event?.eventType == EventType.school);

/// A family activity: an event or birthday that belongs on the Family
/// Calendar (tasks have their own lists).
bool isFamilyActivity(Occurrence o, PlannerCategory? category) =>
    o.kind != OccurrenceKind.task &&
    o.kind != OccurrenceKind.holiday &&
    FamilyCalendarFilters.isFamily(o, category);

/// The family activities in [all].
List<Occurrence> familyActivitiesIn(List<Occurrence> all, Map<String, PlannerCategory> colors) => [
  for (final o in all)
    if (isFamilyActivity(o, categoryOf(o, colors))) o,
];

/// The names of [personId]'s activities right now: those typed on their
/// profile, then any season under way on [today], each once.
List<String> currentActivities(
  FamilyMemberRecord member,
  Iterable<ActivityRecord> seasons,
  LocalDate today,
) {
  final seen = <String>{};
  return [
    for (final a in member.activities)
      if (seen.add(a.toLowerCase())) a,
    for (final s in seasons)
      if (s.personId == member.id &&
          !today.isBefore(s.seasonStart) &&
          !today.isAfter(s.seasonEnd) &&
          seen.add(s.name.toLowerCase()))
        s.name,
  ];
}

/// Every activity season.
final allActivitiesProvider = StreamProvider.autoDispose<List<ActivityRecord>>(
  (ref) => ref.watch(activityRepositoryProvider).watchAll(),
);

/// The days of this week (by the week start in Settings).
final familyWeekProvider = Provider.autoDispose<List<LocalDate>>(
  (ref) => CalendarLayout.weekDays(ref.watch(todayProvider), ref.watch(weekStartProvider).weekday),
);

/// This week's family activities: events for someone in the family or in
/// the Family category, and birthdays.
final familyWeekActivitiesProvider = Provider.autoDispose<AsyncValue<List<Occurrence>>>((ref) {
  final days = ref.watch(familyWeekProvider);
  final colors = ref.watch(categoryColorsProvider);
  return ref
      .watch(occurrencesProvider((from: days.first, to: days.last)))
      .whenData((all) => familyActivitiesIn(all, colors));
});

/// Important dates from today for [familyLookAheadDays] days.
final importantDatesProvider = Provider.autoDispose<AsyncValue<List<Occurrence>>>((ref) {
  final today = ref.watch(todayProvider);
  final colors = ref.watch(categoryColorsProvider);
  return ref
      .watch(occurrencesProvider((from: today, to: today.addDays(familyLookAheadDays - 1))))
      .whenData(
        (all) => [
          for (final o in all)
            if (isImportantDate(o, categoryOf(o, colors))) o,
        ],
      );
});

/// Birthdays from today for [familyLookAheadDays] days.
final upcomingBirthdaysProvider = Provider.autoDispose<List<UpcomingBirthday>>(
  (ref) => upcomingBirthdays(
    ref.watch(familyMembersProvider).value ?? const [],
    ref.watch(todayProvider),
  ),
);

/// Each member's current activities (see [currentActivities]), by id.
final currentActivitiesProvider = Provider.autoDispose<Map<String, List<String>>>((ref) {
  final today = ref.watch(todayProvider);
  final seasons = ref.watch(allActivitiesProvider).value ?? const <ActivityRecord>[];
  return {
    for (final m in ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[])
      m.id: currentActivities(m, seasons, today),
  };
});
