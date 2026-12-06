@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 2.4: home projects, their photos, and subtasks.
void main() {
  const projects = '/api/collections/home_projects/records';
  const photos = '/api/collections/project_photos/records';
  const tasks = '/api/collections/tasks/records';
  final photo = List<int>.generate(2048, (i) => i % 251);

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String projectId;

  String now() => DateTime.now().toUtc().toIso8601String();

  Future<PbResponse> create(TestUser user, String records, Map<String, Object?> fields) =>
      user.client.post(records, {'owner': user.id, 'client_updated': now(), ...fields});

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'home-a');
    b = await TestUser.create(superuser, 'home-b');
    final made = await create(a, projects, {
      'name': 'Kitchen refresh',
      'priority': 'medium',
      'status': 'planned',
    });
    expect(made.status, 200, reason: '$made');
    projectId = made.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('every project field is stored', () async {
    final res = await a.client.patch('$projects/$projectId', {
      'client_updated': now(),
      'area': 'Kitchen',
      'description': 'Paint and new hardware',
      'budget_cents': 125000,
      'start_date': '2027-03-01',
      'target_date': '2027-04-15',
      'status': 'in_progress',
      'notes': 'Pick colors first',
      'materials_list_id': 'abcdefghij12345',
      'sort_order': 2,
    });
    expect(res.status, 200, reason: '$res');
    expect(
      (res.json['area'], res.json['budget_cents'], res.json['target_date'], res.json['status']),
      ('Kitchen', 125000, '2027-04-15', 'in_progress'),
    );
  });

  test('the server checks names, statuses, priorities, money and dates', () async {
    for (final (fields, why) in [
      (<String, Object?>{'name': '', 'priority': 'none', 'status': 'idea'}, 'no name'),
      ({'name': 'Deck', 'priority': 'none', 'status': 'someday'}, 'unknown status'),
      ({'name': 'Deck', 'priority': 'urgent', 'status': 'idea'}, 'unknown priority'),
      ({'name': 'Deck', 'priority': 'none', 'status': 'idea', 'budget_cents': -1}, 'negative'),
      ({'name': 'Deck', 'priority': 'none', 'status': 'idea', 'budget_cents': 10.5}, 'part cent'),
      ({'name': 'Deck', 'priority': 'none', 'status': 'idea', 'start_date': '3/1/2027'}, 'date'),
    ]) {
      final res = await create(a, projects, fields);
      expect(res.status, 400, reason: '$why: $res');
    }
    for (final status in ['idea', 'planned', 'in_progress', 'on_hold', 'done']) {
      final res = await create(a, projects, {'name': 'Deck', 'priority': 'none', 'status': status});
      expect(res.status, 200, reason: '$status: $res');
    }
  });

  test("another account can't see or change a project", () async {
    expect((await b.client.get('$projects/$projectId')).status, 404);
    final changed = await b.client.patch('$projects/$projectId', {
      'client_updated': now(),
      'name': 'Mine now',
    });
    expect(changed.status, 404);
  });

  test('a photo is a protected file with a before/after label', () async {
    final made = await a.client.upload(
      'POST',
      photos,
      {
        'owner': a.id,
        'client_updated': now(),
        'project_id': projectId,
        'label': 'before',
        'name': 'kitchen.png',
        'mime_type': 'image/png',
        'size': '${photo.length}',
      },
      fileField: 'file',
      fileName: 'kitchen.png',
      bytes: photo,
    );
    expect(made.status, 200, reason: '$made');
    final id = made.json['id']! as String;
    final file = made.json['file']! as String;
    expect(file, isNotEmpty);
    final url = '/api/files/project_photos/$id/$file';
    final (anonymous, _) = await a.client.anonymous.download(url);
    expect(anonymous, isNot(200));
    expect((await b.client.get('$photos/$id')).status, 404);

    final badLabel = await create(a, photos, {
      'project_id': projectId,
      'label': 'during',
      'name': 'x.png',
    });
    expect(badLabel.status, 400, reason: '$badLabel');

    final deleted = await a.client.patch('$photos/$id', {'deleted': true, 'client_updated': now()});
    expect(deleted.status, 200, reason: '$deleted');
    expect(deleted.json['file'], '');
  });

  test('a subtask stores its parent task', () async {
    final parent = await create(a, tasks, {
      'title': 'Paint',
      'priority': 'none',
      'status': 'not_started',
      'section': 'home',
      'project_id': projectId,
    });
    expect(parent.status, 200, reason: '$parent');
    final child = await create(a, tasks, {
      'title': 'Buy rollers',
      'priority': 'none',
      'status': 'not_started',
      'section': 'home',
      'project_id': projectId,
      'parent_task_id': parent.json['id'],
    });
    expect(child.status, 200, reason: '$child');
    expect(child.json['parent_task_id'], parent.json['id']);
    final bad = await create(a, tasks, {
      'title': 'Odd',
      'priority': 'none',
      'status': 'not_started',
      'parent_task_id': 'not an id',
    });
    expect(bad.status, 400, reason: '$bad');
  });
}
