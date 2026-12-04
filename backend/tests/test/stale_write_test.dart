@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// The sync conflict rule (pb_hooks/stale_write.pb.js): an update carrying
/// an older client_updated than the server's copy is refused with 409, so
/// the newer edit always wins, whichever device sends first.
void main() {
  const records = '/api/collections/sync_probe/records';

  late Pb superuser;
  late TestUser user;
  late String id;

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    user = await TestUser.create(superuser, 'stale');
  });

  tearDownAll(() => user.delete(superuser));

  setUp(() async {
    final created = await user.client.post(records, {
      'owner': user.id,
      'title': 'Made at 10:00',
      'client_updated': '2026-12-01 10:00:00.000Z',
    });
    expect(created.status, 200, reason: '$created');
    id = created.json['id']! as String;
  });

  Future<Map<String, Object?>> stored() async =>
      (await superuser.get('$records/$id')).json;

  test('a newer change is accepted', () async {
    final res = await user.client.patch('$records/$id', {
      'title': 'Made at 10:05',
      'client_updated': '2026-12-01 10:05:00.000Z',
    });
    expect(res.status, 200, reason: '$res');
    expect((await stored())['title'], 'Made at 10:05');
  });

  test('an older change is refused with 409 and changes nothing', () async {
    final res = await user.client.patch('$records/$id', {
      'title': 'Made at 09:59',
      'client_updated': '2026-12-01 09:59:00.000Z',
    });
    expect(res.status, 409, reason: '$res');
    expect((await stored())['title'], 'Made at 10:00');
  });

  test('one millisecond older is still refused', () async {
    final res = await user.client.patch('$records/$id', {
      'title': 'Just before',
      'client_updated': '2026-12-01 09:59:59.999Z',
    });
    expect(res.status, 409, reason: '$res');
  });

  test('the same change sent again (equal time) is accepted', () async {
    final res = await user.client.patch('$records/$id', {
      'title': 'Made at 10:00',
      'client_updated': '2026-12-01 10:00:00.000Z',
    });
    expect(res.status, 200, reason: '$res');
  });

  test('a soft delete follows the same rule', () async {
    final old = await user.client.patch('$records/$id', {
      'deleted': true,
      'client_updated': '2026-12-01 09:00:00.000Z',
    });
    expect(old.status, 409, reason: '$old');
    expect((await stored())['deleted'], isFalse);

    final newer = await user.client.patch('$records/$id', {
      'deleted': true,
      'client_updated': '2026-12-01 11:00:00.000Z',
    });
    expect(newer.status, 200, reason: '$newer');
    expect((await stored())['deleted'], isTrue);
  });

  test('superusers (admin repairs) are not held to it', () async {
    final res = await superuser.patch('$records/$id', {
      'title': 'Fixed by admin',
      'client_updated': '2026-01-01 00:00:00.000Z',
    });
    expect(res.status, 200, reason: '$res');
  });
}
