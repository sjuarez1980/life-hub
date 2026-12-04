import 'package:life_hub/core/dates.dart';

/// A US holiday on a date.
class Holiday {
  const Holiday(this.date, this.name, {this.federal = false, this.observed = false});

  final LocalDate date;
  final String name;

  /// A federal holiday (offices and banks closed).
  final bool federal;

  /// The weekday a federal holiday is observed when it falls on a weekend.
  final bool observed;

  /// A stable key, such as "2026-07-03:independence-day-observed".
  String get key {
    final slug = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
    return '$date:${slug.replaceAll(RegExp(r'^-+|-+$'), '')}';
  }

  @override
  bool operator ==(Object other) =>
      other is Holiday &&
      other.date == date &&
      other.name == name &&
      other.federal == federal &&
      other.observed == observed;

  @override
  int get hashCode => Object.hash(date, name, federal, observed);

  @override
  String toString() => '$date $name';
}

/// US holidays, worked out on the device: the 11 federal holidays (with
/// the weekday they are observed when they fall on a weekend) and common
/// observances such as Mother's Day and Halloween.
abstract final class UsHolidays {
  /// Every holiday in [year], by date. An observed day can fall in the
  /// year before (New Year's Day on a Saturday is observed on 31 December).
  static List<Holiday> forYear(int year) {
    final federal = <Holiday>[
      Holiday(LocalDate(year, 1, 1), "New Year's Day", federal: true),
      Holiday(_nth(year, 1, DateTime.monday, 3), 'Martin Luther King Jr. Day', federal: true),
      Holiday(_nth(year, 2, DateTime.monday, 3), "Presidents' Day", federal: true),
      Holiday(_last(year, 5, DateTime.monday), 'Memorial Day', federal: true),
      Holiday(LocalDate(year, 6, 19), 'Juneteenth', federal: true),
      Holiday(LocalDate(year, 7, 4), 'Independence Day', federal: true),
      Holiday(_nth(year, 9, DateTime.monday, 1), 'Labor Day', federal: true),
      Holiday(_nth(year, 10, DateTime.monday, 2), 'Columbus Day', federal: true),
      Holiday(LocalDate(year, 11, 11), 'Veterans Day', federal: true),
      Holiday(_nth(year, 11, DateTime.thursday, 4), 'Thanksgiving', federal: true),
      Holiday(LocalDate(year, 12, 25), 'Christmas Day', federal: true),
    ];
    final observed = <Holiday>[
      for (final h in federal) ?_observed(h),
      // Next year's New Year's Day on a Saturday is observed this year.
      if (LocalDate(year + 1, 1, 1).weekday == DateTime.saturday)
        Holiday(
          LocalDate(year, 12, 31),
          "New Year's Day (observed)",
          federal: true,
          observed: true,
        ),
    ].where((h) => h.date.year == year);
    final easter = _easter(year);
    final others = <Holiday>[
      Holiday(LocalDate(year, 2, 14), "Valentine's Day"),
      Holiday(easter, 'Easter'),
      Holiday(_nth(year, 5, DateTime.sunday, 2), "Mother's Day"),
      Holiday(_nth(year, 6, DateTime.sunday, 3), "Father's Day"),
      Holiday(LocalDate(year, 10, 31), 'Halloween'),
      Holiday(LocalDate(year, 12, 24), 'Christmas Eve'),
      Holiday(LocalDate(year, 12, 31), "New Year's Eve"),
    ];
    return [...federal, ...observed, ...others]..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.name.compareTo(b.name);
    });
  }

  /// Holidays from [from] to [to], both included.
  static List<Holiday> between(LocalDate from, LocalDate to) => [
    for (var year = from.year; year <= to.year; year++)
      ...forYear(year).where((h) => !h.date.isBefore(from) && !h.date.isAfter(to)),
  ];

  /// Saturday holidays are observed on Friday, Sunday ones on Monday.
  static Holiday? _observed(Holiday h) => switch (h.date.weekday) {
    DateTime.saturday => Holiday(
      h.date.addDays(-1),
      '${h.name} (observed)',
      federal: true,
      observed: true,
    ),
    DateTime.sunday => Holiday(
      h.date.addDays(1),
      '${h.name} (observed)',
      federal: true,
      observed: true,
    ),
    _ => null,
  };

  /// The [n]th [weekday] of [month].
  static LocalDate _nth(int year, int month, int weekday, int n) {
    final first = LocalDate(year, month, 1);
    final offset = (weekday - first.weekday + 7) % 7;
    return first.addDays(offset + 7 * (n - 1));
  }

  /// The last [weekday] of [month].
  static LocalDate _last(int year, int month, int weekday) {
    final lastDay = month == 12
        ? LocalDate(year, 12, 31)
        : LocalDate(year, month + 1, 1).addDays(-1);
    final offset = (lastDay.weekday - weekday + 7) % 7;
    return lastDay.addDays(-offset);
  }

  /// Easter Sunday (Gregorian calendar; the anonymous algorithm).
  static LocalDate _easter(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = (h + l - 7 * m + 114) % 31 + 1;
    return LocalDate(year, month, day);
  }
}
