import 'package:life_hub/core/dates.dart';
import 'package:rrule/rrule.dart';

/// A repeating event's rule cut in two at an occurrence date: [before]
/// keeps the occurrences before it, [after] makes the rest, starting there.
typedef SplitRule = ({String before, String after});

/// Rule arithmetic for repeating events (RFC 5545 RRULE text, with the
/// series' start date as DTSTART at midnight).
abstract final class EventSeries {
  /// Reads [rule], with or without the "RRULE:" prefix. Null if unreadable.
  static RecurrenceRule? parse(String? rule) {
    if (rule == null || rule.trim().isEmpty) return null;
    final trimmed = rule.trim();
    try {
      return RecurrenceRule.fromString(
        trimmed.toUpperCase().startsWith('RRULE:') ? trimmed : 'RRULE:$trimmed',
      );
    } on Object {
      return null;
    }
  }

  /// Whether [rule] repeats on [date] for a series starting on [start]
  /// (exceptions not considered).
  static bool occursOn(String rule, LocalDate start, LocalDate date) {
    final parsed = parse(rule);
    if (parsed == null) return date == start;
    if (date.isBefore(start)) return false;
    final at = date.toUtcMidnight();
    return parsed
        .getInstances(
          start: start.toUtcMidnight(),
          after: at,
          includeAfter: true,
          before: at,
          includeBefore: true,
        )
        .isNotEmpty;
  }

  /// How many times [rule] repeats before [date] (exceptions count, as
  /// they do for COUNT).
  static int countBefore(String rule, LocalDate start, LocalDate date) {
    final parsed = parse(rule);
    if (parsed == null || !date.isAfter(start)) return 0;
    return parsed.getInstances(start: start.toUtcMidnight(), before: date.toUtcMidnight()).length;
  }

  /// Splits [rule] (series starting on [start]) at [date], an occurrence
  /// after the start. A rule with COUNT shares the count between the two
  /// parts; otherwise the first part ends the day before [date] and the
  /// second keeps the original end.
  static SplitRule split(String rule, LocalDate start, LocalDate date) {
    final parsed = parse(rule);
    if (parsed == null) throw ArgumentError.value(rule, 'rule', 'Unreadable');
    if (!date.isAfter(start)) {
      throw ArgumentError.value(date, 'date', 'Must be after the start');
    }
    final count = parsed.count;
    if (count != null) {
      final used = countBefore(rule, start, date);
      return (
        before: _text(parsed.copyWith(count: used)),
        after: _text(parsed.copyWith(count: count - used)),
      );
    }
    final dayBefore = date.addDays(-1).toUtcMidnight();
    return (before: _text(parsed.copyWith(until: dayBefore)), after: _text(parsed));
  }

  /// [rule] ending on the day before [date] (for a series that stops at
  /// [date]). Null when nothing would be left (no occurrence before it).
  static String? endBefore(String rule, LocalDate start, LocalDate date) {
    if (!date.isAfter(start)) return null;
    return split(rule, start, date).before;
  }

  static String _text(RecurrenceRule rule) => rule.toString();
}
