import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/maintenance_fixtures.dart';

void main() {
  const zone = 'America/Denver';
  late tz.Location denver;
  setUpAll(() => denver = TimeZones.location(zone));

  String at(PlannedReminder r) =>
      tz.TZDateTime.from(r.at, denver).toIso8601String().substring(0, 16);

  test('one reminder at 9 AM on the next due day, not for later scheduled days', () {
    final now = tz.TZDateTime(denver, 2026, 12, 6, 8);
    final filter = item('Filter', next: LocalDate(2026, 12, 8), count: 1, unit: IntervalUnit.days);
    final plan = ReminderPlanner(const PlannerSettings(timeZone: zone))
        .plan(tasks: const [], events: const [], maintenance: [filter, item('Radon')], now: now);
    final r = plan.single;
    expect(at(r), '2026-12-08T09:00');
    expect(
      (r.kind, r.title, r.sourceId, r.body),
      (ReminderKind.maintenance, 'Filter', filter.id, 'Due Tue'),
    );
  });

  test('due today before 9 AM reminds at 9; after 9 there is nothing left to ring', () {
    final filter = item('Filter', next: LocalDate(2026, 12, 6));
    final planner = ReminderPlanner(const PlannerSettings(timeZone: zone));
    final early = planner.plan(
      tasks: const [],
      events: const [],
      maintenance: [filter],
      now: tz.TZDateTime(denver, 2026, 12, 6, 7),
    );
    expect(early.single.body, 'Due today');
    final late = planner.plan(
      tasks: const [],
      events: const [],
      maintenance: [filter],
      now: tz.TZDateTime(denver, 2026, 12, 6, 10),
    );
    expect(late, isEmpty);
  });

  test('can be turned off in the settings', () {
    final settings = PlannerSettings(
      timeZone: zone,
      notifications: const NotificationPrefs().withKind(ReminderKind.maintenance, false),
    );
    final plan = ReminderPlanner(settings).plan(
      tasks: const [],
      events: const [],
      maintenance: [item('Filter', next: LocalDate(2026, 12, 8))],
      now: tz.TZDateTime(denver, 2026, 12, 6, 8),
    );
    expect(plan, isEmpty);
  });

  test('overdue maintenance: due before today, most overdue first', () {
    final planner = ReminderPlanner(const PlannerSettings(timeZone: zone));
    final overdue = planner.overdueMaintenance([
      item('Today', next: LocalDate(2026, 12, 6)),
      item('Filter', next: LocalDate(2026, 12, 1)),
      item('Smoke test', next: LocalDate(2026, 10, 1)),
      item('Gone', next: LocalDate(2026, 1, 1), deleted: true),
      item('Radon'),
    ], tz.TZDateTime(denver, 2026, 12, 6, 23, 30));
    expect([for (final i in overdue) i.name], ['Smoke test', 'Filter']);
  });
}
