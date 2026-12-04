import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/record_codec.dart';

import '../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late RecordCodec codec;

  setUp(() {
    db = memoryDatabase();
    codec = RecordCodec(db);
  });

  tearDown(() => db.close());

  /// A task as PocketBase sends it: empty text is '', an empty JSON field
  /// is null, an empty date is '', an empty number is 0.
  Map<String, Object?> serverTask(Map<String, Object?> fields) => {
    'id': 'taskaaaaaaaaaa1',
    'owner': 'user00000000001',
    'deleted': false,
    'client_updated': '2026-12-04 09:00:00.000Z',
    'created': '2026-12-04 09:00:01.000Z',
    'updated': '2026-12-04 09:00:01.000Z',
    'title': 'Dentist',
    'notes': '',
    'due_date': '',
    'due_time': '',
    'priority': 'none',
    'status': 'not_started',
    'category': '',
    'tags': null,
    'recurrence': '',
    'focus_date': '',
    'section': '',
    'project_id': '',
    'person_id': '',
    'estimated_minutes': 0,
    'completed_at': '',
    'sort_order': 0,
    'rolled_from_date': '',
    ...fields,
  };

  Future<TaskRecord> store(Map<String, Object?> record) async {
    await codec.write(db.tasks, codec.fromServer(db.tasks, record));
    return (db.select(db.tasks)).getSingle();
  }

  test('empty server fields become "none" locally', () async {
    final task = await store(serverTask({}));
    expect(task.notes, isNull);
    expect(task.dueDate, isNull);
    expect(task.dueTime, isNull);
    expect(task.category, isNull);
    expect(task.tags, isEmpty);
    expect(task.recurrence, isNull);
    expect(task.completedAt, isNull);
    expect(task.estimatedMinutes, 0);
    expect(task.syncState, SyncState.synced);
  });

  test('filled server fields arrive with their types', () async {
    final task = await store(
      serverTask({
        'due_date': '2026-12-10',
        'due_time': '09:30',
        'priority': 'high',
        'status': 'in_progress',
        'tags': ['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2'],
        'completed_at': '2026-12-04 10:00:00.000Z',
        'sort_order': 2.5,
      }),
    );
    expect(task.dueDate, LocalDate(2026, 12, 10));
    expect(task.priority, TaskPriority.high);
    expect(task.status, TaskStatus.inProgress);
    expect(task.tags, ['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2']);
    expect(task.completedAt, DateTime.utc(2026, 12, 4, 10));
    expect(task.sortOrder, 2.5);
  });

  test('what is sent: tags as a JSON list, plain dates as text, none as null', () async {
    final task = await store(
      serverTask({
        'due_date': '2026-12-10',
        'tags': ['tagaaaaaaaaaaa1'],
      }),
    );
    final local = (await codec.read(db.tasks, task.id))!;
    final sent = codec.toServer(db.tasks, local);
    expect(sent['tags'], ['tagaaaaaaaaaaa1']);
    expect(sent['due_date'], '2026-12-10');
    expect(sent['status'], 'not_started');
    expect(sent['notes'], isNull);
    expect(sent['completed_at'], isNull);
    expect(sent.containsKey('sync_state'), isFalse);
    expect(sent.containsKey('server_updated'), isFalse);
  });

  test('a category arrives with its fields', () async {
    await codec.write(
      db.categories,
      codec.fromServer(db.categories, {
        'id': 'categoryaaaaaa1',
        'owner': 'user00000000001',
        'deleted': false,
        'client_updated': '2026-12-04 09:00:00.000Z',
        'updated': '2026-12-04 09:00:01.000Z',
        'name': 'Work',
        'color': 'work',
        'icon': '',
        'section': 'work',
        'sort': 3,
      }),
    );
    final row = await db.select(db.categories).getSingle();
    expect((row.name, row.color, row.icon, row.section, row.sort), (
      'Work',
      'work',
      null,
      'work',
      3,
    ));
  });

  test('an unreadable status falls back to not started instead of failing', () async {
    final task = await store(serverTask({}));
    await db.customStatement("UPDATE tasks SET status = 'mystery'");
    final reread = await (db.select(db.tasks)..where((t) => t.id.equals(task.id))).getSingle();
    expect(reread.status, TaskStatus.notStarted);
  });
}
