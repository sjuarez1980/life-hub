import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';

import '../../helpers/maintenance_fixtures.dart';

void main() {
  final today = LocalDate(2026, 12, 6);

  group('next due', () {
    test('days, weeks, months and years from the completion day', () {
      final done = LocalDate(2026, 12, 6);
      expect(nextDueAfter(done, 10, IntervalUnit.days), LocalDate(2026, 12, 16));
      expect(nextDueAfter(done, 2, IntervalUnit.weeks), LocalDate(2026, 12, 20));
      expect(nextDueAfter(done, 3, IntervalUnit.months), LocalDate(2027, 3, 6));
      expect(nextDueAfter(done, 1, IntervalUnit.years), LocalDate(2027, 12, 6));
      expect(nextDueAfter(done, 26, IntervalUnit.months), LocalDate(2029, 2, 6));
    });

    test('month ends: Jan 31 plus a month is the last day of February', () {
      expect(nextDueAfter(LocalDate(2027, 1, 31), 1, IntervalUnit.months), LocalDate(2027, 2, 28));
      expect(nextDueAfter(LocalDate(2028, 1, 31), 1, IntervalUnit.months), LocalDate(2028, 2, 29));
      expect(nextDueAfter(LocalDate(2027, 8, 31), 1, IntervalUnit.months), LocalDate(2027, 9, 30));
      expect(nextDueAfter(LocalDate(2028, 2, 29), 1, IntervalUnit.years), LocalDate(2029, 2, 28));
      expect(nextDueAfter(LocalDate(2028, 2, 29), 4, IntervalUnit.years), LocalDate(2032, 2, 29));
    });

    test('across a year end and a leap day in days', () {
      expect(nextDueAfter(LocalDate(2027, 12, 25), 7, IntervalUnit.days), LocalDate(2028, 1, 1));
      expect(nextDueAfter(LocalDate(2028, 2, 28), 1, IntervalUnit.days), LocalDate(2028, 2, 29));
    });

    test('an interval below 1 counts as 1', () {
      expect(nextDueAfter(today, 0, IntervalUnit.weeks), LocalDate(2026, 12, 13));
    });

    test('interval labels', () {
      expect(intervalLabel(1, IntervalUnit.months), 'Every month');
      expect(intervalLabel(3, IntervalUnit.months), 'Every 3 months');
      expect(intervalLabel(2, IntervalUnit.weeks), 'Every 2 weeks');
      expect(intervalLabel(1, IntervalUnit.years), 'Every year');
    });
  });

  group('overdue', () {
    test('once the due day has passed; due soon from today to 30 days', () {
      MaintenanceStatus at(LocalDate? next) => maintenanceStatus(item('x', next: next), today);
      expect(at(today.addDays(-1)), MaintenanceStatus.overdue);
      expect(at(today), MaintenanceStatus.dueSoon);
      expect(at(today.addDays(dueSoonDays)), MaintenanceStatus.dueSoon);
      expect(at(today.addDays(dueSoonDays + 1)), MaintenanceStatus.later);
      expect(at(null), MaintenanceStatus.unscheduled);
      expect(isOverdue(item('x', next: today), today), isFalse);
      expect(isOverdue(item('x', next: LocalDate(2025, 1, 1)), today), isTrue);
    });

    test('due labels', () {
      String label(LocalDate? next) => dueLabel(item('x', next: next), today);
      expect(label(today.addDays(-1)), '1 day overdue');
      expect(label(today.addDays(-12)), '12 days overdue');
      expect(label(today), 'Due today');
      expect(label(today.addDays(1)), 'Due tomorrow');
      expect(label(today.addDays(5)), 'Due in 5 days');
      expect(label(LocalDate(2026, 12, 25)), 'Due Dec 25');
      expect(label(LocalDate(2027, 3, 1)), 'Due Mar 1, 2027');
      expect(label(null), 'No due date');
    });

    test('grouped overdue first, each by due day then name; empty groups left out', () {
      final groups = groupMaintenance([
        item('Gutters', next: LocalDate(2027, 5, 1)),
        item('Filter', next: today.addDays(-3)),
        item('Smoke test', next: today.addDays(-10)),
        item('Radon'),
        item('Blowout', next: today.addDays(4)),
        item('Gone', next: today, deleted: true),
      ], today);
      expect(
        [
          for (final (s, list) in groups) '${s.name}: ${[for (final i in list) i.name].join(', ')}',
        ],
        ['overdue: Smoke test, Filter', 'dueSoon: Blowout', 'later: Gutters', 'unscheduled: Radon'],
      );
    });
  });

  group('due days on the calendar', () {
    test('the next due day, then one every interval', () {
      final filter = item('Filter', next: LocalDate(2026, 12, 20), count: 1);
      expect(
        dueDatesBetween(filter, LocalDate(2026, 12, 1), LocalDate(2027, 3, 31), today: today),
        [
          LocalDate(2026, 12, 20),
          LocalDate(2027, 1, 20),
          LocalDate(2027, 2, 20),
          LocalDate(2027, 3, 20),
        ],
      );
    });

    test('a month-end item stays on the last day of each month', () {
      final i = item('Bills', next: LocalDate(2027, 1, 31));
      expect(dueDatesBetween(i, LocalDate(2027, 1, 1), LocalDate(2027, 4, 30), today: today), [
        LocalDate(2027, 1, 31),
        LocalDate(2027, 2, 28),
        LocalDate(2027, 3, 31),
        LocalDate(2027, 4, 30),
      ]);
    });

    test('an overdue item shows on its due day, and later days count from today', () {
      final i = item('Filter', next: LocalDate(2026, 11, 1), count: 1);
      expect(dueDatesBetween(i, LocalDate(2026, 11, 1), LocalDate(2027, 2, 28), today: today), [
        LocalDate(2026, 11, 1),
        LocalDate(2027, 1, 6),
        LocalDate(2027, 2, 6),
      ]);
    });

    test('a far-off range skips ahead without missing a day', () {
      final weekly = item('Plants', next: LocalDate(2026, 12, 7), unit: IntervalUnit.weeks);
      final from = LocalDate(2040, 6, 1);
      final days = dueDatesBetween(weekly, from, LocalDate(2040, 6, 30), today: today);
      expect(days, hasLength(4));
      for (final d in days) {
        expect(daysBetween(LocalDate(2026, 12, 7), d) % 7, 0);
      }
      final yearly = item(
        'Radon',
        next: LocalDate(2027, 3, 15),
        count: 2,
        unit: IntervalUnit.years,
      );
      expect(
        dueDatesBetween(yearly, LocalDate(2035, 1, 1), LocalDate(2035, 12, 31), today: today),
        [LocalDate(2035, 3, 15)],
      );
    });

    test('nothing without a due day, deleted, or outside the range', () {
      expect(dueDatesBetween(item('x'), today, today.addDays(400), today: today), isEmpty);
      expect(
        dueDatesBetween(item('x', next: today, deleted: true), today, today, today: today),
        isEmpty,
      );
      expect(
        dueDatesBetween(
          item('x', next: LocalDate(2027, 6, 1), unit: IntervalUnit.years),
          today,
          LocalDate(2027, 5, 31),
          today: today,
        ),
        isEmpty,
      );
    });

    test('they are calendar occurrences that open the item, never stored events', () {
      final filter = item('Filter', next: LocalDate(2026, 12, 20));
      final all = OccurrenceService().expand(
        from: LocalDate(2026, 12, 1),
        to: LocalDate(2027, 1, 31),
        maintenance: [filter],
        today: today,
      );
      expect(
        [for (final o in all) (o.kind, o.firstDay, o.title, o.allDay, o.sourceId)],
        [
          (OccurrenceKind.maintenance, LocalDate(2026, 12, 20), 'Filter', true, filter.id),
          (OccurrenceKind.maintenance, LocalDate(2027, 1, 20), 'Filter', true, filter.id),
        ],
      );
      expect(all.first.maintenance, filter);
    });
  });

  test('total cost adds the recorded costs and skips deleted entries', () {
    MaintenanceLogRecord log(String id, int? cents, {bool deleted = false}) => MaintenanceLogRecord(
      id: id.padRight(15, 'x'),
      owner: 'user00000000001',
      deleted: deleted,
      clientUpdated: DateTime.utc(2026, 12, 6),
      syncState: SyncState.synced,
      itemId: 'itemxxxxxxxxxxx',
      date: today,
      costCents: cents,
    );
    expect(
      totalCost([log('a', 2499), log('b', null), log('c', 1001), log('d', 500, deleted: true)]),
      3500,
    );
  });

  group('starter checklist', () {
    test('keys are unique and every entry has a name and an interval', () {
      expect(starterTasks.map((s) => s.key).toSet(), hasLength(starterTasks.length));
      for (final s in starterTasks) {
        expect(s.name, isNotEmpty);
        expect(s.count, greaterThan(0));
      }
      expect(
        starterTasks.map((s) => s.key),
        containsAll([
          'furnace_filter',
          'sprinkler_blowout',
          'gutters',
          'smoke_co_test',
          'water_heater_flush',
        ]),
      );
    });

    test('seasonal entries start in their month; the rest are due today', () {
      final blowout = starterTasks.firstWhere((s) => s.key == 'sprinkler_blowout');
      expect(blowout.firstDue(LocalDate(2026, 8, 15)), LocalDate(2026, 10, 1));
      // Once October has started, next October.
      expect(blowout.firstDue(LocalDate(2026, 10, 2)), LocalDate(2027, 10, 1));
      expect(blowout.firstDue(today), LocalDate(2027, 10, 1));
      final filter = starterTasks.firstWhere((s) => s.key == 'furnace_filter');
      expect(filter.firstDue(today), today);
    });
  });
}
