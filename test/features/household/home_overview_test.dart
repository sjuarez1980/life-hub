import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/household/domain/home_overview.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';
import 'package:life_hub/features/household/home_overview_view.dart';

import '../../helpers/calendar_fixtures.dart';
import '../../helpers/maintenance_fixtures.dart';
import '../../helpers/routine_fixtures.dart';

void main() {
  // Wednesday, December 9, 2026 (winter). The week from Sunday is Dec 6–12.
  final today = LocalDate(2026, 12, 9);
  final weekEnd = LocalDate(2026, 12, 12);
  LocalDate d(int y, int m, int day) => LocalDate(y, m, day);

  HomeProjectRecord project(
    String name, {
    ProjectStatus status = ProjectStatus.inProgress,
    LocalDate? target,
    double order = 0,
  }) => HomeProjectRecord(
    id: 'pj${name.padRight(13, 'x').substring(0, 13).toLowerCase()}',
    owner: 'user00000000001',
    deleted: false,
    clientUpdated: DateTime.utc(2026, 12, 6),
    syncState: SyncState.synced,
    name: name,
    priority: TaskPriority.none,
    targetDate: target,
    status: status,
    sortOrder: order,
  );

  ListRecord list(String id, ListType type, {bool archived = false, bool template = false}) =>
      ListRecord(
        id: id,
        owner: 'user00000000001',
        deleted: false,
        clientUpdated: DateTime.utc(2026, 12, 6),
        syncState: SyncState.synced,
        name: id,
        listType: type,
        archived: archived,
        sortOrder: 0,
        isTemplate: template,
        isActiveGrocery: false,
      );

  ListItemRecord listItem(String listId, String name, {bool checked = false, double order = 0}) =>
      ListItemRecord(
        id: 'li$listId$name',
        owner: 'user00000000001',
        deleted: false,
        clientUpdated: DateTime.utc(2026, 12, 6),
        syncState: SyncState.synced,
        listId: listId,
        name: name,
        checked: checked,
        sortOrder: order,
        priority: TaskPriority.none,
      );

  group('week end', () {
    test('follows the week start in Settings', () {
      expect(weekEndOf(today, DateTime.sunday), d(2026, 12, 12));
      expect(weekEndOf(today, DateTime.monday), d(2026, 12, 13));
      expect(weekEndOf(today, DateTime.saturday), d(2026, 12, 11));
      // The last day of the week is its own week end.
      expect(weekEndOf(d(2026, 12, 12), DateTime.sunday), d(2026, 12, 12));
    });
  });

  test('active projects: in progress first, then planned; nearest target first', () {
    final list = activeProjects([
      project('Idea', status: ProjectStatus.idea),
      project('Done', status: ProjectStatus.done),
      project('On hold', status: ProjectStatus.onHold),
      project('Deck', status: ProjectStatus.planned, target: d(2027, 5, 1)),
      project('Paint', target: d(2027, 2, 1)),
      project('Shelves'),
      project('Floors', target: d(2027, 1, 15)),
    ]);
    expect(list.map((p) => p.name), ['Floors', 'Paint', 'Shelves', 'Deck']);
  });

  test('tasks due this week: open ones by the week end, overdue first', () {
    final list = homeTasksDue([
      testTask(id: 'task1', title: 'Late', due: d(2026, 12, 1)),
      testTask(id: 'task2', title: 'Friday', due: d(2026, 12, 11)),
      testTask(id: 'task3', title: 'Today pm', due: today, dueTime: '15:00'),
      testTask(id: 'task4', title: 'Today am', due: today, dueTime: '08:00'),
      testTask(id: 'task5', title: 'Next week', due: d(2026, 12, 13)),
      testTask(id: 'task6', title: 'No date'),
      testTask(id: 'task7', title: 'Done', due: today, status: TaskStatus.completed),
      testTask(id: 'task8', title: 'Archived', due: today, status: TaskStatus.archived),
    ], weekEnd);
    expect(list.map((t) => t.title), ['Late', 'Today am', 'Today pm', 'Friday']);
  });

  test('upcoming maintenance: the next 30 days, most overdue first', () {
    final list = upcomingMaintenance([
      item('Later', next: today.addDays(31)),
      item('Soon', next: today.addDays(30)),
      item('Overdue', next: today.addDays(-2)),
      item('Very overdue', next: today.addDays(-40)),
      item('Today', next: today),
      item('Unscheduled'),
      item('Gone', next: today, deleted: true),
    ], today);
    expect(list.map((i) => i.name), ['Very overdue', 'Overdue', 'Today', 'Soon']);
  });

  test('household shopping: unchecked items on shopping and home project lists', () {
    final lists = [
      list('Hardware', ListType.shopping),
      list('Groceries', ListType.grocery),
      list('Deck materials', ListType.homeProjects),
      list('Old', ListType.shopping, archived: true),
      list('Template', ListType.shopping, template: true),
      list('Empty', ListType.shopping),
    ];
    final items = [
      listItem('Hardware', 'Screws', order: 2),
      listItem('Hardware', 'Caulk', order: 1),
      listItem('Hardware', 'Got it', checked: true),
      listItem('Groceries', 'Milk'),
      listItem('Deck materials', 'Stain'),
      listItem('Old', 'Rope'),
      listItem('Template', 'Tape'),
      listItem('Empty', 'Bought', checked: true),
    ];
    final groups = householdShopping(lists, items);
    expect(
      [for (final g in groups) '${g.list.name}: ${g.open.map((i) => i.name).join(', ')}'],
      ['Hardware: Caulk, Screws', 'Deck materials: Stain'],
    );
  });

  group('cleaning this week', () {
    test('weekly and monthly routines due later this week, with their day', () {
      final trash = routine('Trash', frequency: RoutineFrequency.weekly, days: [4, 5]);
      final mow = routine('Vacuum', frequency: RoutineFrequency.weekly, days: [3]);
      final bath = routine('Bath', frequency: RoutineFrequency.monthly, dayOfMonth: 11);
      final filters = routine('Filters', frequency: RoutineFrequency.monthly, dayOfMonth: 1);
      final list = routinesLaterThisWeek(
        [routine('Dishes'), trash, mow, bath, filters],
        const {},
        today,
        weekEnd,
      );
      expect(
        [for (final x in list) '${x.routine.name} ${x.day}'],
        ['Trash 2026-12-10', 'Bath 2026-12-11'],
      );
    });

    test('a monthly routine already done this month is not listed', () {
      final bath = routine('Bath', frequency: RoutineFrequency.monthly, dayOfMonth: 11);
      final list = routinesLaterThisWeek(
        [bath],
        {
          bath.id: {d(2026, 12, 2)},
        },
        today,
        weekEnd,
      );
      expect(list, isEmpty);
    });
  });

  group('seasonal reminders', () {
    test('this season’s routines, not done first, and maintenance later this season', () {
      final furnace = routine('Furnace', frequency: RoutineFrequency.seasonal, seasons: ['winter']);
      final windows = routine('Windows', frequency: RoutineFrequency.seasonal);
      final gutters = routine(
        'Gutters',
        frequency: RoutineFrequency.seasonal,
        seasons: ['spring', 'fall'],
      );
      final r = seasonalReminders(
        [furnace, windows, gutters, routine('Dishes')],
        {
          furnace.id: {d(2026, 12, 2)},
        },
        [
          item('Soon', next: today.addDays(10)),
          item('Radon', next: d(2027, 2, 1)),
          item('Spring', next: d(2027, 3, 15)),
        ],
        today,
      );
      expect(r.season, Season.winter);
      expect(r.seasonEnd, d(2027, 2, 28));
      expect(
        [for (final x in r.routines) '${x.routine.name}:${x.done}'],
        ['Windows:false', 'Furnace:true'],
      );
      expect(r.laterMaintenance.map((i) => i.name), ['Radon']);
    });

    test('nothing seasonal gives empty lists', () {
      final r = seasonalReminders(const [], const {}, const [], today);
      expect(r.routines, isEmpty);
      expect(r.laterMaintenance, isEmpty);
    });
  });

  test('day labels', () {
    expect(dayLabel(today, today), 'Today');
    expect(dayLabel(today.addDays(1), today), 'Tomorrow');
    expect(dayLabel(d(2026, 12, 12), today), 'Sat');
    expect(dayLabel(d(2026, 12, 3), today), 'Overdue · Dec 3');
  });
}
