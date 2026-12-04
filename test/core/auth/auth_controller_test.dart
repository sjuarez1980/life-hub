import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../helpers/fake_pocketbase.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late FakeServer server;
  late InMemoryAuthPrefs prefs;
  late InMemorySessionStorage sessions;
  late FakeLocalData localData;

  setUp(() {
    server = FakeServer();
    prefs = InMemoryAuthPrefs();
    sessions = InMemorySessionStorage();
    localData = FakeLocalData();
  });

  AuthController make({
    AppEnvironment environment = const AppEnvironment(
      isWeb: false,
      isDebug: true,
    ),
    Duration refreshInterval = const Duration(hours: 6),
  }) {
    final auth = fakeAuth(
      server: server,
      prefs: prefs,
      sessions: sessions,
      localData: localData,
      environment: environment,
      refreshInterval: refreshInterval,
    );
    addTearDown(auth.dispose);
    return auth;
  }

  Future<AuthController> signedIn({RecordModel? user}) async {
    final auth = make();
    await auth.init();
    server.acceptSignIn(user ?? testUser());
    await auth.signIn(
      serverUrl: testServer,
      email: 'alex@example.com',
      password: 'correct-horse',
    );
    return auth;
  }

  group('first launch', () {
    test('starts on the welcome choice without touching the network', () async {
      final auth = make();
      await auth.init();
      expect(auth.state, isA<ChoosingMode>());
      expect(server.clients, isEmpty);
    });
  });

  group('device-only mode', () {
    test('gets a local profile id in PocketBase format, with no server', () async {
      final auth = make();
      await auth.init();
      await auth.chooseDeviceOnly();

      final state = auth.state as DeviceOnly;
      expect(state.profileId, matches(RegExp(r'^[a-z0-9]{15}$')));
      expect(state.ownerId, state.profileId);
      expect(prefs.mode, AppMode.deviceOnly);
      expect(server.clients, isEmpty);
    });

    test('keeps the same profile id across launches', () async {
      final first = make();
      await first.init();
      await first.chooseDeviceOnly();
      final id = (first.state as DeviceOnly).profileId;

      final second = make();
      await second.init();
      expect((second.state as DeviceOnly).profileId, id);
      expect(server.clients, isEmpty);
    });

    test('is not offered on the web', () async {
      final auth = make(environment: const AppEnvironment(isWeb: true, isDebug: true));
      await auth.init();
      expect(auth.chooseDeviceOnly, throwsStateError);

      prefs
        ..mode = AppMode.deviceOnly
        ..deviceProfileId = 'abcdefghij12345';
      final again = make(environment: const AppEnvironment(isWeb: true, isDebug: true));
      await again.init();
      expect(again.state, isA<ChoosingMode>());
    });
  });

  group('signing in', () {
    test('a correct password signs in and remembers the session', () async {
      final auth = await signedIn();

      final state = auth.state as SignedIn;
      expect(state.account.id, 'user00000000001');
      expect(state.account.email, 'alex@example.com');
      expect(state.account.serverUrl, testServer);
      expect(state.ownerId, 'user00000000001');
      expect(prefs.mode, AppMode.server);
      expect(prefs.serverUrl, testServer);
      expect(prefs.lastUserId, 'user00000000001');
      expect(server.clients.single.$1, testServer);

      await pumpEventQueue();
      final saved = jsonDecode(sessions.data!) as Map<String, dynamic>;
      expect(saved['token'], isNotEmpty);
      expect((saved['model'] as Map)['id'], 'user00000000001');
    });

    test('a wrong password gives a clear message', () async {
      final auth = make();
      await auth.init();
      server.rejectSignIn(ClientException(statusCode: 400));
      await expectLater(
        auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'nope'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            AuthFailure.wrongCredentials,
          ),
        ),
      );
      expect(auth.state, isA<ChoosingMode>());
      expect(prefs.mode, isNull);
    });

    test('an unreachable server says so', () async {
      final auth = make();
      await auth.init();
      server.rejectSignIn(ClientException());
      await expectLater(
        auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'x'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            AuthFailure.unreachable,
          ),
        ),
      );
    });

    test("signing in as another account clears the previous one's data", () async {
      prefs.lastUserId = 'someoneelse0001';
      await signedIn();
      expect(localData.clears, 1);
    });

    test('signing back in as the same account keeps local data', () async {
      prefs
        ..lastUserId = 'user00000000001'
        ..serverUrl = testServer;
      await signedIn();
      expect(localData.clears, 0);
    });
  });

  group('temporary passwords', () {
    test('a temporary password must be replaced first', () async {
      final user = testUser(temporaryPassword: true);
      final auth = await signedIn(user: user);
      expect(auth.state, isA<PasswordChangeRequired>());
      expect(auth.state.ownerId, isNull, reason: 'no planner until replaced');
      expect(auth.knowsTemporaryPassword, isTrue);

      server.acceptPasswordChange(user);
      await auth.replaceTemporaryPassword(newPassword: 'my-own-password');

      final body =
          verify(
                () => server.users.update(
                  'user00000000001',
                  body: captureAny(named: 'body'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(body, {
        'oldPassword': 'correct-horse',
        'password': 'my-own-password',
        'passwordConfirm': 'my-own-password',
      });
      verify(
        () => server.users.authWithPassword(
          'alex@example.com',
          'my-own-password',
        ),
      ).called(1);
      expect(auth.state, isA<SignedIn>());
      expect(auth.knowsTemporaryPassword, isFalse);
    });

    test('after a restart the temporary password must be typed again', () async {
      final user = testUser(temporaryPassword: true);
      await signedIn(user: user);
      await pumpEventQueue();

      final restarted = make();
      await restarted.init();
      expect(restarted.state, isA<PasswordChangeRequired>());
      expect(restarted.knowsTemporaryPassword, isFalse);
      expect(
        () => restarted.replaceTemporaryPassword(newPassword: 'whatever-123'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('sessions', () {
    test('a saved session opens straight into the app and refreshes', () async {
      when(() => server.users.authRefresh()).thenAnswer(
        (_) async => RecordAuth(token: fakeToken(), record: testUser()),
      );
      sessions.data = jsonEncode({'token': fakeToken(), 'model': testUser().toJson()});
      prefs
        ..mode = AppMode.server
        ..serverUrl = testServer;

      final auth = make();
      await auth.init();
      expect(auth.state, isA<SignedIn>());
      await pumpEventQueue();
      verify(() => server.users.authRefresh()).called(1);
    });

    test('an expired saved session asks to sign in again', () async {
      sessions.data = jsonEncode({
        'token': fakeToken(expiresIn: const Duration(days: -1)),
        'model': testUser().toJson(),
      });
      prefs
        ..mode = AppMode.server
        ..serverUrl = testServer
        ..lastEmail = 'alex@example.com';

      final auth = make();
      await auth.init();
      final state = auth.state as SessionEnded;
      expect(state.message, AuthController.sessionExpired);
      expect(state.email, 'alex@example.com');
      await pumpEventQueue();
      expect(sessions.data, isNull);
    });

    test('the token is refreshed on a timer', () async {
      when(() => server.users.authRefresh()).thenAnswer(
        (_) async => RecordAuth(token: fakeToken(), record: testUser()),
      );
      final auth = make(refreshInterval: const Duration(milliseconds: 20));
      await auth.init();
      server.acceptSignIn(testUser());
      await auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'x');
      await Future<void>.delayed(const Duration(milliseconds: 90));
      verify(() => server.users.authRefresh()).called(greaterThan(1));
    });

    test('a rejected refresh ends the session', () async {
      final auth = await signedIn();
      when(() => server.users.authRefresh()).thenThrow(
        ClientException(statusCode: 401),
      );
      await auth.refreshSession();
      expect(auth.state, isA<SessionEnded>());
      expect((auth.state as SessionEnded).email, 'alex@example.com');
      expect(localData.clears, 0, reason: 'data kept for the same person');
    });

    test('being offline keeps the session', () async {
      final auth = await signedIn();
      when(() => server.users.authRefresh()).thenThrow(ClientException());
      await auth.refreshSession();
      expect(auth.state, isA<SignedIn>());
    });

    test('the client clearing a rejected token ends the session', () async {
      final auth = await signedIn();
      server.store!.clear();
      await pumpEventQueue();
      expect(auth.state, isA<SessionEnded>());
    });
  });

  group('changing the password', () {
    test('needs the current password', () async {
      final auth = await signedIn();
      when(() => server.users.update(any(), body: any(named: 'body'))).thenThrow(
        ClientException(
          statusCode: 400,
          response: {
            'data': {
              'oldPassword': {'code': 'validation_invalid_old_password', 'message': 'Missing or invalid old password.'},
            },
          },
        ),
      );
      await expectLater(
        auth.changePassword(currentPassword: 'wrong', newPassword: 'new-pass-123'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            AuthFailure.wrongCurrentPassword,
          ),
        ),
      );
      expect(auth.state, isA<SignedIn>());
    });

    test('signs this device back in with the new password', () async {
      final user = testUser();
      final auth = await signedIn(user: user);
      server.acceptPasswordChange(user);

      await auth.changePassword(
        currentPassword: 'correct-horse',
        newPassword: 'new-pass-123',
      );
      verify(
        () => server.users.authWithPassword('alex@example.com', 'new-pass-123'),
      ).called(1);
      expect(auth.state, isA<SignedIn>());
    });

    test('if signing back in fails, asks to sign in with the new password', () async {
      final user = testUser();
      final auth = await signedIn(user: user);
      when(
        () => server.users.update(any(), body: any(named: 'body')),
      ).thenAnswer((_) async => user);
      server.rejectSignIn(ClientException());

      await auth.changePassword(
        currentPassword: 'correct-horse',
        newPassword: 'new-pass-123',
      );
      final state = auth.state as SessionEnded;
      expect(state.message, AuthController.passwordChangedSignInAgain);
    });
  });

  group('email and password reset', () {
    test('changing email checks the password, then asks the server', () async {
      final auth = await signedIn();
      when(() => server.users.requestEmailChange(any())).thenAnswer((_) async {});
      await auth.requestEmailChange(password: 'correct-horse', newEmail: ' new@example.com ');
      verify(() => server.users.requestEmailChange('new@example.com')).called(1);
    });

    test('changing email with the wrong password is refused', () async {
      final auth = await signedIn();
      server.rejectSignIn(ClientException(statusCode: 400));
      await expectLater(
        auth.requestEmailChange(password: 'wrong', newEmail: 'new@example.com'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            AuthFailure.wrongCurrentPassword,
          ),
        ),
      );
      verifyNever(() => server.users.requestEmailChange(any()));
    });

    test('forgot password asks the chosen server to send a reset email', () async {
      final auth = make();
      await auth.init();
      when(() => server.users.requestPasswordReset(any())).thenAnswer((_) async {});
      await auth.requestPasswordReset(serverUrl: testServer, email: 'alex@example.com ');
      expect(server.clients.single.$1, testServer);
      verify(() => server.users.requestPasswordReset('alex@example.com')).called(1);
      expect(auth.state, isA<ChoosingMode>(), reason: 'nobody is signed in');
    });
  });

  group('signing out', () {
    test('clears the session, local data and account details', () async {
      final auth = await signedIn();
      await pumpEventQueue();
      expect(sessions.data, isNotNull);

      await auth.signOut();
      await pumpEventQueue();
      expect(auth.state, isA<ChoosingMode>());
      expect(localData.clears, 1);
      expect(sessions.data, isNull);
      expect(prefs.mode, isNull);
      expect(prefs.lastUserId, isNull);
      expect(prefs.lastEmail, isNull);
    });

    test('reports unsynced changes to warn about first', () async {
      final auth = await signedIn();
      localData.unsynced = 3;
      expect(await auth.unsyncedChangeCount(), 3);
    });
  });
}
