import 'package:drift/drift.dart';
import 'package:life_hub/core/database/local_data.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/data/event_tables.dart';
import 'package:life_hub/features/daily/data/daily_tables.dart';
import 'package:life_hub/features/family/data/activity_tables.dart';
import 'package:life_hub/features/family/data/family_tables.dart';
import 'package:life_hub/features/household/data/home_project_tables.dart';
import 'package:life_hub/features/household/data/maintenance_tables.dart';
import 'package:life_hub/features/household/data/routine_tables.dart';
import 'package:life_hub/features/lists/data/list_tables.dart';
import 'package:life_hub/features/notes/data/note_tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';
import 'package:life_hub/features/weekly/data/weekly_tables.dart';

export 'package:life_hub/core/database/tables.dart';
export 'package:life_hub/features/calendar/data/event_tables.dart';
export 'package:life_hub/features/daily/data/daily_tables.dart';
export 'package:life_hub/features/family/data/activity_tables.dart';
export 'package:life_hub/features/family/data/family_tables.dart';
export 'package:life_hub/features/household/data/home_project_tables.dart';
export 'package:life_hub/features/household/data/maintenance_tables.dart';
export 'package:life_hub/features/household/data/routine_tables.dart';
export 'package:life_hub/features/lists/data/list_tables.dart';
export 'package:life_hub/features/notes/data/note_tables.dart';
export 'package:life_hub/features/tasks/data/task_tables.dart';
export 'package:life_hub/features/weekly/data/weekly_tables.dart';

part 'app_database.g.dart';

/// The local database. Screens read only from here; writes go through
/// LocalWriter (lib/core/sync/local_writer.dart), which also queues them
/// for the server.
@DriftDatabase(
  tables: [
    SyncProbe,
    Categories,
    TaskTags,
    Tasks,
    CalendarEvents,
    UserSettings,
    Notes,
    PlannerLists,
    ListItems,
    WeeklyPlans,
    DailyNotes,
    NoteAttachments,
    FamilyMembers,
    Activities,
    HomeProjects,
    ProjectPhotos,
    MaintenanceItems,
    MaintenanceLogs,
    MaintenanceReceipts,
    Routines,
    RoutineCompletions,
    InventoryItems,
    FileCache,
    Outbox,
    SyncCursors,
    PendingFiles,
    SyncMeta,
  ],
)
class AppDatabase extends _$AppDatabase implements LocalData {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 17;

  /// Version 2 (Step 1.1): categories, tags and tasks.
  static const _tasksVersion = 2;

  /// Version 3 (Step 1.2): events and user settings.
  static const _eventsVersion = 3;

  /// Version 4 (Step 1.3): notes, lists, list items, task reminders.
  static const _notesVersion = 4;

  /// Version 5 (Step 1.4): the week-start setting.
  static const _weekStartVersion = 5;

  /// Version 6 (Step 1.5): weekly plans.
  static const _weeklyPlansVersion = 6;

  /// Version 7 (Step 1.6): daily notes and the schedule's hours.
  static const _dailyNotesVersion = 7;

  /// Version 8 (Step 1.7): note links, note attachments and the file cache.
  static const _noteAttachmentsVersion = 8;

  /// Version 9 (Step 1.8): list templates, the active grocery list, and
  /// the list item fields (unit, category, priority, due date, person,
  /// source).
  static const _listsVersion = 9;

  /// Version 10 (Step 1.9): the Settings page's fields.
  static const _settingsVersion = 10;
  static const _dashboardVersion = 11;

  /// Version 12 (Step 2.1): family member profiles.
  static const _familyVersion = 12;

  /// Version 13 (Step 2.2): activity seasons, event types and birthday
  /// reminders.
  static const _familyCalendarVersion = 13;
  static const _familyHubVersion = 14;
  static const _homeProjectsVersion = 15;

  /// Version 16 (Step 2.5): home maintenance items, logs and receipts.
  static const _maintenanceVersion = 16;

  /// Version 17 (Step 2.6): routines, their completions, the inventory
  /// and the setting that shows it.
  static const _routinesVersion = 17;

  /// Every table that syncs with the server. Each table's name is its
  /// server collection's name. Add new synced tables here.
  /// Listed so that records other records link to come first.
  List<TableInfo<Table, Object?>> get syncedTables => [
    syncProbe,
    categories,
    taskTags,
    familyMembers,
    activities,
    homeProjects,
    maintenanceItems,
    maintenanceLogs,
    routines,
    routineCompletions,
    inventoryItems,
    tasks,
    calendarEvents,
    userSettings,
    notes,
    plannerLists,
    listItems,
    weeklyPlans,
    dailyNotes,
    noteAttachments,
    projectPhotos,
    maintenanceReceipts,
  ];

  /// File fields per collection. They hold the server's file name and
  /// change only through file uploads, never in a pushed record (the
  /// server refuses a file name it didn't store itself).
  static const fileFields = {
    'sync_probe': {'attachment'},
    'note_attachments': {'file'},
    'user_settings': {'avatar'},
    'family_members': {'photo'},
    'project_photos': {'file'},
    'maintenance_receipts': {'file'},
    'inventory_items': {'receipt'},
  };

  /// JSON fields per collection: stored locally as JSON text, sent to the
  /// server as JSON.
  static const jsonFields = {
    'tasks': {'tags', 'reminder_minutes'},
    'events': {'reminder_minutes', 'exception_dates'},
    'notes': {'tags', 'links'},
    'weekly_plans': {'top_priorities'},
    'daily_notes': {'tomorrow_reminders'},
    'user_settings': {'default_reminder_minutes', 'notifications', 'dashboard_layout'},
    'family_members': {'activities', 'contacts', 'dashboard_fields', 'school_info'},
    'activities': {'schedule', 'coach', 'reminder_minutes'},
    'routines': {'days', 'seasons'},
  };

  /// The synced table for a collection name, or null.
  TableInfo<Table, Object?>? syncedTable(String collection) {
    for (final table in syncedTables) {
      if (table.actualTableName == collection) return table;
    }
    return null;
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < _tasksVersion) {
        await m.createTable(categories);
        await m.createTable(taskTags);
        await m.createTable(tasks);
      }
      if (from < _eventsVersion) {
        await m.createTable(calendarEvents);
        await m.createTable(userSettings);
      }
      if (from < _notesVersion) {
        // Tasks made at version 2 or later lack the new column; tasks
        // created just above already have it.
        if (from >= _tasksVersion) await m.addColumn(tasks, tasks.reminderMinutes);
        await m.createTable(notes);
        await m.createTable(plannerLists);
        await m.createTable(listItems);
      }
      if (from < _weekStartVersion && from >= _eventsVersion) {
        // Settings tables created above already have the column.
        await m.addColumn(userSettings, userSettings.weekStart);
      }
      if (from < _weeklyPlansVersion) await m.createTable(weeklyPlans);
      if (from < _dailyNotesVersion) {
        await m.createTable(dailyNotes);
        // Settings tables created above already have the columns.
        if (from >= _eventsVersion) {
          await m.addColumn(userSettings, userSettings.dayStart);
          await m.addColumn(userSettings, userSettings.dayEnd);
        }
      }
      if (from < _noteAttachmentsVersion) {
        // Notes made at version 4 or later lack the column; notes created
        // just above already have it.
        if (from >= _notesVersion) await m.addColumn(notes, notes.links);
        await m.createTable(noteAttachments);
        await m.createTable(fileCache);
      }
      if (from < _listsVersion && from >= _notesVersion) {
        // Lists tables created above already have the columns.
        await m.addColumn(plannerLists, plannerLists.isTemplate);
        await m.addColumn(plannerLists, plannerLists.isActiveGrocery);
        await m.addColumn(listItems, listItems.unit);
        await m.addColumn(listItems, listItems.category);
        await m.addColumn(listItems, listItems.priority);
        await m.addColumn(listItems, listItems.dueDate);
        await m.addColumn(listItems, listItems.assignedPersonId);
        await m.addColumn(listItems, listItems.sourceType);
        await m.addColumn(listItems, listItems.sourceId);
      }
      if (from < _settingsVersion && from >= _eventsVersion) {
        // Settings tables created above already have the columns.
        for (final column in [
          userSettings.displayName,
          userSettings.avatar,
          userSettings.dateFormat,
          userSettings.defaultCalendarView,
          userSettings.defaultReminderMinutes,
          userSettings.themeMode,
          userSettings.fontSize,
          userSettings.weatherCity,
          userSettings.weatherLat,
          userSettings.weatherLon,
          userSettings.notifications,
          userSettings.dashboardLayout,
          userSettings.privacyMode,
        ]) {
          await m.addColumn(userSettings, column);
        }
      }
      if (from < _dashboardVersion && from >= _eventsVersion) {
        await m.addColumn(userSettings, userSettings.dashboardQuote);
      }
      if (from < _familyVersion) await m.createTable(familyMembers);
      if (from < _familyCalendarVersion) {
        // Tables created above already have the new columns.
        if (from >= _eventsVersion) {
          await m.addColumn(calendarEvents, calendarEvents.eventType);
        }
        if (from >= _familyVersion) {
          await m.addColumn(familyMembers, familyMembers.birthdayReminder);
        }
        await m.createTable(activities);
      }
      if (from < _familyHubVersion && from >= _familyVersion) {
        // Profiles created above already have the column.
        await m.addColumn(familyMembers, familyMembers.schoolInfo);
      }
      if (from < _homeProjectsVersion) {
        // Tasks created above already have the column.
        if (from >= _tasksVersion) await m.addColumn(tasks, tasks.parentTaskId);
        await m.createTable(homeProjects);
        await m.createTable(projectPhotos);
      }
      if (from < _maintenanceVersion) {
        await m.createTable(maintenanceItems);
        await m.createTable(maintenanceLogs);
        await m.createTable(maintenanceReceipts);
      }
      if (from < _routinesVersion) {
        // Settings made above already have the column.
        if (from >= _eventsVersion) {
          await m.addColumn(userSettings, userSettings.showInventory);
        }
        await m.createTable(routines);
        await m.createTable(routineCompletions);
        await m.createTable(inventoryItems);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  @override
  Future<int> unsyncedChangeCount() async {
    final records = await outbox.count().getSingle();
    final files = await pendingFiles.count().getSingle();
    return records + files;
  }

  @override
  Future<void> clearAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

  /// A value from [SyncMeta], or null.
  Future<String?> readMeta(String key) async {
    final row = await (select(syncMeta)..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Sets (or, with null, removes) a [SyncMeta] value.
  Future<void> writeMeta(String key, String? value) async {
    if (value == null) {
      await (delete(syncMeta)..where((m) => m.key.equals(key))).go();
    } else {
      await into(syncMeta).insertOnConflictUpdate(SyncMetaCompanion.insert(key: key, value: value));
    }
  }
}
