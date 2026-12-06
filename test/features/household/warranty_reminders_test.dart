import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/routine_fixtures.dart';

void main() {
  const zone = 'America/Denver';
  late tz.Location denver;
  setUpAll(() => denver = TimeZones.location(zone));

  const on = PlannerSettings(timeZone: zone, showInventory: true);

  String at(PlannedReminder r) =>
      tz.TZDateTime.from(r.at, denver).toIso8601String().substring(0, 16);

  test('one reminder at 9 AM, 30 days before the warranty ends', () {
    final now = tz.TZDateTime(denver, 2026, 12, 6, 8);
    final washer = owned('Washer', warrantyEnd: LocalDate(2027, 1, 7));
    final plan = ReminderPlanner(on).plan(
      tasks: const [],
      events: const [],
      inventory: [
        washer,
        owned('Blender'),
        owned('Old', warrantyEnd: LocalDate(2027, 1, 7), deleted: true),
      ],
      now: now,
    );
    final r = plan.single;
    expect(at(r), '2026-12-08T09:00');
    expect(
      (r.kind, r.title, r.sourceId, r.body),
      (ReminderKind.warranty, 'Washer', washer.id, 'Warranty ends in 30 days, on Jan 7'),
    );
  });

  test('nothing while the inventory is off, or warranty reminders are off', () {
    final now = tz.TZDateTime(denver, 2026, 12, 6, 8);
    final items = [owned('Washer', warrantyEnd: LocalDate(2027, 1, 7))];
    final off = ReminderPlanner(const PlannerSettings(timeZone: zone));
    expect(off.plan(tasks: const [], events: const [], inventory: items, now: now), isEmpty);
    final muted = ReminderPlanner(
      PlannerSettings(
        timeZone: zone,
        showInventory: true,
        notifications: const NotificationPrefs().withKind(ReminderKind.warranty, false),
      ),
    );
    expect(muted.plan(tasks: const [], events: const [], inventory: items, now: now), isEmpty);
  });

  test('the reminder center lists warranties ending in 30 days, only when on', () {
    final now = tz.TZDateTime(denver, 2026, 12, 6, 23);
    final items = [
      owned('TV', warrantyEnd: LocalDate(2027, 1, 5)),
      owned('Fridge', warrantyEnd: LocalDate(2027, 1, 1)),
      owned('Drill', warrantyEnd: LocalDate(2026, 12, 5)),
      owned('Oven', warrantyEnd: LocalDate(2027, 1, 6)),
    ];
    expect(ReminderPlanner(on).warrantiesEnding(items, now).map((i) => i.name), ['Fridge', 'TV']);
    expect(
      ReminderPlanner(const PlannerSettings(timeZone: zone)).warrantiesEnding(items, now),
      isEmpty,
    );
  });
}
