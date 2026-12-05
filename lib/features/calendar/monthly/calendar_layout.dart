import 'package:life_hub/core/dates.dart';

/// Date math for calendar grids. Weekdays are 1 (Monday) to 7 (Sunday), as
/// DateTime.weekday.
abstract final class CalendarLayout {
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec', //
  ];
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday', //
  ];

  /// The first day of [date]'s month.
  static LocalDate monthOf(LocalDate date) =>
      LocalDate(date.year, date.month, 1);

  /// The first day of the month [months] after [month]'s (negative for
  /// before).
  static LocalDate addMonths(LocalDate month, int months) {
    final index = month.year * 12 + month.month - 1 + months;
    return LocalDate(index ~/ 12, index % 12 + 1, 1);
  }

  /// [date] moved by [months], kept on the same day where the month has it
  /// (31 January plus one month is 28 or 29 February).
  static LocalDate addMonthsKeepingDay(LocalDate date, int months) {
    final first = addMonths(date, months);
    final last = daysInMonth(first);
    return LocalDate(
      first.year,
      first.month,
      date.day > last ? last : date.day,
    );
  }

  static int daysInMonth(LocalDate month) =>
      DateTime.utc(month.year, month.month + 1, 0).day;

  /// The week's days in order, starting on [weekStart].
  static List<int> weekdayOrder(int weekStart) => [
    for (var i = 0; i < 7; i++) (weekStart - 1 + i) % 7 + 1,
  ];

  /// The first day of the week containing [date].
  static LocalDate startOfWeek(LocalDate date, int weekStart) =>
      date.addDays(-((date.weekday - weekStart + 7) % 7));

  /// The seven days of the week containing [date].
  static List<LocalDate> weekDays(LocalDate date, int weekStart) {
    final first = startOfWeek(date, weekStart);
    return [for (var i = 0; i < 7; i++) first.addDays(i)];
  }

  /// Every day the month grid for [month] shows: whole weeks from the one
  /// holding the 1st to the one holding the last day (5 or 6 weeks, or 4
  /// for a February that fits exactly).
  static List<LocalDate> monthGridDays(LocalDate month, int weekStart) {
    final first = monthOf(month);
    final last = LocalDate(first.year, first.month, daysInMonth(first));
    final start = startOfWeek(first, weekStart);
    final end = startOfWeek(last, weekStart).addDays(6);
    return [for (var d = start; !d.isAfter(end); d = d.addDays(1)) d];
  }

  static int daysBetween(LocalDate from, LocalDate to) =>
      to.toUtcMidnight().difference(from.toUtcMidnight()).inDays;

  /// "December 2026".
  static String monthTitle(LocalDate month) =>
      '${_months[month.month - 1]} ${month.year}';

  /// "Dec 6 – 12, 2026", "Nov 29 – Dec 5, 2026" or "Dec 27, 2026 – Jan 2, 2027".
  static String weekTitle(List<LocalDate> days) {
    final a = days.first;
    final b = days.last;
    if (a.year != b.year) {
      return '${_shortMonths[a.month - 1]} ${a.day}, ${a.year} – '
          '${_shortMonths[b.month - 1]} ${b.day}, ${b.year}';
    }
    final end = a.month == b.month
        ? '${b.day}'
        : '${_shortMonths[b.month - 1]} ${b.day}';
    return '${_shortMonths[a.month - 1]} ${a.day} – $end, ${b.year}';
  }

  /// "Friday, December 4".
  static String dayTitle(LocalDate day) =>
      '${_weekdays[day.weekday - 1]}, ${_months[day.month - 1]} ${day.day}';

  /// "Fri, Dec 4".
  static String shortDay(LocalDate day) =>
      '${_weekdays[day.weekday - 1].substring(0, 3)}, ${_shortMonths[day.month - 1]} ${day.day}';

  /// "SUN" ... "SAT" style column headings.
  static String weekdayHeading(int weekday) =>
      _weekdays[weekday - 1].substring(0, 3).toUpperCase();

  /// "Sunday" etc.
  static String weekdayName(int weekday) => _weekdays[weekday - 1];
}
