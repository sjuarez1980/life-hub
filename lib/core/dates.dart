/// A calendar date with no time and no time zone ("all-day" dates such as a
/// task's due date). Stored as "YYYY-MM-DD" text, which sorts by date.
class LocalDate implements Comparable<LocalDate> {
  /// Throws ArgumentError for a date that doesn't exist (2026-02-30).
  LocalDate(this.year, this.month, this.day) {
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      throw ArgumentError('Not a real date: $year-$month-$day');
    }
  }

  /// The date [dateTime] falls on, in its own time zone (local or UTC).
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  /// Today on this device.
  factory LocalDate.today([DateTime Function() clock = DateTime.now]) =>
      LocalDate.fromDateTime(clock().toLocal());

  /// Parses "YYYY-MM-DD". Throws FormatException otherwise.
  factory LocalDate.parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) throw FormatException('Expected YYYY-MM-DD', text);
    try {
      return LocalDate(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
    } on ArgumentError {
      throw FormatException('Not a real date', text);
    }
  }

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// This date at midnight UTC: a fixed point for date arithmetic that no
  /// daylight-saving change can shift.
  DateTime toUtcMidnight() => DateTime.utc(year, month, day);

  /// 1 = Monday ... 7 = Sunday.
  int get weekday => toUtcMidnight().weekday;

  LocalDate addDays(int days) =>
      LocalDate.fromDateTime(toUtcMidnight().add(Duration(days: days)));

  bool isBefore(LocalDate other) => compareTo(other) < 0;
  bool isAfter(LocalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDate other) => toString().compareTo(other.toString());

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  /// "YYYY-MM-DD".
  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}

/// Whether [text] is a wall-clock time "HH:MM" (00:00 to 23:59).
bool isValidTimeOfDay(String text) =>
    RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(text);
