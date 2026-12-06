@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 2.5: home maintenance items, their history and receipts.
void main() {
  const items = '/api/collections/maintenance_items/records';
  const logs = '/api/collections/maintenance_logs/records';
  const receipts = '/api/collections/maintenance_receipts/records';
  final receipt = List<int>.generate(1024, (i) => i % 251);

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String itemId;

  String now() => DateTime.now().toUtc().toIso8601String();

  Future<PbResponse> create(TestUser user, String records, Map<String, Object?> fields) =>
      user.client.post(records, {'owner': user.id, 'client_updated': now(), ...fields});

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'upkeep-a');
    b = await TestUser.create(superuser, 'upkeep-b');
    final made = await create(a, items, {
      'name': 'Furnace filter',
      'interval_count': 3,
      'interval_unit': 'months',
    });
    expect(made.status, 200, reason: '$made');
    itemId = made.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('every item field is stored', () async {
    final res = await a.client.patch('$items/$itemId', {
      'client_updated': now(),
      'last_completed': '2027-01-10',
      'next_due': '2027-04-10',
      'provider_name': 'Front Range Heating',
      'provider_phone': '303-555-0100',
      'notes': '16x25x1 MERV 11',
      'starter_key': 'furnace_filter',
    });
    expect(res.status, 200, reason: '$res');
    expect(
      (res.json['last_completed'], res.json['next_due'], res.json['provider_phone']),
      ('2027-01-10', '2027-04-10', '303-555-0100'),
    );
  });

  test('the server checks names, intervals and dates', () async {
    for (final (fields, why) in [
      (<String, Object?>{'name': '', 'interval_count': 1, 'interval_unit': 'years'}, 'no name'),
      ({'name': 'Gutters', 'interval_count': 0, 'interval_unit': 'years'}, 'zero interval'),
      ({'name': 'Gutters', 'interval_count': 1.5, 'interval_unit': 'years'}, 'part interval'),
      ({'name': 'Gutters', 'interval_count': 1, 'interval_unit': 'fortnights'}, 'unknown unit'),
      (
        {'name': 'Gutters', 'interval_count': 1, 'interval_unit': 'years', 'next_due': 'soon'},
        'date',
      ),
    ]) {
      final res = await create(a, items, fields);
      expect(res.status, 400, reason: '$why: $res');
    }
    for (final unit in ['days', 'weeks', 'months', 'years']) {
      final res = await create(a, items, {'name': 'X', 'interval_count': 2, 'interval_unit': unit});
      expect(res.status, 200, reason: '$unit: $res');
    }
  });

  test('history entries keep their date, cost and notes', () async {
    final made = await create(a, logs, {
      'item_id': itemId,
      'date': '2027-01-10',
      'cost_cents': 2499,
      'notes': 'Two-pack',
    });
    expect(made.status, 200, reason: '$made');
    expect((made.json['date'], made.json['cost_cents']), ('2027-01-10', 2499));
    for (final (fields, why) in [
      (<String, Object?>{'item_id': itemId}, 'no date'),
      ({'item_id': itemId, 'date': '2027-01-10', 'cost_cents': -1}, 'negative cost'),
      ({'item_id': itemId, 'date': '2027-01-10', 'cost_cents': 1.5}, 'part cent'),
      ({'date': '2027-01-10'}, 'no item'),
    ]) {
      final res = await create(a, logs, fields);
      expect(res.status, 400, reason: '$why: $res');
    }
  });

  test("another account can't see or change an item or its history", () async {
    expect((await b.client.get('$items/$itemId')).status, 404);
    final changed = await b.client.patch('$items/$itemId', {
      'client_updated': now(),
      'name': 'Mine now',
    });
    expect(changed.status, 404);
    final log = await create(a, logs, {'item_id': itemId, 'date': '2027-02-01'});
    expect((await b.client.get('$logs/${log.json['id']}')).status, 404);
  });

  test('a receipt is a protected file, removed when it is deleted', () async {
    final log = await create(a, logs, {'item_id': itemId, 'date': '2027-03-01'});
    final made = await a.client.upload(
      'POST',
      receipts,
      {
        'owner': a.id,
        'client_updated': now(),
        'item_id': itemId,
        'log_id': log.json['id']! as String,
        'name': 'receipt.png',
        'mime_type': 'image/png',
        'size': '${receipt.length}',
      },
      fileField: 'file',
      fileName: 'receipt.png',
      bytes: receipt,
    );
    expect(made.status, 200, reason: '$made');
    final id = made.json['id']! as String;
    final file = made.json['file']! as String;
    expect(file, isNotEmpty);
    expect(made.json['log_id'], log.json['id']);
    final (anonymous, _) = await a.client.anonymous.download(
      '/api/files/maintenance_receipts/$id/$file',
    );
    expect(anonymous, isNot(200));
    expect((await b.client.get('$receipts/$id')).status, 404);

    final badLog = await create(a, receipts, {
      'item_id': itemId,
      'log_id': 'not an id',
      'name': 'x.png',
    });
    expect(badLog.status, 400, reason: '$badLog');

    final deleted = await a.client.patch('$receipts/$id', {
      'deleted': true,
      'client_updated': now(),
    });
    expect(deleted.status, 200, reason: '$deleted');
    expect(deleted.json['file'], '');
  });
}
