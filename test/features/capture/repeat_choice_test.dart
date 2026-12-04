import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/event_series.dart';
import 'package:life_hub/features/capture/domain/repeat_choice.dart';

void main() {
  // Thursday 10 December 2026: the 2nd Thursday of the month.
  final start = LocalDate(2026, 12, 10);

  test('each simple option writes its RRULE', () {
    expect(RepeatChoice.never.toRule(start), isNull);
    expect(
      const RepeatChoice(kind: RepeatKind.daily).toRule(start),
      'RRULE:FREQ=DAILY',
    );
    expect(
      const RepeatChoice(kind: RepeatKind.weekdays).toRule(start),
      'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR',
    );
    expect(
      const RepeatChoice(kind: RepeatKind.weekly).toRule(start),
      'RRULE:FREQ=WEEKLY;BYDAY=TH',
      reason: 'no days chosen means the start weekday',
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.weekly,
        weekdays: {5, 1, 3},
      ).toRule(start),
      'RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR',
    );
    expect(
      const RepeatChoice(kind: RepeatKind.monthly).toRule(start),
      'RRULE:FREQ=MONTHLY;BYMONTHDAY=10',
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.monthly,
        monthlyByWeekday: true,
      ).toRule(start),
      'RRULE:FREQ=MONTHLY;BYDAY=2TH',
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.monthly,
        monthlyByWeekday: true,
      ).toRule(LocalDate(2026, 12, 31)),
      'RRULE:FREQ=MONTHLY;BYDAY=-1TH',
    );
    expect(
      const RepeatChoice(kind: RepeatKind.yearly).toRule(start),
      'RRULE:FREQ=YEARLY',
    );
  });

  test('custom: interval, weekdays and how it ends', () {
    expect(
      const RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.week,
        interval: 2,
        weekdays: {2, 4},
        end: RepeatEnd.afterCount,
        count: 6,
      ).toRule(start),
      'RRULE:FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH;COUNT=6',
    );
    expect(
      RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.day,
        interval: 3,
        end: RepeatEnd.onDate,
        until: LocalDate(2027, 1, 31),
      ).toRule(start),
      'RRULE:FREQ=DAILY;INTERVAL=3;UNTIL=20270131T000000Z',
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.month,
      ).toRule(start),
      'RRULE:FREQ=MONTHLY;BYMONTHDAY=10',
    );
  });

  test('every rule it writes is readable and lands on the start date', () {
    final choices = [
      const RepeatChoice(kind: RepeatKind.daily),
      const RepeatChoice(kind: RepeatKind.weekdays),
      const RepeatChoice(kind: RepeatKind.weekly, weekdays: {4, 6}),
      const RepeatChoice(kind: RepeatKind.monthly),
      const RepeatChoice(kind: RepeatKind.monthly, monthlyByWeekday: true),
      const RepeatChoice(kind: RepeatKind.yearly),
      const RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.year,
        interval: 2,
      ),
    ];
    for (final choice in choices) {
      final rule = choice.toRule(start)!;
      expect(EventSeries.parse(rule), isNotNull, reason: rule);
      expect(EventSeries.occursOn(rule, start, start), isTrue, reason: rule);
    }
  });

  test('reading a rule back gives the same choice', () {
    final choices = [
      RepeatChoice.never,
      const RepeatChoice(kind: RepeatKind.daily),
      const RepeatChoice(kind: RepeatKind.weekdays),
      const RepeatChoice(kind: RepeatKind.weekly, weekdays: {1, 3}),
      const RepeatChoice(kind: RepeatKind.monthly),
      const RepeatChoice(kind: RepeatKind.monthly, monthlyByWeekday: true),
      const RepeatChoice(kind: RepeatKind.yearly),
      const RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.week,
        interval: 2,
        weekdays: {2},
        end: RepeatEnd.afterCount,
        count: 4,
      ),
      RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.day,
        end: RepeatEnd.onDate,
        until: LocalDate(2027, 3, 1),
      ),
    ];
    for (final choice in choices) {
      final rule = choice.toRule(start);
      expect(RepeatChoice.fromRule(rule, start), choice, reason: '$rule');
    }
  });

  test('rules from elsewhere: no prefix, oddities and nonsense', () {
    expect(RepeatChoice.fromRule('FREQ=DAILY', start).kind, RepeatKind.daily);
    expect(
      RepeatChoice.fromRule('RRULE:FREQ=DAILY;COUNT=5', start).kind,
      RepeatKind.custom,
    );
    expect(
      RepeatChoice.fromRule('RRULE:FREQ=HOURLY', start),
      RepeatChoice.never,
    );
    expect(RepeatChoice.fromRule('garbage', start), RepeatChoice.never);
    expect(RepeatChoice.fromRule('', start), RepeatChoice.never);
  });

  test('descriptions and problems', () {
    expect(
      const RepeatChoice(
        kind: RepeatKind.weekly,
        weekdays: {1, 3},
      ).describe(start),
      'Weekly on Mon, Wed',
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.monthly,
        monthlyByWeekday: true,
      ).describe(start),
      'Monthly on the 2nd Thu',
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.custom,
        unit: RepeatUnit.day,
        interval: 2,
        end: RepeatEnd.afterCount,
        count: 3,
      ).describe(start),
      'Every 2 days, 3 times',
    );
    expect(
      const RepeatChoice(kind: RepeatKind.custom, interval: 0).problem(start),
      isNotNull,
    );
    expect(
      const RepeatChoice(
        kind: RepeatKind.custom,
        end: RepeatEnd.onDate,
      ).problem(start),
      'Choose an end date.',
    );
    expect(
      RepeatChoice(
        kind: RepeatKind.custom,
        end: RepeatEnd.onDate,
        until: LocalDate(2026, 1, 1),
      ).problem(start),
      'The end date is before the start.',
    );
    expect(const RepeatChoice(kind: RepeatKind.daily).problem(start), isNull);
  });
}
