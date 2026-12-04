import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/tasks/domain/recurrence.dart';

void main() {
  /// The next [count] dates of [rule], each found from the one before, the
  /// way completing one occurrence makes the next.
  List<String> chain(String rule, LocalDate start, int count) {
    final dates = <String>[];
    var current = start;
    var currentRule = rule;
    for (var i = 0; i < count; i++) {
      final next = Recurrence.next(currentRule, current);
      if (next == null) break;
      dates.add(next.date.toString());
      current = next.date;
      currentRule = next.rule;
    }
    return dates;
  }

  test('daily', () {
    expect(Recurrence.daily(), 'RRULE:FREQ=DAILY');
    expect(chain(Recurrence.daily(), LocalDate(2026, 12, 30), 3), [
      '2026-12-31',
      '2027-01-01',
      '2027-01-02',
    ]);
    expect(chain(Recurrence.daily(interval: 3), LocalDate(2026, 12, 4), 2), [
      '2026-12-07',
      '2026-12-10',
    ]);
  });

  test('weekly on chosen days', () {
    final rule = Recurrence.weekly({DateTime.monday, DateTime.wednesday, DateTime.friday});
    expect(rule, 'RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR');
    // From Friday 4 December 2026.
    expect(chain(rule, LocalDate(2026, 12, 4), 4), [
      '2026-12-07',
      '2026-12-09',
      '2026-12-11',
      '2026-12-14',
    ]);
  });

  test('every other week on one day', () {
    final rule = Recurrence.weekly({DateTime.tuesday}, interval: 2);
    expect(chain(rule, LocalDate(2026, 12, 1), 3), [
      '2026-12-15',
      '2026-12-29',
      '2027-01-12',
    ]);
  });

  test('monthly by date', () {
    expect(chain(Recurrence.monthlyByDate(15), LocalDate(2026, 11, 15), 3), [
      '2026-12-15',
      '2027-01-15',
      '2027-02-15',
    ]);
  });

  test('monthly on the 31st skips months without one', () {
    expect(chain(Recurrence.monthlyByDate(31), LocalDate(2027, 1, 31), 3), [
      '2027-03-31',
      '2027-05-31',
      '2027-07-31',
    ]);
  });

  test('monthly by weekday: the second Tuesday', () {
    final rule = Recurrence.monthlyByWeekday(2, DateTime.tuesday);
    expect(rule, 'RRULE:FREQ=MONTHLY;BYDAY=2TU');
    expect(chain(rule, LocalDate(2026, 12, 8), 3), [
      '2027-01-12',
      '2027-02-09',
      '2027-03-09',
    ]);
  });

  test('monthly by weekday: the last Friday', () {
    final rule = Recurrence.monthlyByWeekday(-1, DateTime.friday);
    expect(chain(rule, LocalDate(2026, 12, 25), 3), [
      '2027-01-29',
      '2027-02-26',
      '2027-03-26',
    ]);
  });

  test('yearly', () {
    expect(chain(Recurrence.yearly(), LocalDate(2026, 12, 4), 2), [
      '2027-12-04',
      '2028-12-04',
    ]);
  });

  test('a COUNT limit ends the series after that many tasks', () {
    // Three occurrences in all: this one and two more.
    const rule = 'RRULE:FREQ=DAILY;COUNT=3';
    final first = Recurrence.next(rule, LocalDate(2026, 12, 4))!;
    expect(first.rule, 'RRULE:FREQ=DAILY;COUNT=2');
    expect(chain(rule, LocalDate(2026, 12, 4), 10), ['2026-12-05', '2026-12-06']);
    expect(Recurrence.next('RRULE:FREQ=DAILY;COUNT=1', LocalDate(2026, 12, 4)), isNull);
  });

  test('an UNTIL date ends the series', () {
    const rule = 'RRULE:FREQ=WEEKLY;UNTIL=20261220T000000Z';
    expect(chain(rule, LocalDate(2026, 12, 4), 10), ['2026-12-11', '2026-12-18']);
  });

  test('a rule without the RRULE: prefix works too', () {
    expect(Recurrence.next('FREQ=DAILY', LocalDate(2026, 12, 4))?.date,
        LocalDate(2026, 12, 5));
  });

  test('a rule that cannot be read has no next date', () {
    expect(Recurrence.isValid('RRULE:FREQ=SOMETIMES'), isFalse);
    expect(Recurrence.next('RRULE:FREQ=SOMETIMES', LocalDate(2026, 12, 4)), isNull);
    expect(Recurrence.next('', LocalDate(2026, 12, 4)), isNull);
    expect(Recurrence.isValid(Recurrence.daily()), isTrue);
  });

  test('builders refuse impossible choices', () {
    expect(() => Recurrence.weekly({}), throwsArgumentError);
    expect(() => Recurrence.weekly({8}), throwsArgumentError);
    expect(() => Recurrence.monthlyByDate(32), throwsArgumentError);
    expect(() => Recurrence.monthlyByWeekday(5, 1), throwsArgumentError);
    expect(() => Recurrence.daily(interval: 0), throwsArgumentError);
  });
}
