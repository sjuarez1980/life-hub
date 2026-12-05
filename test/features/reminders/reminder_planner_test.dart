import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/calendar_fixtures.dart';

void main() {
  const zone = 'America/Denver';
  late tz.Location denver;
  // Friday Dec 4 2026, 8:00 AM in Denver.
  late DateTime now;

  setUpAll(() {
    denver = TimeZones.location(zone);
    now = tz.TZDateTime(denver, 2026, 12, 4, 8);
  });

  final dec4 = LocalDate(2026, 12, 4);
  final dec5 = LocalDate(2026, 12, 5);

  ReminderPlanner planner([PlannerSettings settings = const PlannerSettings(timeZone: zone)]) =>
      ReminderPlanner(settings);

  String at(PlannedReminder r) =>
      tz.TZDateTime.from(r.at, denver).toIso8601String().substring(0, 16);

  group('tasks', () {
    test('a timed task reminds the chosen minutes before it is due', () {
      final plan = planner().plan(
        tasks: [
          testTask(title: 'Call the bank', due: dec4, dueTime: '16:00', reminders: [30]),
        ],
        events: const [],
        now: now,
      );
      expect(plan, hasLength(1));
      final r = plan.single;
      expect(at(r), '2026-12-04T15:30');
      expect(r.title, 'Call the bank');
      expect(r.body, 'Due today at 4:00 PM');
      expect(r.kind, ReminderKind.task);
      expect(r.sourceId, 'taskaaaaaaaaaa1');
    });

    test('a task with no time counts from 9 AM on its day', () {
      final r = planner()
          .plan(
            tasks: [
              testTask(due: dec5, reminders: [0]),
            ],
            events: const [],
            now: now,
          )
          .single;
      expect(at(r), '2026-12-05T09:00');
      expect(r.body, 'Due tomorrow');
    });

    test('completed, archived and deleted tasks have no reminders', () {
      final plan = planner().plan(
        tasks: [
          testTask(id: 'done', due: dec5, reminders: [0], status: TaskStatus.completed),
          testTask(id: 'cancelled', due: dec5, reminders: [0], status: TaskStatus.archived),
          testTask(id: 'deleted', due: dec5, reminders: [0], deleted: true),
          testTask(id: 'open', due: dec5, reminders: [0]),
        ],
        events: const [],
        now: now,
      );
      expect([for (final r in plan) r.sourceId], ['open']);
    });

    test('reminders already past are left out', () {
      final plan = planner().plan(
        tasks: [
          testTask(due: dec4, dueTime: '08:30', reminders: [60, 15]),
        ],
        events: const [],
        now: now,
      );
      // 7:30 has passed; 8:15 is still ahead.
      expect([for (final r in plan) at(r)], ['2026-12-04T08:15']);
    });

    test('tasks without reminders or a due date have none', () {
      final plan = planner().plan(
        tasks: [
          testTask(due: dec5),
          testTask(id: 'nodate', reminders: [0]),
        ],
        events: const [],
        now: now,
      );
      expect(plan, isEmpty);
    });
  });

  group('events', () {
    test('a repeating event reminds before each occurrence in the window', () {
      final plan = planner().plan(
        tasks: const [],
        events: [
          testEvent(
            title: 'Standup',
            start: dec4,
            startTime: '09:00',
            endTime: '09:15',
            rule: 'RRULE:FREQ=DAILY;COUNT=3',
            reminders: [10],
          ),
        ],
        now: now,
      );
      expect(
        [for (final r in plan) at(r)],
        ['2026-12-04T08:50', '2026-12-05T08:50', '2026-12-06T08:50'],
      );
      expect(plan.first.body, 'Today at 9:00 AM');
      expect(plan[1].body, 'Tomorrow at 9:00 AM');
      // Each occurrence has its own notification.
      expect({for (final r in plan) r.id}, hasLength(3));
    });

    test('an all-day event counts from 9 AM', () {
      final r = planner()
          .plan(
            tasks: const [],
            events: [
              testEvent(start: dec5, allDay: true, reminders: [1440]),
            ],
            now: now,
          )
          .single;
      expect(at(r), '2026-12-04T09:00');
      expect(r.body, 'Tomorrow, all day');
    });

    test('appointments and bills are their own kinds', () {
      final plan = planner().plan(
        tasks: const [],
        events: [
          testEvent(
            id: 'appt',
            start: dec5,
            startTime: '10:00',
            endTime: '11:00',
            reminders: [0],
            linkedType: LinkedType.appointment,
          ),
          testEvent(
            id: 'bill',
            start: dec5,
            allDay: true,
            reminders: [0],
            linkedType: LinkedType.bill,
          ),
        ],
        now: now,
      );
      expect(
        {for (final r in plan) r.sourceId: r.kind},
        {'appt': ReminderKind.appointment, 'bill': ReminderKind.bill},
      );
    });

    test('a deleted event has no reminders', () {
      final plan = planner().plan(
        tasks: const [],
        events: [
          testEvent(start: dec5, allDay: true, reminders: [0], deleted: true),
        ],
        now: now,
      );
      expect(plan, isEmpty);
    });

    test('only reminders inside the window are planned', () {
      final plan = planner().plan(
        tasks: const [],
        events: [
          testEvent(start: dec4.addDays(20), startTime: '09:00', endTime: '10:00', reminders: [0]),
        ],
        now: now,
      );
      expect(plan, isEmpty);
    });
  });

  group('settings', () {
    test('kinds turned off are left out', () {
      final settings = PlannerSettings(
        timeZone: zone,
        notifications: const NotificationPrefs().withKind(ReminderKind.task, false),
      );
      final plan = planner(settings).plan(
        tasks: [
          testTask(due: dec5, reminders: [0]),
        ],
        events: [
          testEvent(start: dec5, allDay: true, reminders: [0]),
        ],
        now: now,
      );
      expect([for (final r in plan) r.kind], [ReminderKind.event]);
    });

    test('planning prompts come at the start of the day when turned on', () {
      final settings = PlannerSettings(
        timeZone: zone,
        dayStartHour: 7,
        weekStart: WeekStart.monday,
        notifications: const NotificationPrefs()
            .withKind(ReminderKind.dailyPlanning, true)
            .withKind(ReminderKind.weeklyPlanning, true),
      );
      final plan = planner(settings)
          .plan(tasks: const [], events: const [], now: now, ahead: const Duration(days: 4));
      // Today's 7 AM has passed; Sat to Tue follow (the window ends Tue at
      // 8 AM). Monday also gets the weekly prompt.
      expect(
        [for (final r in plan) '${r.key} ${at(r)}'],
        [
          'prompt:daily:2026-12-05 2026-12-05T07:00',
          'prompt:daily:2026-12-06 2026-12-06T07:00',
          'prompt:daily:2026-12-07 2026-12-07T07:00',
          'prompt:weekly:2026-12-07 2026-12-07T07:00',
          'prompt:daily:2026-12-08 2026-12-08T07:00',
        ],
      );
      expect(plan[3].title, 'Plan your week');
    });

    test('planning prompts are off by default', () {
      expect(planner().plan(tasks: const [], events: const [], now: now), isEmpty);
    });

    test('reminders follow the planner time zone', () {
      final r = ReminderPlanner(const PlannerSettings(timeZone: 'America/New_York'))
          .plan(
            tasks: [
              testTask(due: dec5, reminders: [0]),
            ],
            events: const [],
            now: now,
          )
          .single;
      expect(r.at.toUtc(), DateTime.utc(2026, 12, 5, 14)); // 9 AM in New York.
    });
  });

  test('notification ids are stable and differ per key', () {
    expect(
      PlannedReminder.notificationId('task:a:2026-12-04:0'),
      PlannedReminder.notificationId('task:a:2026-12-04:0'),
    );
    expect(
      PlannedReminder.notificationId('task:a:2026-12-04:0'),
      isNot(PlannedReminder.notificationId('task:a:2026-12-04:5')),
    );
    expect(PlannedReminder.notificationId('x'), inInclusiveRange(0, 0x7fffffff));
  });

  test('at most maxScheduled reminders go to the phone', () {
    final plan = planner().plan(
      tasks: [
        for (var i = 0; i < 80; i++)
          testTask(id: 'task$i', due: dec5, dueTime: '10:00', reminders: [i]),
      ],
      events: const [],
      now: now,
    );
    expect(plan, hasLength(80));
    expect(ReminderPlanner.toSchedule(plan), hasLength(ReminderPlanner.maxScheduled));
  });

  group('overdue', () {
    test('open tasks past due, most overdue first', () {
      final overdue = planner().overdue([
        testTask(id: 'yesterday', due: dec4.addDays(-1)),
        testTask(id: 'earlier', due: dec4, dueTime: '07:00'),
        testTask(id: 'today-no-time', due: dec4),
        testTask(id: 'later', due: dec4, dueTime: '09:00'),
        testTask(id: 'done', due: dec4.addDays(-2), status: TaskStatus.completed),
        testTask(id: 'deleted', due: dec4.addDays(-2), deleted: true),
      ], now);
      expect([for (final o in overdue) o.task.id], ['yesterday', 'earlier']);
    });
  });
}
