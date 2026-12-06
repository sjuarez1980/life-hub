@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 2.6: household routines, their completions, and the inventory.
void main() {
  const routines = '/api/collections/routines/records';
  const completions = '/api/collections/routine_completions/records';
  const inventory = '/api/collections/inventory_items/records';
  const settings = '/api/collections/user_settings/records';
  final receipt = List<int>.generate(1024, (i) => i % 251);

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String routineId;

  String now() => DateTime.now().toUtc().toIso8601String();

  Future<PbResponse> create(TestUser user, String records, Map<String, Object?> fields) =>
      user.client.post(records, {'owner': user.id, 'client_updated': now(), ...fields});

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'chores-a');
    b = await TestUser.create(superuser, 'chores-b');
    final made = await create(a, routines, {
      'name': 'Take out trash',
      'frequency': 'weekly',
      'days': [1, 4],
    });
    expect(made.status, 200, reason: '$made');
    routineId = made.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('every routine field is stored', () async {
    final res = await a.client.patch('$routines/$routineId', {
      'client_updated': now(),
      'area': 'Garage',
      'day_of_month': 15,
      'seasons': ['spring', 'fall'],
      'person_id': 'abcdefghij12345',
      'notes': 'Recycling on Thursdays',
      'sort_order': 2,
    });
    expect(res.status, 200, reason: '$res');
    expect(res.json['days'], [1, 4]);
    expect(res.json['seasons'], ['spring', 'fall']);
    expect((res.json['day_of_month'], res.json['person_id']), (15, 'abcdefghij12345'));
  });

  test('the server checks names, frequencies, days of the month and people', () async {
    for (final (fields, why) in [
      (<String, Object?>{'name': '', 'frequency': 'daily'}, 'no name'),
      ({'name': 'Dishes', 'frequency': 'hourly'}, 'unknown frequency'),
      ({'name': 'Dishes'}, 'no frequency'),
      ({'name': 'Bills', 'frequency': 'monthly', 'day_of_month': 32}, 'day 32'),
      ({'name': 'Dishes', 'frequency': 'daily', 'person_id': 'Corbin'}, 'person'),
    ]) {
      final res = await create(a, routines, fields);
      expect(res.status, 400, reason: '$why: $res');
    }
    for (final f in ['daily', 'weekly', 'monthly', 'seasonal']) {
      final res = await create(a, routines, {'name': 'X', 'frequency': f});
      expect(res.status, 200, reason: '$f: $res');
    }
  });

  test('completions keep their day; another account sees none of it', () async {
    final done = await create(a, completions, {'routine_id': routineId, 'date': '2026-12-07'});
    expect(done.status, 200, reason: '$done');
    expect(done.json['date'], '2026-12-07');
    for (final (fields, why) in [
      (<String, Object?>{'routine_id': routineId}, 'no date'),
      ({'routine_id': routineId, 'date': 'Monday'}, 'bad date'),
      ({'date': '2026-12-07'}, 'no routine'),
    ]) {
      final res = await create(a, completions, fields);
      expect(res.status, 400, reason: '$why: $res');
    }
    expect((await b.client.get('$routines/$routineId')).status, 404);
    expect((await b.client.get('$completions/${done.json['id']}')).status, 404);
    final changed = await b.client.patch('$routines/$routineId', {
      'client_updated': now(),
      'name': 'Mine now',
    });
    expect(changed.status, 404);
  });

  test('inventory items keep every field and check money, counts and dates', () async {
    final made = await create(a, inventory, {
      'name': 'Dishwasher',
      'location': 'Kitchen',
      'quantity': 1,
      'purchase_date': '2025-06-01',
      'price_cents': 89900,
      'warranty_end': '2027-06-01',
      'notes': 'Model DW80',
    });
    expect(made.status, 200, reason: '$made');
    expect(
      (made.json['price_cents'], made.json['warranty_end'], made.json['quantity']),
      (89900, '2027-06-01', 1),
    );
    for (final (fields, why) in [
      (<String, Object?>{'name': ''}, 'no name'),
      ({'name': 'TV', 'price_cents': -1}, 'negative price'),
      ({'name': 'TV', 'price_cents': 9.5}, 'part cent'),
      ({'name': 'TV', 'quantity': -1}, 'negative count'),
      ({'name': 'TV', 'warranty_end': 'next year'}, 'bad date'),
    ]) {
      final res = await create(a, inventory, fields);
      expect(res.status, 400, reason: '$why: $res');
    }
    expect((await b.client.get('$inventory/${made.json['id']}')).status, 404);
  });

  test('an inventory receipt is a protected file, removed when the item is deleted', () async {
    final made = await a.client.upload(
      'POST',
      inventory,
      {
        'owner': a.id,
        'client_updated': now(),
        'name': 'Furnace',
        'receipt_name': 'invoice.png',
        'receipt_type': 'image/png',
      },
      fileField: 'receipt',
      fileName: 'invoice.png',
      bytes: receipt,
    );
    expect(made.status, 200, reason: '$made');
    final id = made.json['id']! as String;
    final file = made.json['receipt']! as String;
    expect(file, isNotEmpty);
    final (anonymous, _) = await a.client.anonymous.download(
      '/api/files/inventory_items/$id/$file',
    );
    expect(anonymous, isNot(200));
    final deleted = await a.client.patch('$inventory/$id', {
      'deleted': true,
      'client_updated': now(),
    });
    expect(deleted.status, 200, reason: '$deleted');
    expect(deleted.json['receipt'], '');
  });

  test('settings keep whether the inventory is shown', () async {
    final made = await create(a, settings, {'show_inventory': true});
    expect(made.status, 200, reason: '$made');
    expect(made.json['show_inventory'], isTrue);
  });
}
