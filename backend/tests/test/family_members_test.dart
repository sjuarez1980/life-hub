@Tags(['server'])
library;

import 'dart:convert';

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 2.1: family member profiles. Every field is stored, the record is
/// private to its account, and the photo is a protected image only its
/// owner can download (and it goes when the member is deleted).
void main() {
  const records = '/api/collections/family_members/records';
  // A 1×1 PNG: the server checks that a photo really is an image.
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String id;

  String now() => DateTime.now().toUtc().toIso8601String();

  Future<String> fileToken(TestUser user) async {
    final res = await user.client.post('/api/files/token', {});
    expect(res.status, 200, reason: '$res');
    return res.json['token']! as String;
  }

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'family-a');
    b = await TestUser.create(superuser, 'family-b');
    final made = await a.client.post(records, {
      'owner': a.id,
      'client_updated': now(),
      'name': 'Corbin',
    });
    expect(made.status, 200, reason: '$made');
    id = made.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('every field is stored', () async {
    final contacts = [
      {'name': 'Coach Lee', 'role': 'Soccer coach', 'phone': '555-0100'},
    ];
    final res = await a.client.patch('$records/$id', {
      'client_updated': now(),
      'nickname': 'Boob',
      'birthday': '2016-03-09',
      'show_age': true,
      'grade': '4th',
      'school': 'Pine Elementary',
      'color': 'sports',
      'activities': ['Soccer', 'Piano'],
      'interests': 'Dinosaurs, Lego',
      'contacts': contacts,
      'notes': 'Allergic to peanuts.',
      'sort_order': 2,
      'dashboard_fields': ['photo', 'activities', 'grade'],
    });
    expect(res.status, 200, reason: '$res');
    final r = res.json;
    expect(
      (r['nickname'], r['birthday'], r['show_age'], r['grade'], r['school'], r['color']),
      ('Boob', '2016-03-09', true, '4th', 'Pine Elementary', 'sports'),
    );
    expect(r['activities'], ['Soccer', 'Piano']);
    expect(r['contacts'], contacts);
    expect(r['dashboard_fields'], ['photo', 'activities', 'grade']);
    expect((r['interests'], r['notes'], r['sort_order']), ('Dinosaurs, Lego', 'Allergic to peanuts.', 2));
  });

  test('a name is required, a birthday is a plain date, a color is a name', () async {
    Future<int> create(Map<String, Object?> fields) async => (await a.client.post(records, {
      'owner': a.id,
      'client_updated': now(),
      ...fields,
    })).status;
    expect(await create({}), 400);
    expect(await create({'name': 'Avery', 'birthday': '2016-03-09T00:00:00Z'}), 400);
    expect(await create({'name': 'Avery', 'color': '#ff0000'}), 400);
  });

  test("another account can't see or change a family member", () async {
    final list = await b.client.get(records);
    expect(list.items.map((r) => r['id']), isNot(contains(id)));
    expect((await b.client.get('$records/$id')).status, 404);
    final changed = await b.client.patch('$records/$id', {'client_updated': now(), 'name': 'X'});
    expect(changed.status, 404);
    final made = await b.client.post(records, {
      'owner': a.id,
      'client_updated': now(),
      'name': 'Planted',
    });
    expect(made.status, isNot(200), reason: 'records are only created for yourself');
  });

  group('the photo', () {
    late String fileName;

    setUpAll(() async {
      final res = await a.client.upload(
        'PATCH',
        '$records/$id',
        {'client_updated': now()},
        fileField: 'photo',
        fileName: 'corbin.png',
        bytes: png,
      );
      expect(res.status, 200, reason: '$res');
      fileName = res.json['photo']! as String;
      expect(fileName, isNotEmpty);
    });

    String url() => '/api/files/family_members/$id/$fileName';

    test('the owner downloads it with their file token', () async {
      final (status, bytes) = await a.client.anonymous.download(url(), {
        'token': await fileToken(a),
      });
      expect(status, 200);
      expect(bytes, png);
    });

    test('no token, or another account, gets nothing', () async {
      final (anonymous, _) = await a.client.anonymous.download(url());
      expect(anonymous, isNot(200));
      final (signedIn, _) = await a.client.download(url());
      expect(signedIn, isNot(200), reason: 'protected files need a file token');
      final (other, _) = await b.client.anonymous.download(url(), {
        'token': await fileToken(b),
      });
      expect(other, isNot(200));
    });

    test('a file that is not an image, or over 5 MB, is refused', () async {
      final text = await a.client.upload(
        'PATCH',
        '$records/$id',
        {'client_updated': now()},
        fileField: 'photo',
        fileName: 'corbin.png',
        bytes: utf8.encode('not really a picture'),
      );
      expect(text.status, 400, reason: '$text');
      final big = await a.client.upload(
        'PATCH',
        '$records/$id',
        {'client_updated': now()},
        fileField: 'photo',
        fileName: 'big.png',
        bytes: [...png, ...List<int>.filled(5 * 1024 * 1024, 0)],
      );
      expect(big.status, 400, reason: '$big');
    });

    test('a deleted family member loses the photo', () async {
      final res = await a.client.patch('$records/$id', {
        'deleted': true,
        'client_updated': now(),
      });
      expect(res.status, 200, reason: '$res');
      expect(res.json['photo'], '');
      final (status, _) = await a.client.anonymous.download(url(), {
        'token': await fileToken(a),
      });
      expect(status, isNot(200));
    });
  });
}
