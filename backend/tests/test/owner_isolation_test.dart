@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// One account's data must never reach another account, or anyone signed out.
/// Uses sync_probe, which is built with the owned-collection convention.
void main() {
  const records = '/api/collections/sync_probe/records';

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String aRecordId;

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'a');
    b = await TestUser.create(superuser, 'b');
    final created = await a.client.post(records, {
      'owner': a.id,
      'title': 'A private note',
      'client_updated': DateTime.now().toUtc().toIso8601String(),
    });
    expect(created.status, 200, reason: '$created');
    aRecordId = created.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  /// The record as the server holds it, read with superuser rights.
  Future<Map<String, Object?>> stored() async {
    final res = await superuser.get('$records/$aRecordId');
    expect(res.status, 200, reason: '$res');
    return res.json;
  }

  group('the owner', () {
    test('sees their record in the list and by id', () async {
      final list = await a.client.get(records);
      expect(list.items.map((r) => r['id']), contains(aRecordId));
      expect(list.items.every((r) => r['owner'] == a.id), isTrue);

      final view = await a.client.get('$records/$aRecordId');
      expect(view.status, 200);
      expect(view.json['title'], 'A private note');
      expect(view.json['deleted'], isFalse);
    });

    test('can update and soft-delete their record', () async {
      final res = await a.client.patch('$records/$aRecordId', {
        'title': 'Edited by A',
        'deleted': true,
      });
      expect(res.status, 200, reason: '$res');
      expect((await stored())['deleted'], isTrue);
      await a.client.patch('$records/$aRecordId', {'deleted': false});
    });

    test('cannot hand their record to another user', () async {
      final res = await a.client.patch('$records/$aRecordId', {'owner': b.id});
      expect(res.ok, isFalse, reason: '$res');
      expect((await stored())['owner'], a.id);
    });

    test('cannot create a record without an owner', () async {
      final res = await a.client.post(records, {'title': 'No owner'});
      expect(res.ok, isFalse, reason: '$res');
    });

    test('can delete their own record', () async {
      final made = await a.client.post(records, {
        'owner': a.id,
        'title': 'Short-lived',
      });
      expect(made.status, 200, reason: '$made');
      final id = made.json['id']! as String;
      expect((await a.client.delete('$records/$id')).status, 204);
      expect((await superuser.get('$records/$id')).status, 404);
    });
  });

  group('another user', () {
    test('does not see the record in the list, even when filtering for it',
        () async {
      final plain = await b.client.get(records);
      expect(plain.status, 200);
      expect(plain.items.map((r) => r['id']), isNot(contains(aRecordId)));

      final filtered = await b.client.get(records, {
        'filter': 'owner = "${a.id}" || id = "$aRecordId"',
      });
      expect(filtered.status, 200);
      expect(filtered.items, isEmpty);
    });

    test('cannot view the record by id', () async {
      expect((await b.client.get('$records/$aRecordId')).status, 404);
    });

    test('cannot update the record', () async {
      final before = await stored();
      final res = await b.client.patch('$records/$aRecordId', {
        'title': 'Hacked by B',
      });
      expect(res.status, 404, reason: '$res');
      expect((await stored())['title'], before['title']);
    });

    test('cannot take over the record', () async {
      final res = await b.client.patch('$records/$aRecordId', {'owner': b.id});
      expect(res.status, 404, reason: '$res');
      expect((await stored())['owner'], a.id);
    });

    test('cannot delete the record', () async {
      expect((await b.client.delete('$records/$aRecordId')).status, 404);
      expect((await superuser.get('$records/$aRecordId')).status, 200);
    });

    test("cannot create a record in A's name", () async {
      final res = await b.client.post(records, {
        'owner': a.id,
        'title': 'Planted by B',
      });
      expect(res.ok, isFalse, reason: '$res');
      final planted = await superuser.get(records, {
        'filter': 'title = "Planted by B"',
      });
      expect(planted.items, isEmpty);
    });

    test('cannot see A in the users list or by id', () async {
      final list = await b.client.get('/api/collections/users/records');
      expect(list.items.map((u) => u['id']), [b.id]);
      expect(
        (await b.client.get('/api/collections/users/records/${a.id}')).status,
        404,
      );
    });

    test('cannot update or delete A', () async {
      final users = '/api/collections/users/records/${a.id}';
      expect((await b.client.patch(users, {'name': 'Renamed'})).status, 404);
      expect((await b.client.delete(users)).ok, isFalse);
      expect((await superuser.get(users)).json['name'], 'Test a');
    });
  });

  group('anonymous requests', () {
    late Pb anon;
    setUp(() => anon = superuser.anonymous);

    test('list nothing', () async {
      final probes = await anon.get(records);
      expect(probes.status, 200);
      expect(probes.items, isEmpty);
      final users = await anon.get('/api/collections/users/records');
      expect(users.status, 200);
      expect(users.items, isEmpty);
    });

    test('cannot view, create, update or delete', () async {
      expect((await anon.get('$records/$aRecordId')).status, 404);
      expect(
        (await anon.post(records, {'owner': a.id, 'title': 'Anon'})).ok,
        isFalse,
      );
      expect(
        (await anon.patch('$records/$aRecordId', {'title': 'Anon'})).ok,
        isFalse,
      );
      expect((await anon.delete('$records/$aRecordId')).ok, isFalse);
      expect((await stored())['title'], isNot('Anon'));
    });

    test('cannot sign up', () async {
      final res = await anon.post('/api/collections/users/records', {
        'email': 'signup-${DateTime.now().microsecondsSinceEpoch}@lifehub.test',
        'password': 'not-a-real-password-123',
        'passwordConfirm': 'not-a-real-password-123',
      });
      expect(res.ok, isFalse, reason: '$res');
    });
  });

  group('users', () {
    test('can update their own profile', () async {
      final res = await a.client.patch(
        '/api/collections/users/records/${a.id}',
        {'name': 'Alex'},
      );
      expect(res.status, 200, reason: '$res');
      expect(res.json['name'], 'Alex');
      await a.client.patch('/api/collections/users/records/${a.id}', {
        'name': 'Test a',
      });
    });

    test('cannot sign up others or delete themselves', () async {
      final signUp = await a.client.post('/api/collections/users/records', {
        'email': 'by-a-${DateTime.now().microsecondsSinceEpoch}@lifehub.test',
        'password': 'not-a-real-password-123',
        'passwordConfirm': 'not-a-real-password-123',
      });
      expect(signUp.ok, isFalse, reason: '$signUp');
      final del = await a.client.delete('/api/collections/users/records/${a.id}');
      expect(del.ok, isFalse, reason: '$del');
    });
  });
}
