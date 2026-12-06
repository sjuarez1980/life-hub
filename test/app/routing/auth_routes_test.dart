import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/core/auth/auth_state.dart';

void main() {
  const account = Account(
    id: 'user00000000001',
    email: 'alex@example.com',
    name: 'Alex',
    serverUrl: 'http://10.0.2.2:8090',
  );

  String? go(AuthState state, String location) =>
      AuthRoutes.redirect(state, Uri.parse(location));

  group('first launch', () {
    const state = ChoosingMode();

    test('goes to the welcome screen, remembering the page asked for', () {
      expect(go(state, '/'), '/welcome');
      expect(go(state, '/weekly'), '/welcome?from=%2Fweekly');
    });

    test('may open sign-in from the welcome screen', () {
      expect(go(state, '/welcome'), isNull);
      expect(go(state, '/sign-in'), isNull);
    });
  });

  group('device-only', () {
    const state = DeviceOnly('abcdefghij12345');

    test('goes straight into the app', () {
      expect(go(state, '/'), isNull);
      expect(go(state, '/weekly'), isNull);
      expect(go(state, '/welcome'), '/');
      expect(go(state, '/sign-in'), '/');
      expect(go(state, '/welcome?from=%2Fweekly'), '/weekly');
    });

    test('has no account pages', () {
      expect(go(state, '/settings/account'), '/settings');
      expect(go(state, '/settings/account/password'), '/settings');
      expect(go(state, '/settings/connect'), isNull);
    });

    test(
      'while the planner is moving to a server, stays on the connect page',
      () {
        String? moving(String location) =>
            AuthRoutes.redirect(state, Uri.parse(location), connecting: true);
        expect(moving('/'), '/settings/connect');
        expect(moving('/settings'), '/settings/connect');
        expect(moving('/welcome'), '/settings/connect');
        expect(moving('/settings/connect'), isNull);
      },
    );
  });

  group('server users', () {
    test('signed out (session ended) go to sign-in', () {
      const state = SessionEnded();
      expect(go(state, '/'), '/sign-in');
      expect(go(state, '/notes'), '/sign-in?from=%2Fnotes');
      expect(go(state, '/welcome'), '/sign-in');
      expect(go(state, '/sign-in'), isNull);
    });

    test('with a temporary password must choose their own first', () {
      const state = PasswordChangeRequired(account);
      expect(go(state, '/'), '/set-password');
      expect(go(state, '/settings'), '/set-password');
      expect(go(state, '/set-password'), isNull);
    });

    test('signed in go into the app, back to the page they asked for', () {
      const state = SignedIn(account);
      expect(go(state, '/'), isNull);
      expect(go(state, '/settings/account/email'), isNull);
      expect(go(state, '/sign-in'), '/');
      expect(go(state, '/sign-in?from=%2Fnotes'), '/notes');
      expect(go(state, '/set-password'), '/');
      expect(go(state, '/settings/connect'), '/settings');
    });
  });

  test('only in-app pages are accepted as a "from" address', () {
    expect(AuthRoutes.safeFrom('/weekly'), '/weekly');
    expect(AuthRoutes.safeFrom('//evil.example.com'), isNull);
    expect(AuthRoutes.safeFrom('https://evil.example.com'), isNull);
    expect(AuthRoutes.safeFrom('/sign-in'), isNull);
    expect(AuthRoutes.safeFrom('/'), isNull);
    expect(AuthRoutes.safeFrom(null), isNull);
  });

  test('emailed links open in every state', () {
    for (final state in <AuthState>[
      const ChoosingMode(),
      const DeviceOnly('abcdefghij12345'),
      const SessionEnded(),
      const PasswordChangeRequired(account),
      const SignedIn(account),
    ]) {
      expect(go(state, '/reset-password/abc123'), isNull, reason: '$state');
      expect(go(state, '/confirm-email/abc123'), isNull, reason: '$state');
    }
    // Without a token they are ordinary unknown pages.
    expect(AuthRoutes.isEmailLink('/reset-password'), isFalse);
    expect(go(const ChoosingMode(), '/reset-password'), startsWith('/welcome'));
  });
}
