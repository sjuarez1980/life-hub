import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/family/domain/family_hub.dart';
import 'package:life_hub/features/family/widgets/family_hub_card.dart';

import '../../helpers/calendar_fixtures.dart';

void main() {
  final today = LocalDate(2027, 2, 10);

  group('upcoming birthdays', () {
    test('the next 60 days, soonest first, with the age they turn', () {
      final found = upcomingBirthdays([
        testMember(
          id: 'person000000001',
          name: 'Corbin',
          birthday: LocalDate(2016, 3, 9),
          showAge: true,
        ),
        testMember(id: 'person000000002', name: 'Avery', birthday: LocalDate(2019, 2, 10)),
        testMember(id: 'person000000003', name: 'Mom', birthday: LocalDate(1988, 4, 11)),
        testMember(id: 'person000000004', name: 'Dad', birthday: LocalDate(1987, 2, 9)),
        testMember(id: 'person000000005', name: 'Baby'),
      ], today);
      expect(
        [for (final b in found) (b.member.name, b.date, b.turns)],
        [('Avery', today, null), ('Corbin', LocalDate(2027, 3, 9), 11)],
      );
    });

    test('the 60th day counts; the 61st does not', () {
      final last = today.addDays(familyLookAheadDays - 1);
      final next = today.addDays(familyLookAheadDays);
      List<String> names(LocalDate birthday) => [
        for (final b in upcomingBirthdays([testMember(birthday: birthday)], today)) b.member.name,
      ];
      expect(names(LocalDate(2010, last.month, last.day)), ['Corbin']);
      expect(names(LocalDate(2010, next.month, next.day)), isEmpty);
    });

    test('a February 29 birthday is on March 1 in other years and Feb 29 in leap years', () {
      final leapling = testMember(birthday: LocalDate(2016, 2, 29), showAge: true);
      final in2027 = upcomingBirthdays([leapling], today).single;
      expect((in2027.date, in2027.turns), (LocalDate(2027, 3, 1), 11));
      final in2028 = upcomingBirthdays([leapling], LocalDate(2028, 2, 1)).single;
      expect((in2028.date, in2028.turns), (LocalDate(2028, 2, 29), 12));
    });

    test('a birthday that already passed this year looks to next year', () {
      final found = upcomingBirthdays([
        testMember(birthday: LocalDate(2016, 1, 5)),
      ], LocalDate(2026, 12, 1));
      expect(found.single.date, LocalDate(2027, 1, 5));
    });
  });

  test('labels: days away and short ages', () {
    expect(daysAwayLabel(today, today), 'Today');
    expect(daysAwayLabel(today.addDays(1), today), 'Tomorrow');
    expect(daysAwayLabel(today.addDays(12), today), 'In 12 days');
    expect(
      [
        for (final a in [0, 1, 9]) shortAgeLabel(a),
      ],
      ['Under 1', '1 yr', '9 yrs'],
    );
  });

  group('important dates', () {
    Occurrence occurrence(EventRecord e) =>
        OccurrenceService(displayZone: 'America/Denver')
            .expand(from: today, to: today, events: [e])
            .single;

    test('all-day events in a School category or with the School type', () {
      final noSchool = occurrence(testEvent(title: 'No school', start: today, allDay: true));
      expect(isImportantDate(noSchool, PlannerCategory.school), isTrue);
      expect(isImportantDate(noSchool, PlannerCategory.family), isFalse);
      final typed = occurrence(
        testEvent(
          title: 'Picture day',
          start: today,
          allDay: true,
        ).copyWith(eventType: const Value(EventType.school)),
      );
      expect(isImportantDate(typed, null), isTrue);
      final timed = occurrence(testEvent(title: 'Conference', start: today, startTime: '15:00'));
      expect(isImportantDate(timed, PlannerCategory.school), isFalse);
    });
  });

  group('current activities', () {
    ActivityRecord season(
      String name,
      LocalDate start,
      LocalDate end, {
      String person = 'person000000001',
    }) => ActivityRecord(
      id: 'act${name.padRight(12, 'x').substring(0, 12).toLowerCase()}',
      owner: 'user00000000001',
      deleted: false,
      clientUpdated: DateTime.utc(2027),
      syncState: SyncState.synced,
      personId: person,
      name: name,
      seasonStart: start,
      seasonEnd: end,
      schedule: const [],
      reminderMinutes: const [],
    );

    test('profile activities, then seasons under way, each once', () {
      final member = testMember().copyWith(activities: ['BJJ', 'Baseball']);
      final names = currentActivities(member, [
        season('Baseball', LocalDate(2027, 2, 1), LocalDate(2027, 5, 31)),
        season('Swim', LocalDate(2027, 2, 10), LocalDate(2027, 2, 10)),
        season('Soccer', LocalDate(2026, 9, 1), LocalDate(2026, 11, 30)),
        season('Piano', LocalDate(2027, 1, 1), LocalDate(2027, 6, 1), person: 'person000000002'),
      ], today);
      expect(names, ['BJJ', 'Baseball', 'Swim']);
    });
  });

  group('Family Hub card details', () {
    final corbin = testMember(birthday: LocalDate(2016, 3, 9), showAge: true).copyWith(
      nickname: const Value('Boob'),
      grade: const Value('4th Grade'),
      school: const Value('Pine'),
    );

    test('only the chosen details, in order', () {
      expect(hubFacts(corbin, LocalDate(2026, 12, 1), {DashboardField.age, DashboardField.grade}), [
        '10 yrs',
        '4th Grade',
      ]);
      expect(hubFacts(corbin, LocalDate(2026, 12, 1), {DashboardField.school}), ['Pine']);
      expect(hubFacts(corbin, LocalDate(2026, 12, 1), const {}), isEmpty);
    });

    test('the age needs Show age on the profile', () {
      expect(
        hubFacts(corbin.copyWith(showAge: false), LocalDate(2026, 12, 1), {DashboardField.age}),
        isEmpty,
      );
    });

    test('the nickname goes in brackets when chosen', () {
      expect(hubName(corbin, {DashboardField.nickname}), 'Corbin (Boob)');
      expect(hubName(corbin, const {}), 'Corbin');
    });
  });
}
