import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/daily/domain/day_plan.dart';

import '../../helpers/calendar_fixtures.dart';

final day = LocalDate(2026, 12, 4);

TaskRecord task(
  String id, {
  LocalDate? due,
  String? time,
  TaskStatus status = TaskStatus.notStarted,
  String? category,
  int minutes = 0,
}) => testTask(
  id: id.padRight(15, '0'),
  title: id,
  due: due,
  dueTime: time,
  status: status,
).copyWith(category: Value(category), estimatedMinutes: minutes);

List<Occurrence> expand({
  List<EventRecord> events = const [],
  List<TaskRecord> tasks = const [],
}) =>
    OccurrenceService(displayZone: 'America/Denver')
        .expand(from: day, to: day, events: events, tasks: tasks);

EventRecord event(String id, String start, String end, {LocalDate? on}) =>
    testEvent(
      id: id.padRight(15, '0'),
      title: id,
      start: on ?? day,
      startTime: start,
      endTime: end,
      allDay: false,
    );

void main() {
  group('completion snapshot', () {
    test('counts each task once across due and focus', () {
      final a = task('a', due: day, status: TaskStatus.completed);
      final b = task('b', due: day);
      final c = task('c', due: day.addDays(-2)); // overdue, on focus
      expect(daySnapshot(due: [a, b], focus: [a, c]), (done: 1, total: 3));
    });

    test('archived tasks do not count; nothing to do reads plainly', () {
      final a = task('a', due: day, status: TaskStatus.archived);
      final s = daySnapshot(due: [a], focus: const []);
      expect(s, (done: 0, total: 0));
      expect(daySnapshotText(s), 'Nothing to do yet.');
    });

    test('reads "x of y tasks done"', () {
      expect(daySnapshotText((done: 2, total: 5)), '2 of 5 tasks done');
      expect(daySnapshotText((done: 1, total: 1)), '1 of 1 task done');
      final all = [
        for (var i = 0; i < 4; i++)
          task(
            't$i',
            due: day,
            status: i < 3 ? TaskStatus.completed : TaskStatus.inProgress,
          ),
      ];
      expect(daySnapshot(due: all, focus: const []), (done: 3, total: 4));
    });
  });

  group('sections', () {
    test('each task lands in one section; focus wins', () {
      final focus = task('focus', due: day, category: 'callscat0000001');
      final call = task('call', due: day, category: 'callscat0000001');
      final errand = task('errand', due: day, category: 'errandcat000001');
      final plain = task('plain', due: day);
      final undatedCall = task('undatedcall', category: 'callscat0000001');
      final doneUndated = task(
        'doneundated',
        category: 'errandcat000001',
        status: TaskStatus.completed,
      );
      final s = DaySections.sort(
        due: [focus, call, errand, plain],
        focus: [focus],
        callsCategory: 'callscat0000001',
        errandsCategory: 'errandcat000001',
        undatedCalls: [undatedCall],
        undatedErrands: [doneUndated],
      );
      List<String> titles(List<TaskRecord> l) => [for (final t in l) t.title];
      expect(titles(s.focus), ['focus']);
      expect(titles(s.calls), ['call', 'undatedcall']);
      expect(titles(s.errands), ['errand']);
      expect(titles(s.checklist), ['plain']);
    });

    test('without the categories everything due is on the checklist', () {
      final s = DaySections.sort(
        due: [task('a', due: day, category: 'callscat0000001')],
        focus: const [],
      );
      expect(s.checklist, hasLength(1));
      expect(s.calls, isEmpty);
    });
  });

  group('time blocks', () {
    test('events and timed tasks become blocks; untimed ones do not', () {
      final blocks = DaySchedule.layout(
        expand(
          events: [event('standup', '09:00', '09:30')],
          tasks: [
            task('timed', due: day, time: '10:00', minutes: 45),
            task('quick', due: day, time: '13:00'),
            task('untimed', due: day),
          ],
        ),
        day,
      );
      expect(
        [for (final b in blocks) (b.occurrence.title, b.start, b.end)],
        [
          ('standup', 540, 570),
          ('timed', 600, 645),
          ('quick', 780, 780 + DaySchedule.defaultTaskMinutes),
        ],
      );
      expect(blocks.every((b) => b.lanes == 1), isTrue);
    });

    test('overlapping items share the width; a later one gets it back', () {
      final blocks = DaySchedule.layout(
        expand(
          events: [
            event('long', '09:00', '11:00'),
            event('mid', '09:30', '10:00'),
            event('after', '10:00', '10:30'),
            event('lunch', '12:00', '13:00'),
          ],
        ),
        day,
      );
      final byTitle = {for (final b in blocks) b.occurrence.title: b};
      expect((byTitle['long']!.lane, byTitle['long']!.lanes), (0, 2));
      expect((byTitle['mid']!.lane, byTitle['mid']!.lanes), (1, 2));
      // "after" starts when "mid" ends: it reuses that lane.
      expect((byTitle['after']!.lane, byTitle['after']!.lanes), (1, 2));
      expect((byTitle['lunch']!.lane, byTitle['lunch']!.lanes), (0, 1));
    });

    test('an event from the night before starts at midnight', () {
      final blocks = DaySchedule.layout(
        expand(
          events: [event('red-eye', '22:00', '02:00', on: day.addDays(-1))],
        ),
        day,
      );
      expect((blocks.single.start, blocks.single.end), (0, 120));
    });

    test('a very short event is still drawn readable', () {
      final b = DaySchedule.layout(
        expand(events: [event('blip', '09:00', '09:05')]),
        day,
      ).single;
      expect(b.end - b.start, DaySchedule.minBlockMinutes);
    });

    test('times snap to half hours and read as HH:MM', () {
      expect(DaySchedule.snap(9 * 60 + 47), 9 * 60 + 30);
      expect(DaySchedule.timeAt(9 * 60 + 30), '09:30');
      expect(DaySchedule.minutesOf('14:05'), 14 * 60 + 5);
      expect(DaySchedule.minutesOf('later'), isNull);
    });
  });
}
