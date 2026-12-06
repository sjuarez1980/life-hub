import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';

import '../../helpers/routine_fixtures.dart';

void main() {
  // Sunday, December 6, 2026.
  final today = LocalDate(2026, 12, 6);
  LocalDate d(int y, int m, int day) => LocalDate(y, m, day);

  test('the test day is a Sunday', () => expect(today.weekday, 7));

  group('daily', () {
    final r = routine('Dishes');

    test('is due every day until done that day', () {
      expect(isDue(r, today, {}), isTrue);
      expect(isDue(r, today, {today}), isFalse);
      expect(isDue(r, today.addDays(1), {today}), isTrue);
    });
  });

  group('weekly', () {
    final trash = routine('Trash', frequency: RoutineFrequency.weekly, days: [1, 4]);

    test('is due only on its weekdays', () {
      expect(isScheduled(trash, d(2026, 12, 7)), isTrue); // Monday
      expect(isScheduled(trash, d(2026, 12, 8)), isFalse); // Tuesday
      expect(isScheduled(trash, d(2026, 12, 10)), isTrue); // Thursday
      expect(isDue(trash, today, {}), isFalse); // Sunday
    });

    test('each day is its own round', () {
      final monday = d(2026, 12, 7);
      expect(isDue(trash, monday, {monday}), isFalse);
      expect(isDue(trash, d(2026, 12, 10), {monday}), isTrue);
    });

    test('with no days is never due', () {
      final none = routine('None', frequency: RoutineFrequency.weekly);
      expect(isScheduled(none, today), isFalse);
    });
  });

  group('monthly', () {
    final bath = routine('Deep clean', frequency: RoutineFrequency.monthly, dayOfMonth: 15);

    test('is due from its day to the end of the month until done', () {
      expect(isDue(bath, d(2026, 12, 14), {}), isFalse);
      expect(isDue(bath, d(2026, 12, 15), {}), isTrue);
      expect(isDue(bath, d(2026, 12, 31), {}), isTrue);
      expect(isDue(bath, d(2026, 12, 31), {d(2026, 12, 20)}), isFalse);
    });

    test('done early in the month counts for the month', () {
      expect(isDue(bath, d(2026, 12, 20), {d(2026, 12, 2)}), isFalse);
      expect(isDue(bath, d(2027, 1, 15), {d(2026, 12, 20)}), isTrue);
    });

    test('a day past the month end falls on its last day', () {
      final last = routine('Bills', frequency: RoutineFrequency.monthly, dayOfMonth: 31);
      expect(monthlyDueDay(last, 2027, 2), d(2027, 2, 28));
      expect(monthlyDueDay(last, 2028, 2), d(2028, 2, 29));
      expect(monthlyDueDay(last, 2027, 4), d(2027, 4, 30));
      expect(isDue(last, d(2027, 2, 27), {}), isFalse);
      expect(isDue(last, d(2027, 2, 28), {}), isTrue);
    });

    test('with no day set is due from the 1st', () {
      final r = routine('Filters', frequency: RoutineFrequency.monthly);
      expect(monthlyDueDay(r, 2026, 12), d(2026, 12, 1));
    });
  });

  group('seasonal', () {
    test('winter runs from December into the next February', () {
      expect(seasonRangeOf(d(2026, 12, 6)), (start: d(2026, 12, 1), end: d(2027, 2, 28)));
      expect(seasonRangeOf(d(2027, 1, 10)), (start: d(2026, 12, 1), end: d(2027, 2, 28)));
      expect(seasonRangeOf(d(2028, 2, 29)), (start: d(2027, 12, 1), end: d(2028, 2, 29)));
      expect(seasonRangeOf(d(2027, 4, 1)), (start: d(2027, 3, 1), end: d(2027, 5, 31)));
    });

    test('is due only in its seasons, once each', () {
      final gutters = routine(
        'Gutters',
        frequency: RoutineFrequency.seasonal,
        seasons: ['spring', 'fall'],
      );
      expect(isDue(gutters, today, {}), isFalse); // winter
      expect(isDue(gutters, d(2027, 3, 1), {}), isTrue);
      expect(isDue(gutters, d(2027, 5, 31), {d(2027, 3, 20)}), isFalse);
      expect(isDue(gutters, d(2027, 9, 1), {d(2027, 3, 20)}), isTrue);
    });

    test('done in December counts for January of the same winter', () {
      final r = routine('Furnace', frequency: RoutineFrequency.seasonal, seasons: ['winter']);
      expect(isDue(r, d(2027, 1, 20), {d(2026, 12, 6)}), isFalse);
      expect(isDue(r, d(2027, 12, 1), {d(2026, 12, 6)}), isTrue);
    });

    test('with no seasons chosen is every season', () {
      final r = routine('Windows', frequency: RoutineFrequency.seasonal);
      expect(seasonsOf(r), Season.values.toSet());
      expect(isDue(r, today, {}), isTrue);
    });
  });

  group('routines for a day', () {
    final dishes = routine('Dishes');
    final trash = routine('Trash', frequency: RoutineFrequency.weekly, days: [1]);
    final bath = routine('Deep clean', frequency: RoutineFrequency.monthly, dayOfMonth: 1);

    test('lists the due ones and the ones done that day, not others', () {
      final list = routinesForDay(
        [dishes, trash, bath, routine('Gone', deleted: true)],
        [doneOn(dishes, today)],
        today,
      );
      expect(
        [for (final x in list) '${x.routine.name}:${x.done}'],
        ['Dishes:true', 'Deep clean:false'],
      );
    });

    test('a monthly routine done earlier in the month is left out', () {
      final list = routinesForDay([bath], [doneOn(bath, d(2026, 12, 2))], today);
      expect(list, isEmpty);
    });

    test('undone (deleted) completions do not count', () {
      final list = routinesForDay([dishes], [doneOn(dishes, today, deleted: true)], today);
      expect(list.single.done, isFalse);
    });
  });

  group('labels', () {
    test('schedule', () {
      expect(scheduleLabel(routine('a')), 'Every day');
      expect(
        scheduleLabel(routine('a', frequency: RoutineFrequency.weekly, days: [4, 1])),
        'Mon, Thu',
      );
      expect(
        scheduleLabel(
          routine('a', frequency: RoutineFrequency.weekly, days: [1, 2, 3, 4, 5, 6, 7]),
        ),
        'Every day',
      );
      expect(scheduleLabel(routine('a', frequency: RoutineFrequency.weekly)), 'No days chosen');
      expect(
        scheduleLabel(routine('a', frequency: RoutineFrequency.monthly, dayOfMonth: 22)),
        'Monthly on the 22nd',
      );
      expect(
        scheduleLabel(routine('a', frequency: RoutineFrequency.monthly, dayOfMonth: 31)),
        'Monthly on the last day',
      );
      expect(
        scheduleLabel(
          routine('a', frequency: RoutineFrequency.seasonal, seasons: ['fall', 'spring']),
        ),
        'Spring, Fall',
      );
      expect(scheduleLabel(routine('a', frequency: RoutineFrequency.seasonal)), 'Every season');
    });

    test('ordinals', () {
      expect(
        [1, 2, 3, 4, 11, 12, 13, 21, 22, 23, 31].map(ordinal).join(' '),
        '1st 2nd 3rd 4th 11th 12th 13th 21st 22nd 23rd 31st',
      );
    });
  });

  group('history', () {
    test('dots: 30 days, oldest first, done / missed / today / off', () {
      final trash = routine('Trash', frequency: RoutineFrequency.weekly, days: [7]);
      final dots = recentDots(trash, {d(2026, 11, 29)}, today);
      expect(dots.length, 30);
      expect(dots.first.$1, d(2026, 11, 7));
      expect(dots.last, (today, DotState.today));
      expect(dots[dots.length - 8], (d(2026, 11, 29), DotState.done));
      expect(dots[dots.length - 15], (d(2026, 11, 22), DotState.missed));
      expect(dots[dots.length - 2], (d(2026, 12, 5), DotState.off));
    });

    test('dots for monthly routines show only the days done', () {
      final bath = routine('Deep clean', frequency: RoutineFrequency.monthly, dayOfMonth: 1);
      final dots = recentDots(bath, {d(2026, 12, 2)}, today);
      expect(dots.where((x) => x.$2 == DotState.done).length, 1);
      expect(dots.where((x) => x.$2 == DotState.missed || x.$2 == DotState.today), isEmpty);
    });

    test('daily streak: today not done yet does not break it', () {
      final r = routine('Dishes');
      final days = {for (var i = 1; i <= 4; i++) today.addDays(-i)};
      expect(streak(r, days, today), 4);
      expect(streak(r, {...days, today}, today), 5);
      expect(streak(r, {today.addDays(-2), today.addDays(-3)}, today), 0);
      expect(streak(r, {}, today), 0);
    });

    test('weekly streak counts only its days', () {
      final r = routine('Trash', frequency: RoutineFrequency.weekly, days: [1, 4]);
      // Mondays and Thursdays: Nov 23, 26, 30, Dec 3.
      final done = {d(2026, 11, 23), d(2026, 11, 26), d(2026, 11, 30), d(2026, 12, 3)};
      expect(streak(r, done, today), 4);
      expect(streak(r, done.difference({d(2026, 11, 26)}), today), 2);
    });

    test('monthly streak counts months', () {
      final r = routine('Deep clean', frequency: RoutineFrequency.monthly, dayOfMonth: 15);
      final done = {d(2026, 9, 20), d(2026, 10, 15), d(2026, 11, 3)};
      expect(streak(r, done, today), 3);
      expect(streak(r, {...done, d(2026, 12, 1)}, today), 4);
    });

    test('seasonal streak skips the seasons not chosen', () {
      final r = routine(
        'Gutters',
        frequency: RoutineFrequency.seasonal,
        seasons: ['spring', 'fall'],
      );
      final done = {d(2026, 4, 10), d(2026, 10, 1)};
      expect(streak(r, done, today), 2);
    });
  });

  group('warranties', () {
    final items = [
      owned('Dishwasher', warrantyEnd: today.addDays(30)),
      owned('TV', warrantyEnd: today.addDays(31)),
      owned('Fridge', warrantyEnd: today),
      owned('Drill', warrantyEnd: today.addDays(-1)),
      owned('Blender'),
      owned('Mixer', warrantyEnd: today.addDays(3), deleted: true),
      owned('Oven', warrantyEnd: today.addDays(5)),
    ];

    test('ending from today to 30 days ahead, soonest first', () {
      expect(warrantiesEndingSoon(items, today).map((i) => i.name), [
        'Fridge',
        'Oven',
        'Dishwasher',
      ]);
    });

    test('labels', () {
      expect(warrantyLabel(today, today), 'Warranty ends today');
      expect(warrantyLabel(today.addDays(1), today), 'Warranty ends tomorrow');
      expect(warrantyLabel(today.addDays(12), today), 'Warranty ends in 12 days');
      expect(warrantyLabel(today.addDays(-1), today), 'Warranty ended');
    });
  });
}
