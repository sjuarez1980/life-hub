import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';

/// Takes away the list columns added at version 9 (Step 1.8).
Future<void> dropListColumns(AppDatabase db) async {
  for (final column in ['is_template', 'is_active_grocery']) {
    await db.customStatement('ALTER TABLE lists DROP COLUMN $column');
  }
  for (final column in [
    'unit',
    'category',
    'priority',
    'due_date',
    'assigned_person_id',
    'source_type',
    'source_id',
  ]) {
    await db.customStatement('ALTER TABLE list_items DROP COLUMN $column');
  }
}

/// Takes away the settings columns added at version 10 (Step 1.9), and
/// the later one from version 11.
Future<void> dropSettingsColumns(AppDatabase db) async {
  await dropDashboardColumns(db);
  for (final column in [
    'display_name',
    'avatar',
    'date_format',
    'default_calendar_view',
    'default_reminder_minutes',
    'theme_mode',
    'font_size',
    'weather_city',
    'weather_lat',
    'weather_lon',
    'notifications',
    'dashboard_layout',
    'privacy_mode',
  ]) {
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN $column');
  }
}

/// Takes away the settings column added at version 11 (Step 1.10).
Future<void> dropDashboardColumns(AppDatabase db) =>
    db.customStatement('ALTER TABLE user_settings DROP COLUMN dashboard_quote');

/// Takes away the events column added at version 13 (Step 2.2).
Future<void> dropEventType(AppDatabase db) =>
    db.customStatement('ALTER TABLE events DROP COLUMN event_type');

/// Takes away the family_members column added at version 14 (Step 2.3).
Future<void> dropSchoolInfo(AppDatabase db) =>
    db.customStatement('ALTER TABLE family_members DROP COLUMN school_info');

/// Takes away the tasks column added at version 15 (Step 2.4).
Future<void> dropParentTask(AppDatabase db) =>
    db.customStatement('ALTER TABLE tasks DROP COLUMN parent_task_id');

/// Takes away the settings column added at version 17 (Step 2.6).
Future<void> dropShowInventory(AppDatabase db) =>
    db.customStatement('ALTER TABLE user_settings DROP COLUMN show_inventory');

void main() {
  test('a version 1 database (before tasks) gains the task tables and keeps its data',
      () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      // Windows may hold the file a moment after closing; it's a temp dir.
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    // Make a version 1 database: today's schema without the new tables.
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement(
      'INSERT INTO sync_probe (id, owner, client_updated, title) VALUES '
      "('probeaaaaaaaaa1', 'user00000000001', '2026-12-01T09:00:00.000Z', 'Kept')",
    );
    for (final table in [
      'tasks',
      'tags',
      'categories',
      'events',
      'user_settings',
      'notes',
      'lists',
      'list_items',
    ]) {
      await db.customStatement('DROP TABLE $table');
    }
    await db.customStatement('DROP TABLE weekly_plans');
    await db.customStatement('DROP TABLE daily_notes');
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => r.read<String>('name'))
        .get();
    expect(tables, containsAll(['categories', 'tags', 'tasks', 'sync_probe']));
    expect(await db.select(db.syncProbe).get(), hasLength(1));
    await db.into(db.tasks).insert(
      TasksCompanion.insert(
        id: 'taskaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        title: 'Works',
      ),
    );
    expect(await db.select(db.tasks).get(), hasLength(1));
  });

  test('a version 2 database (before events) gains events and settings, keeping tasks',
      () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.into(db.tasks).insert(
      TasksCompanion.insert(
        id: 'taskaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        title: 'Kept',
      ),
    );
    for (final table in ['events', 'user_settings', 'notes', 'lists', 'list_items']) {
      await db.customStatement('DROP TABLE $table');
    }
    await db.customStatement('ALTER TABLE tasks DROP COLUMN reminder_minutes');
    await db.customStatement('DROP TABLE weekly_plans');
    await db.customStatement('DROP TABLE daily_notes');
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await dropParentTask(db);
    await db.customStatement('PRAGMA user_version = 2');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.select(db.tasks).get(), hasLength(1));
    await db.into(db.calendarEvents).insert(
      CalendarEventsCompanion.insert(
        id: 'eventaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        title: 'Works',
        startDate: LocalDate(2026, 12, 5),
        reminderMinutes: const Value([10, 60]),
        exceptionDates: Value([LocalDate(2026, 12, 12)]),
      ),
    );
    final event = await db.select(db.calendarEvents).getSingle();
    expect(event.reminderMinutes, [10, 60]);
    expect(event.exceptionDates, [LocalDate(2026, 12, 12)]);
    expect(event.allDay, isFalse);
    await db.into(db.userSettings).insert(
      UserSettingsCompanion.insert(
        id: 'settingsaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
      ),
    );
    expect((await db.select(db.userSettings).getSingle()).showUsHolidays, isFalse);
  });

  test('a version 3 database (before notes) gains notes, lists and task reminders',
      () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    for (final table in ['notes', 'lists', 'list_items']) {
      await db.customStatement('DROP TABLE $table');
    }
    await db.customStatement('ALTER TABLE tasks DROP COLUMN reminder_minutes');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN week_start');
    await db.customStatement(
      'INSERT INTO tasks (id, owner, client_updated, title) VALUES '
      "('taskaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Kept')",
    );
    await db.customStatement('DROP TABLE weekly_plans');
    await db.customStatement('DROP TABLE daily_notes');
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_start');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_end');
    await dropSettingsColumns(db);
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final task = await db.select(db.tasks).getSingle();
    expect(task.title, 'Kept');
    expect(task.reminderMinutes, isEmpty);
    await db.into(db.notes).insert(
      NotesCompanion.insert(
        id: 'noteaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        title: 'Gate code',
      ),
    );
    await db.into(db.listItems).insert(
      ListItemsCompanion.insert(
        id: 'itemaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        listId: 'listaaaaaaaaaa1',
        name: 'Milk',
      ),
    );
    expect(await db.select(db.notes).get(), hasLength(1));
    expect(await db.select(db.listItems).get(), hasLength(1));
  });

  test('a version 4 database (before the week start) keeps its settings', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN week_start');
    await db.customStatement(
      'INSERT INTO user_settings (id, owner, client_updated, time_zone) VALUES '
      "('settingsaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Europe/London')",
    );
    await db.customStatement('DROP TABLE weekly_plans');
    await db.customStatement('DROP TABLE daily_notes');
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_start');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_end');
    await db.customStatement('ALTER TABLE notes DROP COLUMN links');
    await dropListColumns(db);
    await dropSettingsColumns(db);
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final settings = await db.select(db.userSettings).getSingle();
    expect((settings.timeZone, settings.weekStart), ('Europe/London', null));
  });

  test('a version 5 database (before weekly plans) gains them, keeping tasks', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE weekly_plans');
    await db.customStatement('DROP TABLE daily_notes');
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await db.customStatement(
      'INSERT INTO tasks (id, owner, client_updated, title) VALUES '
      "('taskaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Kept')",
    );
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_start');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_end');
    await db.customStatement('ALTER TABLE notes DROP COLUMN links');
    await dropListColumns(db);
    await dropSettingsColumns(db);
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 5');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.tasks).getSingle()).title, 'Kept');
    await db.into(db.weeklyPlans).insert(
      WeeklyPlansCompanion.insert(
        id: 'weekaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        weekStart: LocalDate(2026, 11, 29),
        topPriorities: const Value([WeeklyPriority('Q4 report', done: true)]),
      ),
    );
    final plan = await db.select(db.weeklyPlans).getSingle();
    expect(plan.weekStart, LocalDate(2026, 11, 29));
    expect(plan.topPriorities, [const WeeklyPriority('Q4 report', done: true)]);
  });

  test('a version 6 database (before daily notes) gains them and the day hours', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE daily_notes');
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_start');
    await db.customStatement('ALTER TABLE user_settings DROP COLUMN day_end');
    await db.customStatement(
      'INSERT INTO user_settings (id, owner, client_updated, week_start) VALUES '
      "('settingsaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'monday')",
    );
    await db.customStatement('ALTER TABLE notes DROP COLUMN links');
    await dropListColumns(db);
    await dropSettingsColumns(db);
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 6');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final settings = await db.select(db.userSettings).getSingle();
    expect(
      (settings.weekStart, settings.dayStart, settings.dayEnd),
      ('monday', null, null),
    );
    await db.into(db.dailyNotes).insert(
      DailyNotesCompanion.insert(
        id: 'dayaaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        date: LocalDate(2026, 12, 4),
        tomorrowReminders: const Value(['Call Mom']),
      ),
    );
    final note = await db.select(db.dailyNotes).getSingle();
    expect(note.date, LocalDate(2026, 12, 4));
    expect(note.tomorrowReminders, ['Call Mom']);
  });

  test('a version 7 database (before note attachments) keeps its notes', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE note_attachments');
    await db.customStatement('DROP TABLE file_cache');
    await db.customStatement('ALTER TABLE notes DROP COLUMN links');
    await db.customStatement(
      'INSERT INTO notes (id, owner, client_updated, title) VALUES '
      "('noteaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Gate code')",
    );
    await dropListColumns(db);
    await dropSettingsColumns(db);
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 7');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final note = await db.select(db.notes).getSingle();
    expect(note.title, 'Gate code');
    expect(note.links, isEmpty);
    await db.into(db.noteAttachments).insert(
      NoteAttachmentsCompanion.insert(
        id: 'fileaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        noteId: 'noteaaaaaaaaaa1',
        name: 'receipt.jpg',
      ),
    );
    expect((await db.select(db.noteAttachments).getSingle()).file, '');
  });

  test('a version 8 database (before the Lists page) keeps its lists and items', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await dropListColumns(db);
    await db.customStatement(
      'INSERT INTO lists (id, owner, client_updated, name, list_type) VALUES '
      "('listaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Groceries', 'grocery')",
    );
    await db.customStatement(
      'INSERT INTO list_items (id, owner, client_updated, list_id, name, quantity) VALUES '
      "('itemaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'listaaaaaaaaaa1', 'Milk', '2')",
    );
    await dropSettingsColumns(db);
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 8');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final list = await db.select(db.plannerLists).getSingle();
    expect((list.name, list.isTemplate, list.isActiveGrocery), ('Groceries', false, false));
    final item = await db.select(db.listItems).getSingle();
    expect((item.name, item.quantity, item.priority), ('Milk', '2', TaskPriority.none));
    expect((item.unit, item.category, item.dueDate, item.sourceType), (null, null, null, null));
  });

  test('a version 9 database (before Settings) keeps its settings', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await dropSettingsColumns(db);
    await db.customStatement(
      'INSERT INTO user_settings (id, owner, client_updated, time_zone, week_start) VALUES '
      "('settingsaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Europe/London', 'monday')",
    );
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 9');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final row = await db.select(db.userSettings).getSingle();
    expect((row.timeZone, row.weekStart, row.displayName), ('Europe/London', 'monday', null));
    expect((row.avatar, row.notifications, row.privacyMode), ('', '{}', false));
    expect(row.defaultReminderMinutes, isEmpty);
  });

  test('a version 10 database (before the Dashboard) keeps its settings', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await dropDashboardColumns(db);
    await db.customStatement(
      'INSERT INTO user_settings (id, owner, client_updated, time_zone, display_name, '
      'dashboard_layout) VALUES '
      "('settingsaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Europe/London', "
      "'Sam', '{\"cards\":[]}')",
    );
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 10');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final row = await db.select(db.userSettings).getSingle();
    expect((row.timeZone, row.displayName, row.dashboardQuote), ('Europe/London', 'Sam', ''));
  });

  test('a version 11 database (before Family) gains family members, keeping tasks', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE family_members');
    await db.customStatement(
      'INSERT INTO tasks (id, owner, client_updated, title) VALUES '
      "('taskaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Kept')",
    );
    await dropEventType(db);
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 11');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.tasks).getSingle()).title, 'Kept');
    await db.into(db.familyMembers).insert(
      FamilyMembersCompanion.insert(
        id: 'membaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        name: 'Corbin',
        birthday: Value(LocalDate(2016, 3, 9)),
      ),
    );
    final member = await db.select(db.familyMembers).getSingle();
    expect((member.name, member.birthday, member.dashboardFields), (
      'Corbin',
      LocalDate(2016, 3, 9),
      null,
    ));
    expect(member.activities, isEmpty);
  });

  test('a version 12 database (before seasons) gains them, keeping events and people', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE activities');
    await dropEventType(db);
    await db.customStatement('ALTER TABLE family_members DROP COLUMN birthday_reminder');
    await dropSchoolInfo(db);
    await db.customStatement(
      'INSERT INTO events (id, owner, client_updated, title, start_date) VALUES '
      "('eventaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Recital', '2026-12-12')",
    );
    await db.customStatement(
      'INSERT INTO family_members (id, owner, client_updated, name) VALUES '
      "('membaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Corbin')",
    );
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 12');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final event = await db.select(db.calendarEvents).getSingle();
    expect((event.title, event.eventType), ('Recital', null));
    final member = await db.select(db.familyMembers).getSingle();
    expect((member.name, member.birthdayReminder), ('Corbin', null));
    await db.into(db.activities).insert(
      ActivitiesCompanion.insert(
        id: 'actaaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        name: 'Baseball',
        seasonStart: LocalDate(2027, 3, 1),
        seasonEnd: LocalDate(2027, 5, 31),
      ),
    );
    final season = await db.select(db.activities).getSingle();
    expect((season.name, season.coach), ('Baseball', null));
    expect(season.schedule, isEmpty);
  });

  test('a version 13 database (before school details) gains them, keeping people', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await dropSchoolInfo(db);
    await db.customStatement(
      'INSERT INTO family_members (id, owner, client_updated, name, grade) VALUES '
      "('membaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Corbin', '4th')",
    );
    await dropParentTask(db);
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 13');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final member = await db.select(db.familyMembers).getSingle();
    expect((member.name, member.grade, member.schoolInfo), ('Corbin', '4th', null));
    await (db.update(db.familyMembers)..where((m) => m.id.equals(member.id))).write(
      const FamilyMembersCompanion(schoolInfo: Value(SchoolInfo(teacher: 'Ms. Rivera'))),
    );
    final saved = await db.select(db.familyMembers).getSingle();
    expect(saved.schoolInfo, const SchoolInfo(teacher: 'Ms. Rivera'));
  });

  test('a version 14 database (before home projects) gains them, keeping tasks', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE home_projects');
    await db.customStatement('DROP TABLE project_photos');
    await dropParentTask(db);
    await db.customStatement(
      'INSERT INTO tasks (id, owner, client_updated, title, section) VALUES '
      "('taskaaaaaaaaaa1', 'user00000000001', '2026-12-04T09:00:00.000Z', 'Paint', 'home')",
    );
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 14');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final task = await db.select(db.tasks).getSingle();
    expect((task.title, task.section, task.parentTaskId), ('Paint', 'home', null));
    await db.into(db.homeProjects).insert(
      HomeProjectsCompanion.insert(
        id: 'projaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        name: 'Kitchen',
      ),
    );
    final project = await db.select(db.homeProjects).getSingle();
    expect((project.name, project.status), ('Kitchen', ProjectStatus.idea));
    expect(await db.select(db.projectPhotos).get(), isEmpty);
  });

  test('a version 15 database (before maintenance) gains its tables, keeping projects', () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE maintenance_items');
    await db.customStatement('DROP TABLE maintenance_logs');
    await db.customStatement('DROP TABLE maintenance_receipts');
    await db.customStatement(
      'INSERT INTO home_projects (id, owner, client_updated, name) VALUES '
      "('projaaaaaaaaaa1', 'user00000000001', '2026-12-05T09:00:00.000Z', 'Kitchen')",
    );
    await dropShowInventory(db);
    await db.customStatement('PRAGMA user_version = 15');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.homeProjects).getSingle()).name, 'Kitchen');
    await db.into(db.maintenanceItems).insert(
      MaintenanceItemsCompanion.insert(
        id: 'itemaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 6),
        name: 'Furnace filter',
      ),
    );
    final item = await db.select(db.maintenanceItems).getSingle();
    expect((item.name, item.intervalCount, item.intervalUnit, item.nextDue), (
      'Furnace filter',
      1,
      IntervalUnit.years,
      null,
    ));
    expect(await db.select(db.maintenanceLogs).get(), isEmpty);
    expect(await db.select(db.maintenanceReceipts).get(), isEmpty);
  });

  test('a version 16 database (before routines) gains its tables and the inventory switch',
      () async {
    final dir = await Directory.systemTemp.createTemp('life_hub_db');
    addTearDown(() async {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Left for the system to clean up.
      }
    });
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE routines');
    await db.customStatement('DROP TABLE routine_completions');
    await db.customStatement('DROP TABLE inventory_items');
    await dropShowInventory(db);
    await db.customStatement(
      'INSERT INTO maintenance_items (id, owner, client_updated, name) VALUES '
      "('itemaaaaaaaaaa1', 'user00000000001', '2026-12-06T09:00:00.000Z', 'Filter')",
    );
    await db.customStatement(
      'INSERT INTO user_settings (id, owner, client_updated) VALUES '
      "('settaaaaaaaaaa1', 'user00000000001', '2026-12-06T09:00:00.000Z')",
    );
    await db.customStatement('PRAGMA user_version = 16');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.maintenanceItems).getSingle()).name, 'Filter');
    expect((await db.select(db.userSettings).getSingle()).showInventory, isFalse);
    await db.into(db.routines).insert(
      RoutinesCompanion.insert(
        id: 'routaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 6),
        name: 'Trash',
      ),
    );
    final r = await db.select(db.routines).getSingle();
    expect((r.frequency, r.days.length, r.seasons.length), (RoutineFrequency.daily, 0, 0));
    expect(await db.select(db.routineCompletions).get(), isEmpty);
    expect(await db.select(db.inventoryItems).get(), isEmpty);
  });

  test('categories, tags and tasks sync, and are cleared on sign-out', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(
      db.syncedTables.map((t) => t.actualTableName),
      [
        'sync_probe',
        'categories',
        'tags',
        'family_members',
        'activities',
        'home_projects',
        'maintenance_items',
        'maintenance_logs',
        'routines',
        'routine_completions',
        'inventory_items',
        'tasks',
        'events',
        'user_settings',
        'notes',
        'lists',
        'list_items',
      'weekly_plans',
        'daily_notes',
        'note_attachments',
        'project_photos',
        'maintenance_receipts',
      ],
    );
    await db.into(db.taskTags).insert(
      TaskTagsCompanion.insert(
        id: 'tagaaaaaaaaaaa1',
        owner: 'user00000000001',
        clientUpdated: DateTime.utc(2026, 12, 4),
        name: 'Urgent',
      ),
    );
    await db.clearAll();
    expect(await db.select(db.taskTags).get(), isEmpty);
  });
}
