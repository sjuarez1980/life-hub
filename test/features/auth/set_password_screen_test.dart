import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/features/auth/set_password_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late FakeServer server;
  late AuthController auth;
  final user = testUser(temporaryPassword: true);

  setUp(() async {
    server = FakeServer()..acceptSignIn(user);
    auth = fakeAuth(server: server);
    await auth.init();
    await auth.signIn(
      serverUrl: testServer,
      email: 'alex@example.com',
      password: 'temp-from-admin',
    );
  });

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('a temporary password leads to "choose your password" only', (
    tester,
  ) async {
    await pumpApp(tester, auth: auth, location: '/settings');
    expect(find.byType(SetPasswordScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    expect(find.text(SetPasswordScreen.explanation), findsOneWidget);
    // Just signed in, so the temporary password isn't asked for again.
    expect(field('Temporary password'), findsNothing);
  });

  testWidgets('the new password is checked before sending', (tester) async {
    await pumpApp(tester, auth: auth, width: TestWidths.compact);
    await tester.enterText(field('New password'), 'short');
    await tester.enterText(field('Confirm new password'), 'different');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text("The passwords don't match."), findsOneWidget);
    verifyNever(() => server.users.update(any(), body: any(named: 'body')));
  });

  testWidgets('choosing a password opens the app', (tester) async {
    server.acceptPasswordChange(user);
    await pumpApp(tester, auth: auth, width: TestWidths.compact);
    await tester.enterText(field('New password'), 'my-own-password');
    await tester.enterText(field('Confirm new password'), 'my-own-password');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();
    expect(auth.state, isA<SignedIn>());
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('after a restart, the temporary password is asked for', (
    tester,
  ) async {
    // Sign in with a temporary password, then "restart": a new controller
    // reading the same saved prefs and session.
    final sessions = InMemorySessionStorage();
    final prefs = InMemoryAuthPrefs();
    final first = fakeAuth(server: server, prefs: prefs, sessions: sessions);
    addTearDown(first.dispose);
    await first.init();
    await first.signIn(
      serverUrl: testServer,
      email: 'alex@example.com',
      password: 'temp-from-admin',
    );
    await tester.runAsync(pumpEventQueue);

    final restarted = fakeAuth(server: server, prefs: prefs, sessions: sessions);
    await restarted.init();
    expect(restarted.state, isA<PasswordChangeRequired>());

    await pumpApp(tester, auth: restarted, width: TestWidths.compact);
    expect(find.byType(SetPasswordScreen), findsOneWidget);
    expect(field('Temporary password'), findsOneWidget);
  });
}
