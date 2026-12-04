import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/us_holidays.dart';

void main() {
  Map<String, LocalDate> byName(int year) => {
    for (final h in UsHolidays.forYear(year)) h.name: h.date,
  };

  test('2026: every holiday on its date', () {
    expect(byName(2026), {
      "New Year's Day": LocalDate(2026, 1, 1),
      'Martin Luther King Jr. Day': LocalDate(2026, 1, 19),
      "Valentine's Day": LocalDate(2026, 2, 14),
      "Presidents' Day": LocalDate(2026, 2, 16),
      'Easter': LocalDate(2026, 4, 5),
      "Mother's Day": LocalDate(2026, 5, 10),
      'Memorial Day': LocalDate(2026, 5, 25),
      'Juneteenth': LocalDate(2026, 6, 19),
      "Father's Day": LocalDate(2026, 6, 21),
      'Independence Day (observed)': LocalDate(2026, 7, 3),
      'Independence Day': LocalDate(2026, 7, 4),
      'Labor Day': LocalDate(2026, 9, 7),
      'Columbus Day': LocalDate(2026, 10, 12),
      'Halloween': LocalDate(2026, 10, 31),
      'Veterans Day': LocalDate(2026, 11, 11),
      'Thanksgiving': LocalDate(2026, 11, 26),
      'Christmas Eve': LocalDate(2026, 12, 24),
      'Christmas Day': LocalDate(2026, 12, 25),
      "New Year's Eve": LocalDate(2026, 12, 31),
    });
  });

  test('2027: weekend holidays get their observed weekday', () {
    expect(byName(2027), {
      "New Year's Day": LocalDate(2027, 1, 1),
      'Martin Luther King Jr. Day': LocalDate(2027, 1, 18),
      "Valentine's Day": LocalDate(2027, 2, 14),
      "Presidents' Day": LocalDate(2027, 2, 15),
      'Easter': LocalDate(2027, 3, 28),
      "Mother's Day": LocalDate(2027, 5, 9),
      'Memorial Day': LocalDate(2027, 5, 31),
      'Juneteenth (observed)': LocalDate(2027, 6, 18),
      'Juneteenth': LocalDate(2027, 6, 19),
      "Father's Day": LocalDate(2027, 6, 20),
      'Independence Day': LocalDate(2027, 7, 4),
      'Independence Day (observed)': LocalDate(2027, 7, 5),
      'Labor Day': LocalDate(2027, 9, 6),
      'Columbus Day': LocalDate(2027, 10, 11),
      'Halloween': LocalDate(2027, 10, 31),
      'Veterans Day': LocalDate(2027, 11, 11),
      'Thanksgiving': LocalDate(2027, 11, 25),
      'Christmas Day (observed)': LocalDate(2027, 12, 24),
      'Christmas Eve': LocalDate(2027, 12, 24),
      'Christmas Day': LocalDate(2027, 12, 25),
      // 1 January 2028 is a Saturday.
      "New Year's Day (observed)": LocalDate(2027, 12, 31),
      "New Year's Eve": LocalDate(2027, 12, 31),
    });
  });

  test('observed days are marked federal and observed; others are not federal', () {
    final holidays = UsHolidays.forYear(2027);
    final observed = holidays.firstWhere((h) => h.name == 'Independence Day (observed)');
    expect((observed.federal, observed.observed), (true, true));
    final halloween = holidays.firstWhere((h) => h.name == 'Halloween');
    expect((halloween.federal, halloween.observed), (false, false));
    expect(holidays.where((h) => h.federal && !h.observed), hasLength(11));
  });

  test('sorted by date, with stable keys', () {
    final holidays = UsHolidays.forYear(2026);
    for (var i = 1; i < holidays.length; i++) {
      expect(holidays[i - 1].date.isAfter(holidays[i].date), isFalse);
    }
    expect(holidays.firstWhere((h) => h.observed).key, '2026-07-03:independence-day-observed');
  });

  test('between covers a range across a year end, both ends included', () {
    final names = UsHolidays.between(
      LocalDate(2027, 12, 24),
      LocalDate(2028, 1, 1),
    ).map((h) => '${h.date} ${h.name}');
    expect(names, [
      '2027-12-24 Christmas Day (observed)',
      '2027-12-24 Christmas Eve',
      '2027-12-25 Christmas Day',
      "2027-12-31 New Year's Day (observed)",
      "2027-12-31 New Year's Eve",
      "2028-01-01 New Year's Day",
    ]);
  });
}
