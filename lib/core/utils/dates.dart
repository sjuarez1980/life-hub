/// Small date helpers for display. These work on local time; storage rules
/// (UTC timestamps, plain all-day dates) live in the data layer.
abstract final class Dates {
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// "Thursday, December 3, 2026".
  static String longDate(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} '
      '${date.day}, ${date.year}';

  /// "Good morning" before noon, "Good afternoon" until 5 PM, then
  /// "Good evening".
  static String greeting(DateTime time) {
    if (time.hour < 12) return 'Good morning';
    if (time.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
