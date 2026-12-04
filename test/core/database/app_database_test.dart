import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';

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
    for (final table in ['tasks', 'tags', 'categories']) {
      await db.customStatement('DROP TABLE $table');
    }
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

  test('categories, tags and tasks sync, and are cleared on sign-out', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(
      db.syncedTables.map((t) => t.actualTableName),
      ['sync_probe', 'categories', 'tags', 'tasks'],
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
