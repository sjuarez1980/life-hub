import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/calendar_fixtures.dart';

void main() {
  final service = OccurrenceService(displayZone: 'America/Denver');

  List<Occurrence> birthdays(LocalDate from, LocalDate to, List<FamilyMemberRecord> members) =>
      service.expand(from: from, to: to, birthdays: members);

  group('birthdays', () {
    test('appear every year on the date, worked out (not stored)', () {
      final corbin = testMember(birthday: LocalDate(2016, 3, 9));
      final all = birthdays(LocalDate(2026, 1, 1), LocalDate(2028, 12, 31), [corbin]);
      expect(
        [for (final o in all) o.occurrenceDate],
        [LocalDate(2026, 3, 9), LocalDate(2027, 3, 9), LocalDate(2028, 3, 9)],
      );
      final o = all.first;
      expect(
        (o.kind, o.sourceId, o.allDay, o.member),
        (OccurrenceKind.birthday, corbin.id, true, corbin),
      );
      expect(o.title, "Corbin's birthday");
    });

    test('say how old they turn when their age is shown', () {
      final corbin = testMember(birthday: LocalDate(2016, 3, 9), showAge: true);
      final o = birthdays(LocalDate(2026, 3, 1), LocalDate(2026, 3, 31), [corbin]).single;
      expect(o.title, 'Corbin turns 10');
    });

    test('February 29: on the day in leap years, March 1 otherwise', () {
      final leap = testMember(name: 'Avery', birthday: LocalDate(2016, 2, 29), showAge: true);
      final all = birthdays(LocalDate(2026, 1, 1), LocalDate(2029, 12, 31), [leap]);
      expect(
        [for (final o in all) o.occurrenceDate],
        [
          LocalDate(2026, 3, 1),
          LocalDate(2027, 3, 1),
          LocalDate(2028, 2, 29),
          LocalDate(2029, 3, 1),
        ],
      );
      expect(
        [for (final o in all) o.title],
        ['Avery turns 10', 'Avery turns 11', 'Avery turns 12', 'Avery turns 13'],
      );
      // A month view of February 2027 has none; March 2027 has it on the 1st.
      expect(birthdays(LocalDate(2027, 2, 1), LocalDate(2027, 2, 28), [leap]), isEmpty);
      expect(
        birthdays(LocalDate(2027, 3, 1), LocalDate(2027, 3, 31), [leap]).single.occurrenceDate,
        LocalDate(2027, 3, 1),
      );
    });

    test('a range across New Year finds the right year', () {
      final ellie = testMember(name: 'Ellie', birthday: LocalDate(2019, 1, 2));
      final o = birthdays(LocalDate(2026, 12, 27), LocalDate(2027, 1, 9), [ellie]).single;
      expect(o.occurrenceDate, LocalDate(2027, 1, 2));
    });

    test('none before they were born, none without a birthday or once deleted', () {
      final baby = testMember(name: 'Baby', birthday: LocalDate(2026, 6, 1), showAge: true);
      final all = birthdays(LocalDate(2025, 1, 1), LocalDate(2027, 12, 31), [
        baby,
        testMember(id: 'person000000002', name: 'No date'),
        testMember(
          id: 'person000000003',
          name: 'Gone',
          birthday: LocalDate(2010, 6, 1),
          deleted: true,
        ),
      ]);
      expect(
        [for (final o in all) (o.occurrenceDate, o.title)],
        [(LocalDate(2026, 6, 1), "Baby's birthday"), (LocalDate(2027, 6, 1), 'Baby turns 1')],
      );
    });

    test('come first among the all-day items of a day', () {
      final corbin = testMember(birthday: LocalDate(2016, 12, 4));
      final all = service.expand(
        from: LocalDate(2026, 12, 4),
        to: LocalDate(2026, 12, 4),
        events: [testEvent(title: 'Bake sale', start: LocalDate(2026, 12, 4))],
        birthdays: [corbin],
      );
      expect([for (final o in all) o.kind], [OccurrenceKind.birthday, OccurrenceKind.event]);
    });
  });

  group('birthday reminders', () {
    const zone = 'America/Denver';
    late tz.Location denver;
    setUpAll(() => denver = TimeZones.location(zone));

    String at(PlannedReminder r) =>
        tz.TZDateTime.from(r.at, denver).toIso8601String().substring(0, 16);

    test('remind the chosen time before 9 AM on the day', () {
      final now = tz.TZDateTime(denver, 2026, 12, 4, 8);
      final plan = ReminderPlanner(const PlannerSettings(timeZone: zone)).plan(
        tasks: const [],
        events: const [],
        members: [
          testMember(birthday: LocalDate(2016, 12, 10), showAge: true, birthdayReminder: 1440),
          testMember(id: 'person000000002', name: 'Avery', birthday: LocalDate(2018, 12, 6)),
        ],
        now: now,
      );
      final r = plan.single;
      expect(at(r), '2026-12-09T09:00');
      expect(
        (r.kind, r.title, r.sourceId),
        (ReminderKind.birthday, 'Corbin turns 10', 'person000000001'),
      );
      expect(r.body, 'Thu, all day');
    });

    test('can be turned off in the settings', () {
      final now = tz.TZDateTime(denver, 2026, 12, 4, 8);
      final settings = PlannerSettings(
        timeZone: zone,
        notifications: const NotificationPrefs().withKind(ReminderKind.birthday, false),
      );
      final plan = ReminderPlanner(settings).plan(
        tasks: const [],
        events: const [],
        members: [testMember(birthday: LocalDate(2016, 12, 10), birthdayReminder: 0)],
        now: now,
      );
      expect(plan, isEmpty);
    });
  });
}
