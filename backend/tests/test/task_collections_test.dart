@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 1.1 collections: categories, tags and tasks. Each one is private to
/// its owner, and the server checks the shape of what it stores.
void main() {
  late Pb superuser;
  late TestUser a;
  late TestUser b;

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'tasks-a');
    b = await TestUser.create(superuser, 'tasks-b');
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  String now() => DateTime.now().toUtc().toIso8601String();

  /// A valid new record for [collection], owned by [owner].
  Map<String, Object?> sample(String collection, String owner) => {
    'owner': owner,
    'client_updated': now(),
    ...switch (collection) {
      'categories' => {'name': 'Work', 'color': 'work', 'sort': 0},
      'tags' => {'name': 'Urgent', 'color': 'holidays'},
      _ => {'title': 'Call the dentist', 'priority': 'none', 'status': 'not_started'},
    },
  };

  String nameField(String collection) =>
      collection == 'tasks' ? 'title' : 'name';

  for (final collection in ['categories', 'tags', 'tasks']) {
    group(collection, () {
      final records = '/api/collections/$collection/records';
      late String aId;

      setUpAll(() async {
        final made = await a.client.post(records, sample(collection, a.id));
        expect(made.status, 200, reason: '$made');
        aId = made.json['id']! as String;
      });

      Future<Map<String, Object?>> stored() async =>
          (await superuser.get('$records/$aId')).json;

      test('the owner can list, view, update and soft-delete', () async {
        final list = await a.client.get(records);
        expect(list.items.map((r) => r['id']), contains(aId));
        expect((await a.client.get('$records/$aId')).status, 200);
        final edit = await a.client.patch('$records/$aId', {
          nameField(collection): 'Edited',
          'deleted': true,
          'client_updated': now(),
        });
        expect(edit.status, 200, reason: '$edit');
        expect((await stored())['deleted'], isTrue);
        await a.client.patch('$records/$aId', {
          'deleted': false,
          'client_updated': now(),
        });
      });

      test('another user cannot see, change, take or delete it', () async {
        final list = await b.client.get(records, {'filter': 'id = "$aId"'});
        expect(list.status, 200);
        expect(list.items, isEmpty);
        expect((await b.client.get('$records/$aId')).status, 404);
        expect(
          (await b.client.patch('$records/$aId', {nameField(collection): 'B'}))
              .status,
          404,
        );
        expect(
          (await b.client.patch('$records/$aId', {'owner': b.id})).status,
          404,
        );
        expect((await b.client.delete('$records/$aId')).status, 404);
        expect((await stored())['owner'], a.id);
        expect((await stored())[nameField(collection)], isNot('B'));
      });

      test("another user cannot create one in A's name", () async {
        final res = await b.client.post(records, sample(collection, a.id));
        expect(res.ok, isFalse, reason: '$res');
      });

      test('the owner cannot hand it to someone else', () async {
        final res = await a.client.patch('$records/$aId', {'owner': b.id});
        expect(res.ok, isFalse, reason: '$res');
        expect((await stored())['owner'], a.id);
      });

      test('signed-out requests get nothing', () async {
        final anon = superuser.anonymous;
        expect((await anon.get(records)).items, isEmpty);
        expect((await anon.get('$records/$aId')).status, 404);
        expect((await anon.post(records, sample(collection, a.id))).ok, isFalse);
      });
    });
  }

  group('tasks: what the server accepts', () {
    const records = '/api/collections/tasks/records';

    Future<PbResponse> create(Map<String, Object?> fields) => a.client.post(
      records,
      {...sample('tasks', a.id), ...fields},
    );

    test('a quick task needs only a title (plus priority and status)', () async {
      final res = await create({});
      expect(res.status, 200, reason: '$res');
      expect(res.json['due_date'], '');
      expect(res.json['category'], '');
      expect(res.json['completed_at'], '');
      expect(res.json['estimated_minutes'], 0);
    });

    test('every field, filled in', () async {
      final res = await create({
        'notes': 'Ask about the cleaning',
        'due_date': '2026-12-04',
        'due_time': '09:30',
        'priority': 'high',
        'status': 'in_progress',
        'category': 'abcdefghij12345',
        'tags': ['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2'],
        'recurrence': 'RRULE:FREQ=WEEKLY;BYDAY=MO,WE',
        'focus_date': '2026-12-04',
        'section': 'family',
        'project_id': 'projectaaaaaaa1',
        'person_id': 'personaaaaaaaa1',
        'estimated_minutes': 30,
        'completed_at': '2026-12-04 10:00:00.000Z',
        'sort_order': 1.5,
        'rolled_from_date': '2026-12-03',
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['tags'], ['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2']);
      expect(res.json['sort_order'], 1.5);
      expect(res.json['completed_at'], '2026-12-04 10:00:00.000Z');
    });

    test('a link to an id that does not exist is kept (links are plain ids)',
        () async {
      final res = await create({'category': 'notarealcatego1'});
      expect(res.status, 200, reason: '$res');
    });

    for (final (field, value) in [
      ('title', ''),
      ('priority', 'urgent'),
      ('priority', ''),
      ('status', 'done'),
      ('status', ''),
      ('due_date', '04/12/2026'),
      ('due_date', '2026-12-04T10:00'),
      ('due_time', '9:30'),
      ('due_time', '24:00'),
      ('focus_date', 'today'),
      ('category', 'short'),
      ('project_id', 'UPPERCASEIDXXXX'),
      ('estimated_minutes', -5),
      ('estimated_minutes', 2.5),
    ]) {
      test('refuses $field = "$value"', () async {
        final res = await create({field: value});
        expect(res.status, 400, reason: '$res');
      });
    }

    test('a category color must be a theme color name', () async {
      final res = await a.client.post('/api/collections/categories/records', {
        ...sample('categories', a.id),
        'color': '#ff0000',
      });
      expect(res.status, 400, reason: '$res');
    });
  });
}
