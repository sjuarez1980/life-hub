import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/utils/dates.dart';

void main() {
  test('longDate spells out weekday, month, day and year', () {
    expect(Dates.longDate(DateTime(2026, 12, 3)), 'Thursday, December 3, 2026');
    expect(Dates.longDate(DateTime(2027, 1, 31)), 'Sunday, January 31, 2027');
  });

  test('greeting changes at noon and 5 PM', () {
    expect(Dates.greeting(DateTime(2026, 1, 1, 0, 0)), 'Good morning');
    expect(Dates.greeting(DateTime(2026, 1, 1, 11, 59)), 'Good morning');
    expect(Dates.greeting(DateTime(2026, 1, 1, 12)), 'Good afternoon');
    expect(Dates.greeting(DateTime(2026, 1, 1, 16, 59)), 'Good afternoon');
    expect(Dates.greeting(DateTime(2026, 1, 1, 17)), 'Good evening');
    expect(Dates.greeting(DateTime(2026, 1, 1, 23, 59)), 'Good evening');
  });
}
