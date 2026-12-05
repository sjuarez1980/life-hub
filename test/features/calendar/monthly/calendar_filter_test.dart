import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

import '../../../helpers/calendar_fixtures.dart';

void main() {
  final day = LocalDate(2026, 12, 4);
  final colors = {
    'catwork00000001': PlannerCategory.work,
    'catfamily000001': PlannerCategory.family,
    'catholiday00001': PlannerCategory.holidays,
  };
  final occurrences = OccurrenceService().expand(
    from: day,
    to: day,
    events: [
      testEvent(
        id: 'eventwork000001',
        title: 'Standup',
        start: day,
        allDay: true,
      ).copyWith(category: const Value('catwork00000001')),
      testEvent(
        id: 'eventfamily0001',
        title: 'Recital',
        start: day,
        allDay: true,
      ).copyWith(category: const Value('catfamily000001')),
      testEvent(
        id: 'eventplain00001',
        title: 'Plain',
        start: day,
        allDay: true,
      ),
      testEvent(
        id: 'eventparty00001',
        title: 'Party',
        start: day,
        allDay: true,
      ).copyWith(category: const Value('catholiday00001')),
    ],
    tasks: [
      testTask(
        id: 'taskwork0000001',
        title: 'Report',
        due: day,
      ).copyWith(category: const Value('catwork00000001')),
      testTask(id: 'taskplain000001', title: 'Stamps', due: day),
    ],
    holidays: true,
  );
  // 4 December has no US holiday; add Christmas for the Holidays filter.
  final withHoliday = [
    ...occurrences,
    ...OccurrenceService().expand(
      from: LocalDate(2026, 12, 25),
      to: LocalDate(2026, 12, 25),
      holidays: true,
    ),
  ];

  List<String> titles(Set<CalendarFilter> filters) => CalendarFilter.apply(
    withHoliday,
    filters,
    (o) => categoryOf(o, colors),
  ).map((o) => o.title).toList()..sort();

  test('All (no filter) shows everything', () {
    expect(titles({}), hasLength(withHoliday.length));
  });

  test('a category filter shows its events and tasks', () {
    expect(titles({CalendarFilter.work}), ['Report', 'Standup']);
    expect(titles({CalendarFilter.family}), ['Recital']);
    expect(titles({CalendarFilter.school}), isEmpty);
  });

  test(
    'Tasks shows every dated task; Holidays shows holidays and holiday events',
    () {
      expect(titles({CalendarFilter.tasks}), ['Report', 'Stamps']);
      expect(titles({CalendarFilter.holidays}), ['Christmas Day', 'Party']);
    },
  );

  test('several filters show anything that matches one', () {
    expect(titles({CalendarFilter.family, CalendarFilter.tasks}), [
      'Recital',
      'Report',
      'Stamps',
    ]);
  });

  group('the view controller', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [todayProvider.overrideWithValue(day)],
      );
    });

    tearDown(() => container.dispose());

    CalendarViewController controller() =>
        container.read(calendarViewProvider.notifier);
    CalendarViewState state() => container.read(calendarViewProvider);

    test('starts on today, month view, no filters', () {
      expect(
        (state().focused, state().selected, state().view),
        (day, day, CalendarView.month),
      );
      expect(state().filters, isEmpty);
    });

    test('previous and next step by month, or by week in week view; Today comes back', () {
      controller().step(1);
      expect(state().focused, LocalDate(2027, 1, 4));
      controller().step(-2);
      expect(state().focused, LocalDate(2026, 11, 4));
      controller().setView(CalendarView.week);
      controller().step(1);
      expect(state().focused, LocalDate(2026, 11, 11));
      controller().goToToday();
      expect((state().focused, state().selected), (day, day));
    });

    test('filters toggle, and All clears them', () {
      controller().toggle(CalendarFilter.work);
      controller().toggle(CalendarFilter.tasks);
      expect(state().filters, {CalendarFilter.work, CalendarFilter.tasks});
      controller().toggle(CalendarFilter.work);
      expect(state().filters, {CalendarFilter.tasks});
      controller().showAll();
      expect(state().filters, isEmpty);
    });
  });
}
