@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Each person owns their password: passwords set by a superuser are
/// temporary, users change their own, and changing it ends other sessions.
void main() {
  late Pb superuser;
  late TestUser user;

  String usersPath(String id) => '/api/collections/users/records/$id';

  setUp(() async {
    superuser = await Pb.superuser(PbConfig.load());
    user = await TestUser.create(superuser, 'pw');
  });

  tearDown(() => user.delete(superuser));

  Future<bool> flag() async =>
      (await superuser.get(usersPath(user.id))).json['password_change_required']
          as bool;

  test('a superuser-created account starts with a temporary password', () async {
    expect(await flag(), isTrue);
    final me = await user.client.get(usersPath(user.id));
    expect(me.json['password_change_required'], isTrue);
  });

  test('changing your own password clears the flag and signs out other '
      'sessions', () async {
    final otherDevice = await superuser.anonymous.signInAsUser(
      user.email,
      user.password,
    );
    final newPassword = TestUser.newPassword();

    final res = await user.client.patch(usersPath(user.id), {
      'oldPassword': user.password,
      'password': newPassword,
      'passwordConfirm': newPassword,
    });
    expect(res.status, 200, reason: '$res');
    expect(await flag(), isFalse);

    // Every existing token stops working, on this device and the others.
    final refresh = await otherDevice.post(
      '/api/collections/users/auth-refresh',
      {},
    );
    expect(refresh.status, 401, reason: '$refresh');
    expect(
      (await user.client.post('/api/collections/users/auth-refresh', {}))
          .status,
      401,
    );

    // The new password works; the old one doesn't.
    await superuser.anonymous.signInAsUser(user.email, newPassword);
    final old = await superuser.anonymous.post(
      '/api/collections/users/auth-with-password',
      {'identity': user.email, 'password': user.password},
    );
    expect(old.ok, isFalse);
  });

  test('changing your password needs the current one', () async {
    final newPassword = TestUser.newPassword();
    final res = await user.client.patch(usersPath(user.id), {
      'oldPassword': 'wrong-password-123',
      'password': newPassword,
      'passwordConfirm': newPassword,
    });
    expect(res.status, 400, reason: '$res');
    expect(await flag(), isTrue);
  });

  test('users cannot clear the flag without changing the password', () async {
    final res = await user.client.patch(usersPath(user.id), {
      'password_change_required': false,
    });
    expect(res.ok, isFalse, reason: '$res');
    expect(await flag(), isTrue);
  });

  test('a password reset by a superuser is temporary again', () async {
    final mine = TestUser.newPassword();
    await user.client.patch(usersPath(user.id), {
      'oldPassword': user.password,
      'password': mine,
      'passwordConfirm': mine,
    });
    expect(await flag(), isFalse);

    final temporary = TestUser.newPassword();
    final res = await superuser.patch(usersPath(user.id), {
      'password': temporary,
      'passwordConfirm': temporary,
    });
    expect(res.status, 200, reason: '$res');
    expect(await flag(), isTrue);
  });

  test('superuser edits that leave the password alone keep the flag', () async {
    final mine = TestUser.newPassword();
    await user.client.patch(usersPath(user.id), {
      'oldPassword': user.password,
      'password': mine,
      'passwordConfirm': mine,
    });
    await superuser.patch(usersPath(user.id), {'name': 'Renamed by admin'});
    expect(await flag(), isFalse);
  });

  test('a reset request does not reveal whether an account exists', () async {
    final anon = superuser.anonymous;
    final known = await anon.post(
      '/api/collections/users/request-password-reset',
      {'email': user.email},
    );
    final unknown = await anon.post(
      '/api/collections/users/request-password-reset',
      {'email': 'nobody-${DateTime.now().microsecondsSinceEpoch}@lifehub.test'},
    );
    expect(known.status, 204, reason: '$known');
    expect(unknown.status, 204, reason: '$unknown');
  });
}
