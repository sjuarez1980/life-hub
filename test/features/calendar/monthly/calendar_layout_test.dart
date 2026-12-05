import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';

void main() {
  final dec = LocalDate(2026, 12, 1); // A Tuesday.

  test('the week order follows the start day', () {
    expect(CalendarLayout.weekdayOrder(DateTime.sunday), [7, 1, 2, 3, 4, 5, 6]);
    expect(CalendarLayout.weekdayOrder(DateTime.monday), [1, 2, 3, 4, 5, 6, 7]);
    expect(CalendarLayout.weekdayOrder(DateTime.saturday), [
      6,
      7,
      1,
      2,
      3,
      4,
      5,
    ]);
  });

  test('a month grid is whole weeks from the 1st to the last day', () {
    final sunday = CalendarLayout.monthGridDays(dec, DateTime.sunday);
    expect(
      (sunday.first, sunday.last, sunday.length),
      (LocalDate(2026, 11, 29), LocalDate(2027, 1, 2), 35),
    );
    final monday = CalendarLayout.monthGridDays(dec, DateTime.monday);
    expect(
      (monday.first, monday.last),
      (LocalDate(2026, 11, 30), LocalDate(2027, 1, 3)),
    );
    final saturday = CalendarLayout.monthGridDays(dec, DateTime.saturday);
    expect(
      (saturday.first, saturday.last),
      (LocalDate(2026, 11, 28), LocalDate(2027, 1, 1)),
    );
  });

  test('February 2026 fits four weeks from Sunday; August 2026 needs six', () {
    expect(
      CalendarLayout.monthGridDays(LocalDate(2026, 2, 10), DateTime.sunday),
      hasLength(28),
    );
    expect(
      CalendarLayout.monthGridDays(LocalDate(2026, 8, 1), DateTime.sunday),
      hasLength(42),
    );
  });

  test('stepping months keeps the day where the month has it', () {
    expect(
      CalendarLayout.addMonthsKeepingDay(LocalDate(2026, 1, 31), 1),
      LocalDate(2026, 2, 28),
    );
    expect(
      CalendarLayout.addMonthsKeepingDay(LocalDate(2026, 12, 15), 1),
      LocalDate(2027, 1, 15),
    );
    expect(
      CalendarLayout.addMonthsKeepingDay(LocalDate(2026, 1, 15), -1),
      LocalDate(2025, 12, 15),
    );
  });

  test('weeks start on the chosen day', () {
    final fri = LocalDate(2026, 12, 4);
    expect(
      CalendarLayout.startOfWeek(fri, DateTime.sunday),
      LocalDate(2026, 11, 29),
    );
    expect(
      CalendarLayout.startOfWeek(fri, DateTime.monday),
      LocalDate(2026, 11, 30),
    );
    expect(
      CalendarLayout.startOfWeek(fri, DateTime.saturday),
      LocalDate(2026, 11, 28),
    );
    expect(
      CalendarLayout.startOfWeek(LocalDate(2026, 11, 29), DateTime.sunday),
      LocalDate(2026, 11, 29),
    );
  });

  test('titles', () {
    expect(CalendarLayout.monthTitle(dec), 'December 2026');
    expect(
      CalendarLayout.weekTitle(
        CalendarLayout.weekDays(LocalDate(2026, 12, 9), DateTime.sunday),
      ),
      'Dec 6 – 12, 2026',
    );
    expect(
      CalendarLayout.weekTitle(
        CalendarLayout.weekDays(LocalDate(2026, 12, 2), DateTime.sunday),
      ),
      'Nov 29 – Dec 5, 2026',
    );
    expect(
      CalendarLayout.weekTitle(
        CalendarLayout.weekDays(LocalDate(2026, 12, 30), DateTime.sunday),
      ),
      'Dec 27, 2026 – Jan 2, 2027',
    );
    expect(
      CalendarLayout.dayTitle(LocalDate(2026, 12, 4)),
      'Friday, December 4',
    );
    expect(CalendarLayout.shortDay(LocalDate(2026, 12, 11)), 'Fri, Dec 11');
  });
}
