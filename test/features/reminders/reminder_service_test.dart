import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:life_hub/features/reminders/reminder_service.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/calendar_fixtures.dart';
import '../../helpers/fake_reminder_scheduler.dart';

void main() {
  const zone = 'America/Denver';
  late DateTime now;
  final dec5 = LocalDate(2026, 12, 5);
  final planner = ReminderPlanner(const PlannerSettings(timeZone: zone));

  setUpAll(() => now = tz.TZDateTime(TimeZones.location(zone), 2026, 12, 4, 8));

  List<PlannedReminder> plan({
    List<TaskRecord> tasks = const [],
    List<EventRecord> events = const [],
  }) => planner.plan(tasks: tasks, events: events, now: now);

  late FakeReminderScheduler phone;
  late ReminderService service;

  setUp(() {
    phone = FakeReminderScheduler(permissionNow: ReminderPermission.granted);
    service = ReminderService(phone);
  });

  final call = testTask(
    id: 'call',
    title: 'Call the bank',
    due: dec5,
    dueTime: '10:00',
    reminders: [30],
  );
  final dentist = testEvent(
    id: 'dentist',
    title: 'Dentist',
    start: dec5,
    startTime: '14:00',
    endTime: '15:00',
    reminders: [60, 1440],
  );

  test('schedules each planned reminder once', () async {
    final result = await service.apply(plan(tasks: [call], events: [dentist]), private: false);
    expect(result.scheduled, 3);
    expect(phone.heldKeys, [
      'event:dentist:2026-12-05:1440',
      'event:dentist:2026-12-05:60',
      'task:call:2026-12-05:30',
    ]);
    // Nothing changed: nothing is scheduled again.
    phone.clearLog();
    final again = await service.apply(plan(tasks: [call], events: [dentist]), private: false);
    expect((again.scheduled, again.cancelled), (0, 0));
    expect(phone.scheduled, isEmpty);
  });

  test('a changed task is scheduled again at its new time', () async {
    await service.apply(plan(tasks: [call]), private: false);
    phone.clearLog();
    final moved = call.copyWith(dueTime: const Value('11:00'));
    final result = await service.apply(plan(tasks: [moved]), private: false);
    expect(result.scheduled, 1);
    final held = phone.held.values.single.reminder;
    expect(held.at.toUtc(), DateTime.utc(2026, 12, 5, 17, 30)); // 10:30 AM Denver.
  });

  test('a renamed event is scheduled again with its new title', () async {
    await service.apply(plan(events: [dentist]), private: false);
    phone.clearLog();
    await service.apply(
      plan(events: [dentist.copyWith(title: 'Dentist (Dr. Lee)')]),
      private: false,
    );
    expect(phone.scheduled, hasLength(2));
    expect({for (final h in phone.held.values) h.reminder.title}, {'Dentist (Dr. Lee)'});
  });

  test('completing or deleting an item cancels its reminders', () async {
    await service.apply(plan(tasks: [call], events: [dentist]), private: false);
    phone.clearLog();

    final done = call.copyWith(status: TaskStatus.completed);
    var result = await service.apply(plan(tasks: [done], events: [dentist]), private: false);
    expect(result.cancelled, 1);
    expect(phone.heldKeys.where((k) => k.startsWith('task')), isEmpty);

    final gone = dentist.copyWith(deleted: true);
    result = await service.apply(plan(tasks: [done], events: [gone]), private: false);
    expect(result.cancelled, 2);
    expect(phone.held, isEmpty);
  });

  test('removing a reminder from a task cancels it', () async {
    await service.apply(plan(tasks: [call]), private: false);
    await service.apply(plan(tasks: [call.copyWith(reminderMinutes: const [])]), private: false);
    expect(phone.held, isEmpty);
  });

  test('privacy mode schedules again with the details hidden', () async {
    await service.apply(plan(tasks: [call]), private: false);
    expect(phone.held.values.single.private, isFalse);
    final result = await service.apply(plan(tasks: [call]), private: true);
    expect(result.scheduled, 1);
    expect(phone.held.values.single.private, isTrue);
  });

  test('without exact alarms reminders are scheduled inexactly', () async {
    phone.exact = false;
    await service.apply(plan(tasks: [call]), private: false);
    expect(phone.held.values.single.exact, isFalse);
    // Once exact alarms are allowed, they are scheduled again exactly.
    phone.exact = true;
    await service.apply(plan(tasks: [call]), private: false);
    expect(phone.held.values.single.exact, isTrue);
  });

  test('permission denied: nothing is scheduled, and it says so', () async {
    phone.permissionNow = ReminderPermission.denied;
    final result = await service.apply(plan(tasks: [call]), private: false);
    expect(result.blocked, isTrue);
    expect(phone.scheduled, isEmpty);
  });

  test('not asked yet: nothing is scheduled until permission is given', () async {
    phone.permissionNow = ReminderPermission.notAsked;
    expect((await service.apply(plan(tasks: [call]), private: false)).blocked, isTrue);
    await phone.requestPermission();
    final result = await service.apply(plan(tasks: [call]), private: false);
    expect((result.blocked, result.scheduled), (false, 1));
  });

  test('the web schedules nothing', () async {
    final web = ReminderService(const NoReminderScheduler());
    expect((await web.apply(plan(tasks: [call]), private: false)).blocked, isTrue);
  });

  test('reminders the app no longer knows about are cancelled after a restart', () async {
    // The phone still holds one from before (a task deleted on another
    // device while this one was closed).
    await phone.schedule(plan(tasks: [call]).single, private: false, exact: true);
    final fresh = ReminderService(phone);
    final result = await fresh.apply(plan(), private: false);
    expect(result.cancelled, 1);
    expect(phone.held, isEmpty);
  });

  test('applies run one at a time, the last one winning', () async {
    final first = service.apply(plan(tasks: [call]), private: false);
    final second = service.apply(plan(), private: false);
    await Future.wait([first, second]);
    expect(phone.held, isEmpty);
  });

  test('only the soonest maxScheduled go to the phone', () async {
    final many = [
      for (var i = 0; i < 70; i++)
        testTask(id: 'task$i', due: dec5, dueTime: '12:00', reminders: [i + 1]),
    ];
    await service.apply(plan(tasks: many), private: false);
    expect(phone.held, hasLength(ReminderPlanner.maxScheduled));
  });
}
