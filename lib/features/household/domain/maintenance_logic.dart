import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';

/// [date] moved [count] [unit]s forward (backward for a negative count).
/// Months and years keep the day of the month, or use the month's last day
/// when it is shorter: Jan 31 plus a month is Feb 28 (29 in a leap year),
/// and Feb 29 plus a year is Feb 28.
LocalDate addInterval(LocalDate date, int count, IntervalUnit unit) {
  switch (unit) {
    case IntervalUnit.days:
      return date.addDays(count);
    case IntervalUnit.weeks:
      return date.addDays(count * 7);
    case IntervalUnit.months || IntervalUnit.years:
      final months = unit == IntervalUnit.years ? count * 12 : count;
      final index = date.year * 12 + (date.month - 1) + months;
      final year = index ~/ 12;
      final month = index % 12 + 1;
      final last = DateTime.utc(year, month + 1, 0).day;
      return LocalDate(year, month, date.day > last ? last : date.day);
  }
}

/// When an item done on [done] is next due: one interval later.
LocalDate nextDueAfter(LocalDate done, int count, IntervalUnit unit) =>
    addInterval(done, count < 1 ? 1 : count, unit);

/// "Every month", "Every 3 months", "Every 2 weeks".
String intervalLabel(int count, IntervalUnit unit) =>
    count <= 1 ? 'Every ${unit.one}' : 'Every $count ${unit.many}';

/// Where an item stands against today.
enum MaintenanceStatus {
  overdue('Overdue'),
  dueSoon('Due soon'),
  later('Later'),
  unscheduled('No due date');

  const MaintenanceStatus(this.label);

  final String label;
}

/// How many days ahead counts as due soon.
const dueSoonDays = 30;

/// Days from [from] to [to]: positive when [to] is later.
int daysBetween(LocalDate from, LocalDate to) =>
    to.toUtcMidnight().difference(from.toUtcMidnight()).inDays;

/// Overdue once its due day has passed; due soon from today until
/// [dueSoonDays] ahead.
MaintenanceStatus maintenanceStatus(MaintenanceItemRecord item, LocalDate today) {
  final due = item.nextDue;
  if (due == null) return MaintenanceStatus.unscheduled;
  if (due.isBefore(today)) return MaintenanceStatus.overdue;
  if (daysBetween(today, due) <= dueSoonDays) return MaintenanceStatus.dueSoon;
  return MaintenanceStatus.later;
}

bool isOverdue(MaintenanceItemRecord item, LocalDate today) =>
    maintenanceStatus(item, today) == MaintenanceStatus.overdue;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Mar 3", with the year when it isn't [today]'s year.
String shortDate(LocalDate day, LocalDate today) =>
    '${_months[day.month - 1]} ${day.day}${day.year == today.year ? '' : ', ${day.year}'}';

/// "Due today", "Due tomorrow", "Due in 5 days", "Due Mar 3",
/// "1 day overdue", "12 days overdue" or "No due date".
String dueLabel(MaintenanceItemRecord item, LocalDate today) {
  final due = item.nextDue;
  if (due == null) return MaintenanceStatus.unscheduled.label;
  final days = daysBetween(today, due);
  if (days < 0) return days == -1 ? '1 day overdue' : '${-days} days overdue';
  if (days == 0) return 'Due today';
  if (days == 1) return 'Due tomorrow';
  if (days <= 7) return 'Due in $days days';
  return 'Due ${shortDate(due, today)}';
}

/// The days [item] is due from [from] to [to]: its next due day and, after
/// it, one every interval (what the schedule says if it is done on time).
/// An overdue item's later days count from [today], as if done today.
/// None when it has no due day.
List<LocalDate> dueDatesBetween(
  MaintenanceItemRecord item,
  LocalDate from,
  LocalDate to, {
  required LocalDate today,
}) {
  final next = item.nextDue;
  if (item.deleted || next == null) return const [];
  final out = <LocalDate>[if (!next.isBefore(from) && !next.isAfter(to)) next];
  final count = item.intervalCount < 1 ? 1 : item.intervalCount;
  final base = next.isBefore(today) ? today : next;
  // Counted from the base each time, so a Jan 31 monthly item is due on
  // the last day of every month, not drifting to the 28th.
  // Skip the intervals that surely end before [from] (a unit is at most
  // this many days long), so far-off months don't step through years.
  final longest = switch (item.intervalUnit) {
    IntervalUnit.days => 1,
    IntervalUnit.weeks => 7,
    IntervalUnit.months => 31,
    IntervalUnit.years => 366,
  };
  final skip = daysBetween(base, from) ~/ (count * longest);
  for (var k = skip < 1 ? 1 : skip; k <= skip + 100000; k++) {
    final day = addInterval(base, k * count, item.intervalUnit);
    if (day.isAfter(to)) break;
    if (!day.isBefore(from)) out.add(day);
  }
  return out;
}

/// [items] in groups (overdue, due soon, later, no due date), each by due
/// day then name; empty groups are left out.
List<(MaintenanceStatus, List<MaintenanceItemRecord>)> groupMaintenance(
  Iterable<MaintenanceItemRecord> items,
  LocalDate today,
) {
  final groups = {for (final s in MaintenanceStatus.values) s: <MaintenanceItemRecord>[]};
  for (final item in items) {
    if (!item.deleted) groups[maintenanceStatus(item, today)]!.add(item);
  }
  int byDue(MaintenanceItemRecord a, MaintenanceItemRecord b) {
    final ad = a.nextDue;
    final bd = b.nextDue;
    if (ad != null && bd != null && ad != bd) return ad.compareTo(bd);
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  }

  return [
    for (final MapEntry(key: status, value: list) in groups.entries)
      if (list.isNotEmpty) (status, list..sort(byDue)),
  ];
}

/// The total of the recorded costs in [logs], in cents.
int totalCost(Iterable<MaintenanceLogRecord> logs) =>
    logs.fold(0, (sum, l) => l.deleted ? sum : sum + (l.costCents ?? 0));

/// One entry in the starter checklist: a common job for a Colorado home.
class StarterTask {
  const StarterTask({
    required this.key,
    required this.name,
    required this.count,
    required this.unit,
    required this.notes,
    this.month,
  });

  /// Stored on the item it makes, so the checklist knows it was added.
  final String key;
  final String name;
  final int count;
  final IntervalUnit unit;
  final String notes;

  /// For seasonal jobs: the month it is usually done (1–12).
  final int? month;

  /// The first due day for a new item from this entry: the first of its
  /// month (this year, or next year once that month has started); today
  /// for jobs with no season.
  LocalDate firstDue(LocalDate today) {
    final m = month;
    if (m == null) return today;
    final thisYear = LocalDate(today.year, m, 1);
    return today.month < m ? thisYear : LocalDate(today.year + 1, m, 1);
  }
}

/// Common Colorado home jobs the person can pick from. Nothing is made
/// until they choose.
const starterTasks = [
  StarterTask(
    key: 'furnace_filter',
    name: 'Replace furnace filter',
    count: 3,
    unit: IntervalUnit.months,
    notes: 'Dry, dusty air and wildfire smoke clog filters fast; check monthly in smoke season.',
  ),
  StarterTask(
    key: 'smoke_co_test',
    name: 'Test smoke and CO detectors',
    count: 1,
    unit: IntervalUnit.months,
    notes: 'Press each test button. Colorado requires a CO alarm near every sleeping area.',
  ),
  StarterTask(
    key: 'detector_batteries',
    name: 'Replace detector batteries',
    count: 1,
    unit: IntervalUnit.years,
    notes: 'Replace the whole alarm once it is 10 years old.',
  ),
  StarterTask(
    key: 'sprinkler_blowout',
    name: 'Sprinkler system blowout',
    count: 1,
    unit: IntervalUnit.years,
    month: 10,
    notes: 'Before the first hard freeze, usually early to mid October on the Front Range.',
  ),
  StarterTask(
    key: 'sprinkler_startup',
    name: 'Sprinkler startup and backflow test',
    count: 1,
    unit: IntervalUnit.years,
    month: 5,
    notes: 'After the last frost, usually mid May. Many cities want a yearly backflow test.',
  ),
  StarterTask(
    key: 'hose_bibs',
    name: 'Winterize outdoor faucets',
    count: 1,
    unit: IntervalUnit.years,
    month: 10,
    notes: 'Disconnect hoses and shut off and drain outdoor faucets.',
  ),
  StarterTask(
    key: 'gutters',
    name: 'Clean gutters and downspouts',
    count: 6,
    unit: IntervalUnit.months,
    month: 11,
    notes: 'After the leaves fall, and again in spring. Check for ice-dam damage.',
  ),
  StarterTask(
    key: 'water_heater_flush',
    name: 'Flush water heater',
    count: 1,
    unit: IntervalUnit.years,
    notes: 'Hard water leaves sediment; flushing keeps it efficient. Check the anode rod too.',
  ),
  StarterTask(
    key: 'furnace_service',
    name: 'Furnace tune-up',
    count: 1,
    unit: IntervalUnit.years,
    month: 9,
    notes: 'Before heating season.',
  ),
  StarterTask(
    key: 'ac_service',
    name: 'AC or swamp cooler service',
    count: 1,
    unit: IntervalUnit.years,
    month: 5,
    notes: 'Start up and service before summer; drain a swamp cooler in the fall.',
  ),
  StarterTask(
    key: 'radon_test',
    name: 'Radon test',
    count: 2,
    unit: IntervalUnit.years,
    notes: 'Much of Colorado has high radon. Test in the lowest lived-in level.',
  ),
  StarterTask(
    key: 'roof_hail',
    name: 'Roof and hail damage check',
    count: 1,
    unit: IntervalUnit.years,
    month: 9,
    notes: 'After hail season; look for dented vents, gutters and missing granules.',
  ),
  StarterTask(
    key: 'dryer_vent',
    name: 'Clean dryer vent',
    count: 1,
    unit: IntervalUnit.years,
    notes: 'Lint in the vent is a fire risk.',
  ),
];
