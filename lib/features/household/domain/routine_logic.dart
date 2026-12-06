import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';

/// The four seasons by month (meteorological): spring is March to May,
/// summer June to August, fall September to November, winter December to
/// February. [wire] is the stored value.
enum Season {
  spring('spring', 'Spring', 3),
  summer('summer', 'Summer', 6),
  fall('fall', 'Fall', 9),
  winter('winter', 'Winter', 12);

  const Season(this.wire, this.label, this.firstMonth);

  final String wire;
  final String label;

  /// The month it starts in.
  final int firstMonth;

  static Season? fromWire(String wire) => values.where((s) => s.wire == wire).firstOrNull;

  /// The season [day] falls in.
  static Season of(LocalDate day) => switch (day.month) {
    3 || 4 || 5 => spring,
    6 || 7 || 8 => summer,
    9 || 10 || 11 => fall,
    _ => winter,
  };
}

/// A span of days, both ends included.
typedef DayRange = ({LocalDate start, LocalDate end});

LocalDate _lastOfMonth(int year, int month) =>
    LocalDate(year, month, DateTime.utc(year, month + 1, 0).day);

/// The month [day] is in.
DayRange monthOf(LocalDate day) =>
    (start: LocalDate(day.year, day.month, 1), end: _lastOfMonth(day.year, day.month));

/// The season [day] is in; winter runs from December into the next year.
DayRange seasonRangeOf(LocalDate day) {
  final season = Season.of(day);
  final year = season == Season.winter && day.month < 3 ? day.year - 1 : day.year;
  final start = LocalDate(year, season.firstMonth, 1);
  final endMonth = season.firstMonth + 2;
  final end = endMonth > 12 ? _lastOfMonth(year + 1, endMonth - 12) : _lastOfMonth(year, endMonth);
  return (start: start, end: end);
}

/// The seasons a seasonal routine is done in (every season when none are
/// chosen).
Set<Season> seasonsOf(RoutineRecord r) {
  final chosen = {for (final w in r.seasons) ?Season.fromWire(w)};
  return chosen.isEmpty ? Season.values.toSet() : chosen;
}

/// The day of the month a monthly routine is due in [year]/[month]: its
/// day, or the month's last day when the month is shorter.
LocalDate monthlyDueDay(RoutineRecord r, int year, int month) {
  final last = _lastOfMonth(year, month);
  final want = (r.dayOfMonth ?? 1).clamp(1, 31);
  return want > last.day ? last : LocalDate(year, month, want);
}

/// The stretch of days one round of [r] covers around [day]: the day
/// itself for daily and weekly routines, the month for monthly, the
/// season for seasonal. Done once in it is done for it.
DayRange periodOf(RoutineRecord r, LocalDate day) => switch (r.frequency) {
  RoutineFrequency.daily || RoutineFrequency.weekly => (start: day, end: day),
  RoutineFrequency.monthly => monthOf(day),
  RoutineFrequency.seasonal => seasonRangeOf(day),
};

/// Whether [r] is on the schedule on [day]: every day; its weekdays; from
/// its day of the month to the month's end; any day of its seasons.
bool isScheduled(RoutineRecord r, LocalDate day) => switch (r.frequency) {
  RoutineFrequency.daily => true,
  RoutineFrequency.weekly => r.days.contains(day.weekday),
  RoutineFrequency.monthly => !day.isBefore(monthlyDueDay(r, day.year, day.month)),
  RoutineFrequency.seasonal => seasonsOf(r).contains(Season.of(day)),
};

/// The days [r] was done, from [completions] (of any routine).
Set<LocalDate> doneDays(RoutineRecord r, Iterable<RoutineCompletionRecord> completions) => {
  for (final c in completions)
    if (!c.deleted && c.routineId == r.id) c.date,
};

/// Whether [r] was done in the round [day] belongs to.
bool isDoneFor(RoutineRecord r, LocalDate day, Set<LocalDate> done) {
  final p = periodOf(r, day);
  return done.any((d) => !d.isBefore(p.start) && !d.isAfter(p.end));
}

/// Whether [r] still needs doing on [day]: on the schedule and not yet
/// done this round.
bool isDue(RoutineRecord r, LocalDate day, Set<LocalDate> done) =>
    isScheduled(r, day) && !isDoneFor(r, day, done);

/// A routine as the Daily page shows it on a day.
typedef RoutineForDay = ({RoutineRecord routine, bool done});

/// The routines to show on [day]: the ones due, and the ones done on that
/// day (so a tap can be undone). A monthly or seasonal routine done
/// earlier in its round is left out.
List<RoutineForDay> routinesForDay(
  Iterable<RoutineRecord> routines,
  Iterable<RoutineCompletionRecord> completions,
  LocalDate day,
) {
  final out = <RoutineForDay>[];
  for (final r in routines) {
    if (r.deleted || !isScheduled(r, day)) continue;
    final done = doneDays(r, completions);
    if (done.contains(day)) {
      out.add((routine: r, done: true));
    } else if (!isDoneFor(r, day, done)) {
      out.add((routine: r, done: false));
    }
  }
  return out;
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "1st", "2nd", "23rd".
String ordinal(int n) {
  final teen = n % 100 >= 11 && n % 100 <= 13;
  final suffix = teen
      ? 'th'
      : switch (n % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return '$n$suffix';
}

/// "Every day", "Mon, Thu", "Monthly on the 15th", "Spring, Fall".
String scheduleLabel(RoutineRecord r) {
  switch (r.frequency) {
    case RoutineFrequency.daily:
      return 'Every day';
    case RoutineFrequency.weekly:
      final days = {...r.days.where((d) => d >= 1 && d <= 7)}.toList()..sort();
      if (days.isEmpty) return 'No days chosen';
      if (days.length == 7) return 'Every day';
      return [for (final d in days) _weekdays[d - 1]].join(', ');
    case RoutineFrequency.monthly:
      final day = (r.dayOfMonth ?? 1).clamp(1, 31);
      return day >= 31 ? 'Monthly on the last day' : 'Monthly on the ${ordinal(day)}';
    case RoutineFrequency.seasonal:
      final seasons = seasonsOf(r);
      if (seasons.length == 4) return 'Every season';
      return [
        for (final s in Season.values)
          if (seasons.contains(s)) s.label,
      ].join(', ');
  }
}

/// One day's dot in the last-30-days row.
enum DotState {
  /// Done that day.
  done,

  /// Due that day (daily and weekly) and not done.
  missed,

  /// Today, due and not done yet.
  today,

  /// Not a day it was due.
  off,
}

/// The last [days] days up to [today], oldest first, each with whether
/// [r] was done. Daily and weekly routines also show the due days missed;
/// monthly and seasonal ones show only the days they were done.
List<(LocalDate, DotState)> recentDots(
  RoutineRecord r,
  Set<LocalDate> done,
  LocalDate today, {
  int days = 30,
}) {
  final byDay = r.frequency == RoutineFrequency.daily || r.frequency == RoutineFrequency.weekly;
  return [
    for (var i = days - 1; i >= 0; i--)
      if (today.addDays(-i) case final day)
        (
          day,
          done.contains(day)
              ? DotState.done
              : !byDay || !isScheduled(r, day)
              ? DotState.off
              : day == today
              ? DotState.today
              : DotState.missed,
        ),
  ];
}

/// How many rounds in a row [r] has been done, counting back from now.
/// The current round doesn't break the streak until it is over.
int streak(RoutineRecord r, Set<LocalDate> done, LocalDate today) {
  if (done.isEmpty) return 0;
  var count = 0;
  var day = today;
  // Start from the round before when this one isn't done yet.
  if (!isDoneFor(r, day, done)) day = periodOf(r, day).start.addDays(-1);
  final earliest = done.reduce((a, b) => a.isBefore(b) ? a : b);
  for (var guard = 0; guard < 5000 && !day.isBefore(earliest); guard++) {
    final p = periodOf(r, day);
    final scheduledRound = switch (r.frequency) {
      RoutineFrequency.daily || RoutineFrequency.monthly => true,
      RoutineFrequency.weekly => isScheduled(r, day),
      RoutineFrequency.seasonal => seasonsOf(r).contains(Season.of(day)),
    };
    if (scheduledRound) {
      if (!isDoneFor(r, day, done)) break;
      count++;
    }
    day = p.start.addDays(-1);
  }
  return count;
}

/// Inventory items whose warranty ends from [today] to [days] days ahead,
/// soonest first.
List<InventoryItemRecord> warrantiesEndingSoon(
  Iterable<InventoryItemRecord> items,
  LocalDate today, {
  int days = warrantyNoticeDays,
}) {
  final last = today.addDays(days);
  return [
    for (final i in items)
      if (i.warrantyEnd case final end?
          when !i.deleted && !end.isBefore(today) && !end.isAfter(last))
        i,
  ]..sort((a, b) {
    final byEnd = a.warrantyEnd!.compareTo(b.warrantyEnd!);
    return byEnd != 0 ? byEnd : a.name.compareTo(b.name);
  });
}

/// How far ahead a warranty's end is pointed out.
const warrantyNoticeDays = 30;

/// "Warranty ends today", "Warranty ends tomorrow", "Warranty ends in 12
/// days", "Warranty ended".
String warrantyLabel(LocalDate end, LocalDate today) {
  final days = end.toUtcMidnight().difference(today.toUtcMidnight()).inDays;
  if (days < 0) return 'Warranty ended';
  if (days == 0) return 'Warranty ends today';
  if (days == 1) return 'Warranty ends tomorrow';
  return 'Warranty ends in $days days';
}
