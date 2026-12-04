import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';

void main() {
  test('a plain date is stored as YYYY-MM-DD and read back', () {
    final date = LocalDate(2026, 3, 7);
    expect(date.toString(), '2026-03-07');
    expect(LocalDate.parse('2026-03-07'), date);
  });

  test('impossible or badly written dates are refused', () {
    expect(() => LocalDate(2026, 2, 30), throwsArgumentError);
    for (final text in ['2026-2-3', '03/07/2026', '2026-02-30', '', '2026-03-07T00:00']) {
      expect(() => LocalDate.parse(text), throwsFormatException, reason: text);
    }
  });

  test('today is the device date, even late at night', () {
    final lateNight = DateTime(2026, 12, 4, 23, 59);
    expect(LocalDate.today(() => lateNight), LocalDate(2026, 12, 4));
  });

  test('adding days crosses months, years and daylight-saving changes', () {
    expect(LocalDate(2026, 12, 31).addDays(1), LocalDate(2027, 1, 1));
    expect(LocalDate(2026, 3, 1).addDays(-1), LocalDate(2026, 2, 28));
    expect(LocalDate(2026, 3, 7).addDays(2), LocalDate(2026, 3, 9));
    expect(LocalDate(2026, 10, 31).addDays(2), LocalDate(2026, 11, 2));
  });

  test('dates compare by calendar order, and their text sorts the same way', () {
    final a = LocalDate(2026, 9, 30);
    final b = LocalDate(2026, 10, 1);
    expect(a.isBefore(b), isTrue);
    expect(b.isAfter(a), isTrue);
    expect(a.toString().compareTo(b.toString()), lessThan(0));
    expect(LocalDate(2026, 12, 7).weekday, DateTime.monday);
  });

  test('times of day are HH:MM', () {
    expect(isValidTimeOfDay('09:30'), isTrue);
    expect(isValidTimeOfDay('23:59'), isTrue);
    expect(isValidTimeOfDay('9:30'), isFalse);
    expect(isValidTimeOfDay('24:00'), isFalse);
  });
}
