@Tags(['server'])
library;

import 'dart:convert';

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 1.9: the settings record's new fields, and the profile photo, a
/// protected file only its owner can download.
void main() {
  const records = '/api/collections/user_settings/records';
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
    return res.json['token']! as String;
  }

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'settings-a');
    b = await TestUser.create(superuser, 'settings-b');
    final made = await a.client.post(records, {
      'owner': a.id,
      'client_updated': now(),
      'time_zone': 'America/Denver',
    });
    expect(made.status, 200, reason: '$made');
    id = made.json['id']! as String;
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('every setting is stored', () async {
    final res = await a.client.patch('$records/$id', {
      'client_updated': now(),
      'display_name': 'Sam',
      'date_format': 'dmy',
      'default_calendar_view': 'weekly',
      'default_reminder_minutes': [15, 60],
      'theme_mode': 'dark',
      'font_size': 'large',
      'weather_city': 'Denver, Colorado, United States',
      'weather_lat': 39.73915,
      'weather_lon': -104.9847,
      'notifications': {'task': true, 'event': false, 'daily_planning': true},
      'dashboard_layout': {'cards': <Object?>[]},
      'privacy_mode': true,
      'dashboard_quote': 'Plan it. Do it.',
    });
    expect(res.status, 200, reason: '$res');
    expect(res.json['default_reminder_minutes'], [15, 60]);
    expect(res.json['dashboard_quote'], 'Plan it. Do it.');
    expect(res.json['notifications'], {'task': true, 'event': false, 'daily_planning': true});
    expect((res.json['theme_mode'], res.json['font_size'], res.json['privacy_mode']), (
      'dark',
      'large',
      true,
    ));
  });

  for (final (field, value) in [
    ('date_format', 'dd/mm'),
    ('default_calendar_view', 'yearly'),
    ('theme_mode', 'blue'),
    ('font_size', 'huge'),
    ('weather_lat', 91),
    ('weather_lon', -181),
    ('dashboard_quote', 'x' * 301),
  ]) {
    test('refuses $field = $value', () async {
      final res = await a.client.patch('$records/$id', {'client_updated': now(), field: value});
      expect(res.status, 400, reason: '$res');
    });
  }

  group('the profile photo', () {
    late String fileName;

    setUpAll(() async {
      final res = await a.client.upload(
        'PATCH',
        '$records/$id',
        {'client_updated': now()},
        fileField: 'avatar',
        fileName: 'me.png',
        bytes: png,
      );
      expect(res.status, 200, reason: '$res');
      fileName = res.json['avatar']! as String;
      expect(fileName, isNotEmpty);
    });

    String url() => '/api/files/user_settings/$id/$fileName';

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
        fileField: 'avatar',
        fileName: 'me.png',
        bytes: utf8.encode('not really a picture'),
      );
      expect(text.status, 400, reason: '$text');
      final big = await a.client.upload(
        'PATCH',
        '$records/$id',
        {'client_updated': now()},
        fileField: 'avatar',
        fileName: 'big.png',
        bytes: [...png, ...List<int>.filled(5 * 1024 * 1024, 0)],
      );
      expect(big.status, 400, reason: '$big');
    });
  });
}
