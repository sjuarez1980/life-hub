import 'package:life_hub/core/dates.dart';
import 'package:rrule/rrule.dart';

/// The next date of a repeating task, and the rule the next one carries.
typedef NextOccurrence = ({LocalDate date, String rule});

/// Repeat rules for tasks, stored as RFC 5545 RRULE text such as
/// "RRULE:FREQ=WEEKLY;BYDAY=MO,WE". Each occurrence is its own task; the
/// next one is made when the current one is completed.
abstract final class Recurrence {
  static String daily({int interval = 1}) => _rule('DAILY', interval, '');

  /// Every week (or every [interval] weeks) on [weekdays]: 1 = Monday ...
  /// 7 = Sunday.
  static String weekly(Set<int> weekdays, {int interval = 1}) {
    if (weekdays.isEmpty || weekdays.any((d) => d < 1 || d > 7)) {
      throw ArgumentError.value(weekdays, 'weekdays', 'Use 1 (Mon) to 7 (Sun)');
    }
    final days = (weekdays.toList()..sort()).map((d) => _days[d - 1]).join(',');
    return _rule('WEEKLY', interval, ';BYDAY=$days');
  }

  /// Every month on day [day] (1–31). Months without that day are skipped,
  /// as the RRULE standard says.
  static String monthlyByDate(int day, {int interval = 1}) {
    if (day < 1 || day > 31) throw ArgumentError.value(day, 'day');
    return _rule('MONTHLY', interval, ';BYMONTHDAY=$day');
  }

  /// Every month on the [week]th [weekday]: week 1–4, or -1 for the last
  /// one ("the last Friday").
  static String monthlyByWeekday(int week, int weekday, {int interval = 1}) {
    if (week == 0 || week < -1 || week > 4) throw ArgumentError.value(week, 'week');
    if (weekday < 1 || weekday > 7) throw ArgumentError.value(weekday, 'weekday');
    return _rule('MONTHLY', interval, ';BYDAY=$week${_days[weekday - 1]}');
  }

  /// Every year on the date of the occurrence it starts from.
  static String yearly({int interval = 1}) => _rule('YEARLY', interval, '');

  /// The first occurrence of [rule] after [after], where [after] is the
  /// date of the current occurrence. Null when the rule has ended (UNTIL
  /// passed, or COUNT used up) or can't be read.
  ///
  /// COUNT counts the current occurrence, so the next one carries
  /// COUNT - 1 and the series ends after the right number of tasks.
  static NextOccurrence? next(String rule, LocalDate after) {
    final RecurrenceRule parsed;
    try {
      parsed = RecurrenceRule.fromString(_normalize(rule));
    } on Object {
      return null;
    }
    final count = parsed.count;
    if (count != null && count <= 1) return null;
    final start = after.toUtcMidnight();
    final DateTime? found;
    try {
      found = parsed
          .getInstances(start: start, after: start)
          .take(1)
          .firstOrNull;
    } on Object {
      return null;
    }
    if (found == null) return null;
    final nextRule = count == null ? rule : _withCount(rule, count - 1);
    return (date: LocalDate.fromDateTime(found), rule: nextRule);
  }

  /// Whether [rule] can be read.
  static bool isValid(String rule) {
    try {
      RecurrenceRule.fromString(_normalize(rule));
      return true;
    } on Object {
      return false;
    }
  }

  static const _days = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

  static String _rule(String freq, int interval, String rest) {
    if (interval < 1) throw ArgumentError.value(interval, 'interval');
    final every = interval == 1 ? '' : ';INTERVAL=$interval';
    return 'RRULE:FREQ=$freq$every$rest';
  }

  static String _normalize(String rule) {
    final trimmed = rule.trim();
    return trimmed.toUpperCase().startsWith('RRULE:') ? trimmed : 'RRULE:$trimmed';
  }

  /// [rule] with its COUNT changed, everything else as written.
  static String _withCount(String rule, int count) =>
      rule.replaceFirstMapped(
        RegExp('COUNT=\\d+', caseSensitive: false),
        (_) => 'COUNT=$count',
      );
}
