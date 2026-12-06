@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 2.3: school information on a profile and the outing ideas list type.
void main() {
  const members = '/api/collections/family_members/records';
  const lists = '/api/collections/lists/records';

  late Pb superuser;
  late TestUser a;
  late TestUser b;

  String now() => DateTime.now().toUtc().toIso8601String();

  Future<PbResponse> create(TestUser user, String records, Map<String, Object?> fields) =>
      user.client.post(records, {'owner': user.id, 'client_updated': now(), ...fields});

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'hub-a');
    b = await TestUser.create(superuser, 'hub-b');
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('a profile stores its school information, private to its owner', () async {
    final info = {
      'teacher': 'Ms. Rivera',
      'room': '12',
      'phone': '555-0142',
      'hours': '8:15 – 3:05',
      'notes': 'Library on Tuesdays',
    };
    final made = await create(a, members, {'name': 'Corbin', 'school_info': info});
    expect(made.status, 200, reason: '$made');
    expect(made.json['school_info'], info);
    final id = made.json['id']! as String;
    expect((await b.client.get('$members/$id')).status, 404);
  });

  test('outing ideas is a list type', () async {
    final made = await create(a, lists, {'name': 'Outing ideas', 'list_type': 'outing_ideas'});
    expect(made.status, 200, reason: '$made');
    expect(made.json['list_type'], 'outing_ideas');
  });
}
