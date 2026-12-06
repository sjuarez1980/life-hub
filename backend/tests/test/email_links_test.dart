@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Step 1.11: emailed links open the web app's pages, never the admin
/// screen (which is blocked from outside the home network).
void main() {
  late Pb superuser;

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
  });

  test('reset and email-change emails link to the web app', () async {
    final res = await superuser.get('/api/collections/users');
    expect(res.status, 200, reason: '$res');
    final reset = res.json['resetPasswordTemplate'] as Map<String, Object?>;
    final change = res.json['confirmEmailChangeTemplate'] as Map<String, Object?>;

    expect(reset['body'], contains('{APP_URL}/reset-password/{TOKEN}'));
    expect(change['body'], contains('{APP_URL}/confirm-email/{TOKEN}'));
    for (final body in [reset['body'], change['body']]) {
      expect(body, isNot(contains('/_/')));
    }
    expect(reset['subject'], 'Choose your password for {APP_NAME}');
  });
}
