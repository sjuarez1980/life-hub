@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 2.2: activity seasons, event types, events made from a season,
/// and birthday reminders.
void main() {
  const activities = '/api/collections/activities/records';
  const events = '/api/collections/events/records';
  const members = '/api/collections/family_members/records';

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String activityId;

  String now() => DateTime.now().toUtc().toIso8601String();

  Future<PbResponse> create(TestUser user, String records, Map<String, Object?> fields) =>
      user.client.post(records, {'owner': user.id, 'client_updated': now(), ...fields});

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'season-a');
    b = await TestUser.create(superuser, 'season-b');
    final made = await create(a, activities, {
      'name': 'Baseball',
      'season_start': '2027-03-01',
      'season_end': '2027-05-31',
    });
    expect(made.status, 200, reason: '$made');
    activityId = made.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('every activity field is stored', () async {
    final schedule = [
      {
        'id': 'slot1',
        'kind': 'practice',
        'days': ['TU', 'TH'],
        'start_time': '17:30',
        'end_time': '19:00',
        'location': 'Field 3',
        'event_id': 'abcdefghij12345',
      },
    ];
    final coach = {'name': 'Coach Lee', 'role': 'Head coach', 'phone': '555-0100'};
    final res = await a.client.patch('$activities/$activityId', {
      'client_updated': now(),
      'person_id': 'abcdefghij12345',
      'schedule': schedule,
      'location': 'Pine Park',
      'coach': coach,
      'notes': 'Bring water.',
      'category': 'abcdefghij12345',
      'reminder_minutes': [60],
      'packing_list_id': 'abcdefghij12345',
    });
    expect(res.status, 200, reason: '$res');
    final r = res.json;
    expect(r['schedule'], schedule);
    expect(r['coach'], coach);
    expect(r['reminder_minutes'], [60]);
    expect(
      (r['person_id'], r['location'], r['notes'], r['packing_list_id']),
      ('abcdefghij12345', 'Pine Park', 'Bring water.', 'abcdefghij12345'),
    );
  });

  test('a name and plain-date season are required', () async {
    expect((await create(a, activities, {'season_start': '2027-03-01', 'season_end': '2027-05-31'})).status, 400);
    expect((await create(a, activities, {'name': 'Swim'})).status, 400);
    expect(
      (await create(a, activities, {
        'name': 'Swim',
        'season_start': '2027-03-01T00:00:00Z',
        'season_end': '2027-05-31',
      })).status,
      400,
    );
  });

  test("another account can't see or change an activity", () async {
    final list = await b.client.get(activities);
    expect(list.items.map((r) => r['id']), isNot(contains(activityId)));
    expect((await b.client.get('$activities/$activityId')).status, 404);
    final changed = await b.client.patch('$activities/$activityId', {'client_updated': now(), 'name': 'X'});
    expect(changed.status, 404);
  });

  test('events take a type and can be linked to an activity', () async {
    final res = await create(a, events, {
      'title': 'Baseball practice',
      'start_date': '2027-03-02',
      'event_type': 'practice',
      'linked_type': 'activity',
      'linked_id': activityId,
      'recurrence': 'FREQ=WEEKLY;BYDAY=TU,TH;UNTIL=20270531',
    });
    expect(res.status, 200, reason: '$res');
    expect((res.json['event_type'], res.json['linked_type']), ('practice', 'activity'));
    final bad = await create(a, events, {
      'title': 'Party',
      'start_date': '2027-03-02',
      'event_type': 'party',
    });
    expect(bad.status, 400);
  });

  test('a family member keeps a birthday reminder', () async {
    final res = await create(a, members, {'name': 'Corbin', 'birthday_reminder': 1440});
    expect(res.status, 200, reason: '$res');
    expect(res.json['birthday_reminder'], 1440);
    expect((await create(a, members, {'name': 'Avery', 'birthday_reminder': -5})).status, 400);
  });
}
