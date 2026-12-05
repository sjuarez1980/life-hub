import 'package:drift/drift.dart' show Value;
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';

import 'calendar_fixtures.dart';

/// A December 2026 with something on most kinds of day, for month grid
/// tests and snapshots: a busy day (5 items on the 4th), a multi-day event,
/// a done task, a repeating event, holidays and an item outside the month.
abstract final class MonthFixtures {
  static final month = LocalDate(2026, 12, 1);
  static final today = LocalDate(2026, 12, 4);

  static const colors = {
    'catwork00000001': PlannerCategory.work,
    'catfamily000001': PlannerCategory.family,
    'catsports000001': PlannerCategory.sports,
    'catappoint00001': PlannerCategory.appointments,
    'catschool000001': PlannerCategory.school,
  };

  static PlannerCategory? categoryOf(Occurrence o) =>
      o.kind == OccurrenceKind.holiday
      ? PlannerCategory.holidays
      : colors[o.category];

  static EventRecord _event(
    String id,
    String title,
    LocalDate start, {
    String? category,
    LocalDate? end,
    String? startTime,
    String? endTime,
    String? rule,
  }) => testEvent(
    id: id,
    title: title,
    start: start,
    end: end,
    startTime: startTime,
    endTime: endTime,
    allDay: startTime == null,
    rule: rule,
  ).copyWith(category: Value(category));

  static List<Occurrence> occurrences({int weekStart = DateTime.sunday}) {
    final d = LocalDate(2026, 12, 4);
    return OccurrenceService(displayZone: 'America/Denver').expand(
      from: LocalDate(2026, 11, 28),
      to: LocalDate(2027, 1, 3),
      events: [
        _event('eventwork000001', 'Work', d, category: 'catwork00000001'),
        _event(
          'eventbjj0000001',
          'BJJ',
          d,
          category: 'catsports000001',
          startTime: '18:00',
          endTime: '19:00',
        ),
        _event(
          'eventdentist001',
          'Dental',
          d,
          category: 'catappoint00001',
          startTime: '08:30',
          endTime: '09:30',
        ),
        _event(
          'eventbaseball01',
          'Baseball',
          LocalDate(2026, 12, 5),
          category: 'catsports000001',
        ),
        _event(
          'eventcheer00001',
          'Cheer practice',
          LocalDate(2026, 12, 12),
          category: 'catschool000001',
        ),
        _event(
          'eventgriz000001',
          'Griz Game',
          LocalDate(2026, 12, 14),
          category: 'catfamily000001',
        ),
        _event(
          'eventtrip000001',
          'Ski trip',
          LocalDate(2026, 12, 18),
          end: LocalDate(2026, 12, 20),
          category: 'catfamily000001',
        ),
        _event(
          'eventchoir00001',
          'Choir',
          LocalDate(2026, 12, 2),
          rule: 'RRULE:FREQ=WEEKLY;COUNT=5',
        ),
        _event(
          'eventearly00001',
          'Early bird',
          LocalDate(2026, 11, 30),
          category: 'catwork00000001',
        ),
      ],
      tasks: [
        testTask(
          id: 'taskreport00001',
          title: 'Finish Q4 report',
          due: d,
        ).copyWith(category: const Value('catwork00000001')),
        testTask(
          id: 'taskgrocery0001',
          title: 'Grocery pickup',
          due: d,
          status: TaskStatus.completed,
        ),
        testTask(
          id: 'taskcallmom0001',
          title: 'Call Mom',
          due: LocalDate(2026, 12, 9),
        ),
      ],
      holidays: true,
    );
  }
}
