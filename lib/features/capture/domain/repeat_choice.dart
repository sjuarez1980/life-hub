import 'package:life_hub/core/dates.dart';
import 'package:rrule/rrule.dart';

/// The friendly repeat options shown in the editors.
enum RepeatKind {
  never('Never'),
  daily('Daily'),
  weekdays('Weekdays'),
  weekly('Weekly'),
  monthly('Monthly'),
  yearly('Yearly'),
  custom('Custom');

  const RepeatKind(this.label);

  final String label;
}

/// How a custom repeat steps.
enum RepeatUnit {
  day('day', 'DAILY'),
  week('week', 'WEEKLY'),
  month('month', 'MONTHLY'),
  year('year', 'YEARLY');

  const RepeatUnit(this.label, this.freq);

  final String label;
  final String freq;
}

/// How a custom repeat ends.
enum RepeatEnd { never, onDate, afterCount }

/// A repeat setting as the person chose it, turned into RFC 5545 RRULE text
/// (the format tasks and events store) with [toRule], and read back with
/// [RepeatChoice.fromRule].
///
/// Weekdays are 1 (Monday) to 7 (Sunday). Monthly repeats on the start
/// date's day of the month, or with [monthlyByWeekday] on its weekday
/// ("the 2nd Thursday", or "the last Friday" from the 29th on).
class RepeatChoice {
  const RepeatChoice({
    this.kind = RepeatKind.never,
    this.weekdays = const {},
    this.monthlyByWeekday = false,
    this.unit = RepeatUnit.week,
    this.interval = 1,
    this.end = RepeatEnd.never,
    this.until,
    this.count = 10,
  });

  static const never = RepeatChoice();

  final RepeatKind kind;

  /// For weekly (and custom weekly) repeats. Empty means the start's weekday.
  final Set<int> weekdays;
  final bool monthlyByWeekday;

  /// For custom repeats.
  final RepeatUnit unit;
  final int interval;
  final RepeatEnd end;
  final LocalDate? until;
  final int count;

  RepeatChoice copyWith({
    RepeatKind? kind,
    Set<int>? weekdays,
    bool? monthlyByWeekday,
    RepeatUnit? unit,
    int? interval,
    RepeatEnd? end,
    LocalDate? until,
    int? count,
  }) => RepeatChoice(
    kind: kind ?? this.kind,
    weekdays: weekdays ?? this.weekdays,
    monthlyByWeekday: monthlyByWeekday ?? this.monthlyByWeekday,
    unit: unit ?? this.unit,
    interval: interval ?? this.interval,
    end: end ?? this.end,
    until: until ?? this.until,
    count: count ?? this.count,
  );

  static const _days = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
  static const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _ordinals = ['1st', '2nd', '3rd', '4th'];

  /// Why this choice can't be saved for a series starting on [start], or
  /// null when it can.
  String? problem(LocalDate start) {
    if (kind != RepeatKind.custom) return null;
    if (interval < 1 || interval > 999) return 'Repeat every 1 to 999.';
    if (end == RepeatEnd.afterCount && (count < 1 || count > 999)) {
      return 'End after 1 to 999 times.';
    }
    if (end == RepeatEnd.onDate) {
      if (until == null) return 'Choose an end date.';
      if (until!.isBefore(start)) return 'The end date is before the start.';
    }
    return null;
  }

  /// The RRULE text for a series starting on [start]; null for never.
  String? toRule(LocalDate start) {
    String days(Set<int> set) {
      final list = (set.isEmpty ? {start.weekday} : set).toList()..sort();
      return list.map((d) => _days[d - 1]).join(',');
    }

    String monthly() => monthlyByWeekday
        ? 'BYDAY=${_weekOfMonth(start)}${_days[start.weekday - 1]}'
        : 'BYMONTHDAY=${start.day}';

    switch (kind) {
      case RepeatKind.never:
        return null;
      case RepeatKind.daily:
        return 'RRULE:FREQ=DAILY';
      case RepeatKind.weekdays:
        return 'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR';
      case RepeatKind.weekly:
        return 'RRULE:FREQ=WEEKLY;BYDAY=${days(weekdays)}';
      case RepeatKind.monthly:
        return 'RRULE:FREQ=MONTHLY;${monthly()}';
      case RepeatKind.yearly:
        return 'RRULE:FREQ=YEARLY';
      case RepeatKind.custom:
        final parts = ['FREQ=${unit.freq}'];
        if (interval > 1) parts.add('INTERVAL=$interval');
        if (unit == RepeatUnit.week) parts.add('BYDAY=${days(weekdays)}');
        if (unit == RepeatUnit.month) parts.add(monthly());
        switch (end) {
          case RepeatEnd.never:
            break;
          case RepeatEnd.onDate:
            final u = until!;
            parts.add(
              'UNTIL=${u.year.toString().padLeft(4, '0')}'
              '${u.month.toString().padLeft(2, '0')}'
              '${u.day.toString().padLeft(2, '0')}T000000Z',
            );
          case RepeatEnd.afterCount:
            parts.add('COUNT=$count');
        }
        return 'RRULE:${parts.join(';')}';
    }
  }

  /// Reads [rule] back into the friendly choice that makes it, falling back
  /// to [RepeatKind.custom] for anything the simple options can't say.
  factory RepeatChoice.fromRule(String? rule, LocalDate start) {
    if (rule == null || rule.trim().isEmpty) return never;
    final trimmed = rule.trim();
    final RecurrenceRule parsed;
    try {
      parsed = RecurrenceRule.fromString(
        trimmed.toUpperCase().startsWith('RRULE:') ? trimmed : 'RRULE:$trimmed',
      );
    } on Object {
      return never;
    }
    final interval = parsed.interval ?? 1;
    final weekdays = {
      for (final entry in parsed.byWeekDays)
        if (entry.occurrence == null) entry.day,
    };
    final byWeekday = parsed.byWeekDays.any((e) => e.occurrence != null);
    final unit = switch (parsed.frequency) {
      Frequency.daily => RepeatUnit.day,
      Frequency.weekly => RepeatUnit.week,
      Frequency.monthly => RepeatUnit.month,
      Frequency.yearly => RepeatUnit.year,
      _ => null,
    };
    if (unit == null) return never;
    final hasEnd = parsed.count != null || parsed.until != null;
    final simple = interval == 1 && !hasEnd;
    if (simple) {
      final plainMonthly =
          parsed.byWeekDays.isEmpty &&
          (parsed.byMonthDays.isEmpty ||
              parsed.byMonthDays.single == start.day);
      switch (unit) {
        case RepeatUnit.day when parsed.byWeekDays.isEmpty:
          return const RepeatChoice(kind: RepeatKind.daily);
        case RepeatUnit.week when _isWeekdays(weekdays) && !byWeekday:
          return const RepeatChoice(kind: RepeatKind.weekdays);
        case RepeatUnit.week when !byWeekday:
          return RepeatChoice(kind: RepeatKind.weekly, weekdays: weekdays);
        case RepeatUnit.month when plainMonthly:
          return const RepeatChoice(kind: RepeatKind.monthly);
        case RepeatUnit.month when byWeekday && parsed.byMonthDays.isEmpty:
          return const RepeatChoice(
            kind: RepeatKind.monthly,
            monthlyByWeekday: true,
          );
        case RepeatUnit.year
            when parsed.byMonths.isEmpty && parsed.byMonthDays.isEmpty:
          return const RepeatChoice(kind: RepeatKind.yearly);
        default:
          break;
      }
    }
    final until = parsed.until;
    return RepeatChoice(
      kind: RepeatKind.custom,
      unit: unit,
      interval: interval,
      weekdays: weekdays,
      monthlyByWeekday: byWeekday,
      end: parsed.count != null
          ? RepeatEnd.afterCount
          : until != null
          ? RepeatEnd.onDate
          : RepeatEnd.never,
      count: parsed.count ?? 10,
      until: until == null
          ? null
          : LocalDate(until.year, until.month, until.day),
    );
  }

  /// A short description such as "Weekly on Mon, Wed" for a series
  /// starting on [start].
  String describe(LocalDate start) {
    String days(Set<int> set) =>
        ((set.isEmpty ? {start.weekday} : set).toList()..sort())
            .map((d) => dayNames[d - 1])
            .join(', ');
    String monthly() => monthlyByWeekday
        ? 'on the ${_weekOfMonth(start) == -1 ? 'last' : _ordinals[_weekOfMonth(start) - 1]} '
              '${dayNames[start.weekday - 1]}'
        : 'on day ${start.day}';
    switch (kind) {
      case RepeatKind.never:
        return 'Never';
      case RepeatKind.daily:
        return 'Daily';
      case RepeatKind.weekdays:
        return 'Weekdays';
      case RepeatKind.weekly:
        return 'Weekly on ${days(weekdays)}';
      case RepeatKind.monthly:
        return 'Monthly ${monthly()}';
      case RepeatKind.yearly:
        return 'Yearly';
      case RepeatKind.custom:
        final every = interval == 1
            ? 'Every ${unit.label}'
            : 'Every $interval ${unit.label}s';
        final detail = switch (unit) {
          RepeatUnit.week => ' on ${days(weekdays)}',
          RepeatUnit.month => ' ${monthly()}',
          _ => '',
        };
        final ending = switch (end) {
          RepeatEnd.never => '',
          RepeatEnd.onDate => ', until $until',
          RepeatEnd.afterCount => ', $count times',
        };
        return '$every$detail$ending';
    }
  }

  /// Which week of its month [date] falls in: 1–4, or -1 (last) from the
  /// 29th on.
  static int _weekOfMonth(LocalDate date) =>
      date.day > 28 ? -1 : (date.day - 1) ~/ 7 + 1;

  static bool _isWeekdays(Set<int> days) =>
      days.length == 5 && days.containsAll(const {1, 2, 3, 4, 5});

  @override
  bool operator ==(Object other) =>
      other is RepeatChoice &&
      other.kind == kind &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays) &&
      other.monthlyByWeekday == monthlyByWeekday &&
      other.unit == unit &&
      other.interval == interval &&
      other.end == end &&
      other.until == until &&
      other.count == count;

  @override
  int get hashCode => Object.hash(
    kind,
    Object.hashAllUnordered(weekdays),
    monthlyByWeekday,
    unit,
    interval,
    end,
    until,
    count,
  );

  @override
  String toString() => 'RepeatChoice($kind)';
}
