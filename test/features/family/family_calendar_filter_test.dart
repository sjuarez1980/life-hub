import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';

import '../../helpers/calendar_fixtures.dart';

void main() {
  final day = LocalDate(2027, 3, 6);
  const corbin = 'person000000001';
  const avery = 'person000000002';

  // Categories by id, as the user's category colors map them.
  const categories = {
    'catschool000001': PlannerCategory.school,
    'catsports000001': PlannerCategory.sports,
    'catfamily000001': PlannerCategory.family,
    'catwork00000001': PlannerCategory.work,
  };

  EventRecord event(String id, String title, {String? person, EventType? type, String? category}) =>
      testEvent(
        id: id,
        title: title,
        start: day,
        allDay: true,
      ).copyWith(personId: Value(person), eventType: Value(type), category: Value(category));

  late List<Occurrence> all;

  setUp(() {
    all = OccurrenceService(displayZone: 'America/Denver').expand(
      from: day,
      to: day,
      events: [
        event('event0000000001', 'Baseball game', person: corbin, type: EventType.game),
        event('event0000000002', 'Dentist', person: avery, type: EventType.appointment),
        event('event0000000003', 'Science fair', person: avery, category: 'catschool000001'),
        event('event0000000004', 'Soccer', person: corbin, category: 'catsports000001'),
        event('event0000000005', 'Beach day', type: EventType.trip, category: 'catfamily000001'),
        event('event0000000006', 'Board meeting', category: 'catwork00000001'),
        event('event0000000007', 'Recital', person: avery, type: EventType.performance),
      ],
      tasks: [
        testTask(
          id: 'task00000000001',
          title: 'Buy cleats',
          due: day,
        ).copyWith(personId: const Value(corbin)),
        testTask(id: 'task00000000002', title: 'Pay rent', due: day),
      ],
      birthdays: [testMember(id: corbin, birthday: LocalDate(2016, 3, 6))],
    );
  });

  List<String> titles(FamilyCalendarFilters filters) => [
    for (final o in filters.apply(
      all,
      (o) => switch (o.kind) {
        OccurrenceKind.birthday => PlannerCategory.family,
        _ => categories[o.category],
      },
    ))
      o.title,
  ]..sort();

  test('shows only family items: for someone, birthdays, or the Family category', () {
    expect(titles(const FamilyCalendarFilters()), [
      'Baseball game',
      'Beach day',
      'Buy cleats',
      "Corbin's birthday",
      'Dentist',
      'Recital',
      'Science fair',
      'Soccer',
    ]);
  });

  test('a person chip shows only their things, birthday included', () {
    expect(titles(const FamilyCalendarFilters(people: {corbin})), [
      'Baseball game',
      'Buy cleats',
      "Corbin's birthday",
      'Soccer',
    ]);
    expect(titles(const FamilyCalendarFilters(people: {corbin, avery})), hasLength(7));
  });

  test('type chips match the event type, or the category when there is none', () {
    expect(titles(const FamilyCalendarFilters(kinds: {FamilyEventKind.practicesAndGames})), [
      'Baseball game',
      'Soccer',
    ]);
    expect(titles(const FamilyCalendarFilters(kinds: {FamilyEventKind.school})), ['Science fair']);
    expect(titles(const FamilyCalendarFilters(kinds: {FamilyEventKind.appointments})), ['Dentist']);
    expect(titles(const FamilyCalendarFilters(kinds: {FamilyEventKind.performances})), ['Recital']);
    expect(titles(const FamilyCalendarFilters(kinds: {FamilyEventKind.birthdays})), [
      "Corbin's birthday",
    ]);
    expect(titles(const FamilyCalendarFilters(kinds: {FamilyEventKind.trips})), ['Beach day']);
  });

  test('people and types together must both match', () {
    expect(
      titles(
        const FamilyCalendarFilters(
          people: {avery},
          kinds: {FamilyEventKind.appointments, FamilyEventKind.school},
        ),
      ),
      ['Dentist', 'Science fair'],
    );
    expect(
      titles(const FamilyCalendarFilters(people: {corbin}, kinds: {FamilyEventKind.trips})),
      isEmpty,
    );
  });

  test('chips toggle on and off', () {
    var f = const FamilyCalendarFilters();
    f = f.toggledPerson(corbin).toggledKind(FamilyEventKind.trips);
    expect(f.people, {corbin});
    expect(f.kinds, {FamilyEventKind.trips});
    f = f.toggledPerson(corbin).toggledKind(FamilyEventKind.trips);
    expect(f.isEmpty, isTrue);
  });
}
