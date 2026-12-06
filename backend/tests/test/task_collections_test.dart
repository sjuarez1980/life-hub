@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 1.1–1.7 collections: categories, tags, tasks, events,
/// user_settings, notes, lists, list_items, weekly_plans, daily_notes and
/// note_attachments. Each one is private to its owner, and the server checks
/// the shape of what it stores.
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
      'events' => {'title': 'Soccer practice', 'start_date': '2026-12-05'},
      'user_settings' => {'time_zone': 'America/Denver', 'show_us_holidays': true},
      'notes' => {'title': 'Gate code', 'content': '4321'},
      'lists' => {'name': 'Groceries', 'list_type': 'grocery'},
      'list_items' => {'list_id': 'listaaaaaaaaaa1', 'name': 'Milk'},
      'weekly_plans' => {'week_start': '2026-11-29', 'focus': 'Finish the quarter'},
      'daily_notes' => {'date': '2026-12-04', 'intention': 'Be patient'},
      'note_attachments' => {'note_id': 'noteaaaaaaaaaa1', 'name': 'receipt.jpg'},
      _ => {'title': 'Call the dentist', 'priority': 'none', 'status': 'not_started'},
    },
  };

  String nameField(String collection) => switch (collection) {
    'tasks' || 'events' || 'notes' => 'title',
    'user_settings' => 'time_zone',
    'weekly_plans' => 'focus',
    'daily_notes' => 'intention',
    _ => 'name',
  };

  /// A different valid value for [nameField].
  String renamed(String collection) =>
      collection == 'user_settings' ? 'Europe/London' : 'Edited';

  for (final collection in [
    'categories',
    'tags',
    'tasks',
    'events',
    'user_settings',
    'notes',
    'lists',
    'list_items',
    'weekly_plans',
    'daily_notes',
    'note_attachments',
  ]) {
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
          nameField(collection): renamed(collection),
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
          (await b.client.patch('$records/$aId', {nameField(collection): 'Asia/Tokyo'}))
              .status,
          404,
        );
        expect(
          (await b.client.patch('$records/$aId', {'owner': b.id})).status,
          404,
        );
        expect((await b.client.delete('$records/$aId')).status, 404);
        expect((await stored())['owner'], a.id);
        expect((await stored())[nameField(collection)], isNot('Asia/Tokyo'));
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

  group('events: what the server accepts', () {
    const records = '/api/collections/events/records';

    Future<PbResponse> create(Map<String, Object?> fields) => a.client.post(
      records,
      {...sample('events', a.id), ...fields},
    );

    test('a quick event needs only a title and a start date', () async {
      final res = await create({});
      expect(res.status, 200, reason: '$res');
      expect(res.json['all_day'], isFalse);
      expect(res.json['reminder_minutes'], isNull);
      expect(res.json['linked_type'], '');
    });

    test('every field, filled in', () async {
      final res = await create({
        'end_date': '2026-12-06',
        'start_time': '09:00',
        'end_time': '10:30',
        'category': 'categoryaaaaaa1',
        'person_id': 'personaaaaaaaa1',
        'location': 'Field 3',
        'notes': 'Bring water',
        'reminder_minutes': [10, 60],
        'recurrence': 'RRULE:FREQ=WEEKLY;BYDAY=SA',
        'exception_dates': ['2026-12-26'],
        'linked_type': 'task',
        'linked_id': 'taskaaaaaaaaaa1',
        'time_zone': 'America/Denver',
        'series_id': 'eventaaaaaaaaa1',
        'original_date': '2026-12-12',
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['reminder_minutes'], [10, 60]);
      expect(res.json['exception_dates'], ['2026-12-26']);
    });

    for (final (field, value) in [
      ('title', ''),
      ('start_date', ''),
      ('start_date', '12/05/2026'),
      ('end_date', '2026-12-6'),
      ('start_time', '9:00'),
      ('end_time', '25:00'),
      ('linked_type', 'note'),
      ('linked_id', 'short'),
      ('time_zone', 'Denver time'),
      ('series_id', 'NOT-AN-ID-AT-AL'),
      ('original_date', 'tomorrow'),
    ]) {
      test('refuses $field = "$value"', () async {
        final res = await create({field: value});
        expect(res.status, 400, reason: '$res');
      });
    }

    test('every linked type is accepted', () async {
      for (final type in ['task', 'appointment', 'bill', 'meal', 'workout', 'memory']) {
        final res = await create({'linked_type': type, 'linked_id': 'linkaaaaaaaaaa1'});
        expect(res.status, 200, reason: '$type: $res');
      }
    });
  });

  test('user_settings: one per account', () async {
    final again = await a.client.post(
      '/api/collections/user_settings/records',
      sample('user_settings', a.id),
    );
    expect(again.ok, isFalse, reason: '$again');
  });

  test('user_settings: the week starts on Sunday, Monday or Saturday', () async {
    const records = '/api/collections/user_settings/records';
    final mine = (await a.client.get(records)).json['items'] as List<Object?>;
    final id = (mine.single! as Map<String, Object?>)['id']! as String;
    expect((mine.single! as Map<String, Object?>)['week_start'], '', reason: 'unset is Sunday');
    for (final day in ['monday', 'saturday', 'sunday']) {
      final res = await a.client.patch('$records/$id', {'week_start': day});
      expect(res.status, 200, reason: '$day: $res');
    }
    final bad = await a.client.patch('$records/$id', {'week_start': 'tuesday'});
    expect(bad.status, 400, reason: '$bad');
  });

  group('notes, lists and reminders: what the server accepts', () {
    test('a note with every field, and pinned/archived flags', () async {
      final res = await a.client.post('/api/collections/notes/records', {
        ...sample('notes', a.id),
        'category': 'categoryaaaaaa1',
        'tags': ['tagaaaaaaaaaaa1'],
        'pinned': true,
        'archived': false,
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['tags'], ['tagaaaaaaaaaaa1']);
    });

    test('a note needs a title; a list needs a known type', () async {
      final noTitle = await a.client.post('/api/collections/notes/records', {
        ...sample('notes', a.id),
        'title': '',
      });
      expect(noTitle.status, 400, reason: '$noTitle');
      final badType = await a.client.post('/api/collections/lists/records', {
        ...sample('lists', a.id),
        'list_type': 'wishlist',
      });
      expect(badType.status, 400, reason: '$badType');
      for (final type in [
        'grocery', 'todo', 'packing', 'shopping', 'gift_ideas',
        'school_supplies', 'home_projects', 'travel', 'errands', 'custom',
        'outing_ideas',
      ]) {
        final ok = await a.client.post('/api/collections/lists/records', {
          ...sample('lists', a.id),
          'list_type': type,
        });
        expect(ok.status, 200, reason: '$type: $ok');
      }
    });

    test('a list item needs a valid list id and a name', () async {
      for (final fields in [
        {'list_id': ''},
        {'list_id': 'NOT-AN-ID'},
        {'name': ''},
      ]) {
        final res = await a.client.post('/api/collections/list_items/records', {
          ...sample('list_items', a.id),
          ...fields,
        });
        expect(res.status, 400, reason: '$fields: $res');
      }
      final full = await a.client.post('/api/collections/list_items/records', {
        ...sample('list_items', a.id),
        'quantity': '2 gallons',
        'checked': true,
        'notes': 'Whole',
        'sort_order': 1.5,
      });
      expect(full.status, 200, reason: '$full');
    });

    test('a list item can carry every Lists field', () async {
      final res = await a.client.post('/api/collections/list_items/records', {
        ...sample('list_items', a.id),
        'quantity': '2',
        'unit': 'lb',
        'category': 'Produce',
        'priority': 'high',
        'due_date': '2026-12-24',
        'assigned_person_id': 'personaaaaaaaa1',
        'source_type': 'recipe',
        'source_id': 'recipeaaaaaaaa1',
      });
      expect(res.status, 200, reason: '$res');
      expect((res.json['category'], res.json['source_type']), ('Produce', 'recipe'));
      for (final bad in [
        {'due_date': '2026-12-24T00:00:00Z'},
        {'priority': 'urgent'},
        {'source_type': 'event'},
        {'source_id': 'NOT-AN-ID'},
        {'assigned_person_id': 'x'},
      ]) {
        final r = await a.client.post('/api/collections/list_items/records', {
          ...sample('list_items', a.id),
          ...bad,
        });
        expect(r.status, 400, reason: '$bad: $r');
      }
    });

    test('an account has at most one active grocery list', () async {
      const records = '/api/collections/lists/records';
      final c = await TestUser.create(superuser, 'grocery-c');
      final d = await TestUser.create(superuser, 'grocery-d');
      addTearDown(() => c.delete(superuser));
      addTearDown(() => d.delete(superuser));
      final first = await c.client.post(records, {
        ...sample('lists', c.id),
        'is_active_grocery': true,
      });
      expect(first.status, 200, reason: '$first');
      final second = await c.client.post(records, {
        ...sample('lists', c.id),
        'name': 'Costco',
        'is_active_grocery': true,
      });
      expect(second.status, 400, reason: '$second');
      // Other grocery lists are fine, and so is another account's own.
      final plain = await c.client.post(records, {...sample('lists', c.id), 'name': 'Costco'});
      expect(plain.status, 200, reason: '$plain');
      final other = await d.client.post(records, {
        ...sample('lists', d.id),
        'is_active_grocery': true,
      });
      expect(other.status, 200, reason: '$other');
      // Once the first is deleted, another may take its place.
      final gone = await c.client.patch('$records/${first.json['id']}', {'deleted': true});
      expect(gone.status, 200, reason: '$gone');
      final again = await c.client.patch('$records/${plain.json['id']}', {
        'is_active_grocery': true,
      });
      expect(again.status, 200, reason: '$again');
    });

    test('a list can be a template', () async {
      final res = await a.client.post('/api/collections/lists/records', {
        ...sample('lists', a.id),
        'list_type': 'packing',
        'is_template': true,
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['is_template'], isTrue);
    });

    test('a task can carry reminder minutes', () async {
      final res = await a.client.post('/api/collections/tasks/records', {
        ...sample('tasks', a.id),
        'reminder_minutes': [0, 15],
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['reminder_minutes'], [0, 15]);
    });
  });

  group('weekly plans: what the server accepts', () {
    const records = '/api/collections/weekly_plans/records';

    test('a plan with three priorities, notes and a reflection', () async {
      final res = await a.client.post(records, {
        ...sample('weekly_plans', a.id),
        'top_priorities': [
          {'title': 'Q4 report', 'done': true},
          {'title': 'Book flights', 'done': false},
          {'title': 'Call Mom', 'done': false},
        ],
        'notes': 'Trash goes out Tuesday',
        'reflection': 'Good week.',
      });
      expect(res.status, 200, reason: '$res');
      expect((res.json['top_priorities']! as List).length, 3);
    });

    test('a plan needs its week as a plain date', () async {
      for (final week in ['', '2026-11-29T00:00:00Z', 'next week']) {
        final res = await a.client.post(records, {
          ...sample('weekly_plans', a.id),
          'week_start': week,
        });
        expect(res.status, 400, reason: '"$week": $res');
      }
    });
  });

  group('daily notes and day hours: what the server accepts', () {
    const records = '/api/collections/daily_notes/records';

    test('a day with an intention, notes and reminders for tomorrow', () async {
      final res = await a.client.post(records, {
        ...sample('daily_notes', a.id),
        'notes': 'Dentist moved to 3',
        'tomorrow_reminders': ['Bring the permission slip', 'Call Mom'],
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['tomorrow_reminders'], ['Bring the permission slip', 'Call Mom']);
    });

    test('a day needs its date as a plain date', () async {
      for (final date in ['', '2026-12-04T00:00:00Z', 'today']) {
        final res = await a.client.post(records, {
          ...sample('daily_notes', a.id),
          'date': date,
        });
        expect(res.status, 400, reason: '"$date": $res');
      }
    });

    test('the schedule hours are whole hours from 00:00 to 24:00', () async {
      const settings = '/api/collections/user_settings/records';
      final mine = (await a.client.get(settings)).json['items'] as List<Object?>;
      final row = mine.single! as Map<String, Object?>;
      expect((row['day_start'], row['day_end']), ('', ''), reason: 'unset is 6 AM to 10 PM');
      final path = '$settings/${row['id']}';
      for (final ok in [
        {'day_start': '06:00', 'day_end': '22:00'},
        {'day_start': '00:00', 'day_end': '24:00'},
        {'day_start': '', 'day_end': ''},
      ]) {
        final res = await a.client.patch(path, ok);
        expect(res.status, 200, reason: '$ok: $res');
      }
      for (final bad in [
        {'day_start': '6:00'},
        {'day_start': '06:30'},
        {'day_end': '25:00'},
      ]) {
        final res = await a.client.patch(path, bad);
        expect(res.status, 400, reason: '$bad: $res');
      }
    });
  });
}
