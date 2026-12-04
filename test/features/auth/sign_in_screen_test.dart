import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/features/auth/forgot_password_dialog.dart';
import 'package:life_hub/features/auth/sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late FakeServer server;
  setUp(() => server = FakeServer());

  Future<void> openSignIn(
    WidgetTester tester, {
    AppEnvironment environment = androidDebug,
    AuthPrefs? prefs,
    double width = TestWidths.compact,
    String location = '/sign-in',
  }) async {
    final auth = fakeAuth(server: server, environment: environment, prefs: prefs);
    await auth.init();
    await pumpApp(tester, auth: auth, location: location, width: width);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapSignIn(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded]) {
    testWidgets('fits at ${width}dp', (tester) async {
      await openSignIn(tester, width: width);
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('has no sign-up, and says the admin creates accounts', (
    tester,
  ) async {
    await openSignIn(tester);
    expect(find.text(SignInScreen.adminNote), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Sign up'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Sign up'), findsNothing);
    expect(find.text('Create account'), findsNothing);
  });

  testWidgets('empty fields get clear messages and nothing is sent', (
    tester,
  ) async {
    await openSignIn(tester);
    await tapSignIn(tester);
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(server.clients, isEmpty);
  });

  testWidgets('a mistyped email is caught', (tester) async {
    await openSignIn(tester);
    await tester.enterText(field('Email'), 'alex.example.com');
    await tester.enterText(field('Password'), 'secret');
    await tapSignIn(tester);
    expect(find.text("That doesn't look like an email address."), findsOneWidget);
  });

  testWidgets('the password can be shown and hidden', (tester) async {
    await openSignIn(tester);
    EditableText password() => tester.widget<EditableText>(
      find.descendant(of: field('Password'), matching: find.byType(EditableText)),
    );
    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(password().obscureText, isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(password().obscureText, isTrue);
  });

  testWidgets('a wrong password shows the server error', (tester) async {
    server.rejectSignIn(ClientException(statusCode: 400));
    await openSignIn(tester);
    await tester.enterText(field('Email'), 'alex@example.com');
    await tester.enterText(field('Password'), 'wrong');
    await tapSignIn(tester);
    expect(find.text(AuthFailure.wrongCredentials), findsOneWidget);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('signing in opens the page that was asked for', (tester) async {
    server.acceptSignIn(testUser());
    await openSignIn(tester, location: '/sign-in?from=%2Fnotes');
    await tester.enterText(field('Email'), 'alex@example.com');
    await tester.enterText(field('Password'), 'correct-horse');
    await tapSignIn(tester);
    expect(find.byType(AppShell), findsOneWidget);
    expect(currentPath(tester), '/notes');
    expect(server.clients.single.$1, ServerAddress.emulatorUrl);
  });

  group('choosing the server', () {
    testWidgets('debug Android: emulator by default, or a LAN address', (
      tester,
    ) async {
      server.acceptSignIn(testUser());
      final prefs = InMemoryAuthPrefs();
      await openSignIn(tester, prefs: prefs);
      expect(find.text(ServerAddress.emulatorUrl), findsOneWidget);

      await tester.tap(find.text('Phone on Wi-Fi'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Email'), 'alex@example.com');
      await tester.enterText(field('Password'), 'correct-horse');
      await tapSignIn(tester);
      expect(find.text("Enter your PC's address, like 192.168.1.20."), findsOneWidget);

      await tester.enterText(field("Your PC's address on your network"), '192.168.1.20');
      await tapSignIn(tester);
      expect(server.clients.single.$1, 'http://192.168.1.20:8090');
      expect(prefs.lanHost, '192.168.1.20');
    });

    testWidgets('debug web: this computer', (tester) async {
      await openSignIn(tester, environment: webDebug);
      expect(find.text('Server: 127.0.0.1:8090'), findsOneWidget);
      expect(find.text('Phone on Wi-Fi'), findsNothing);
    });

    testWidgets('release: the built-in server, with an Advanced option', (
      tester,
    ) async {
      server.acceptSignIn(testUser());
      await openSignIn(
        tester,
        environment: const AppEnvironment(
          isWeb: false,
          isDebug: false,
          releaseServerUrl: 'https://planner.example.com',
        ),
      );
      expect(find.text('Server: planner.example.com'), findsOneWidget);

      await tester.tap(find.text(SignInScreen.advancedLabel));
      await tester.pumpAndSettle();
      await tester.enterText(field('Email'), 'alex@example.com');
      await tester.enterText(field('Password'), 'correct-horse');
      await tester.enterText(field('Server address'), 'http://other.example.com');
      await tapSignIn(tester);
      expect(find.text('Use a secure address that starts with https://.'), findsOneWidget);

      await tester.enterText(field('Server address'), 'other.example.com');
      await tapSignIn(tester);
      expect(server.clients.single.$1, 'https://other.example.com');
    });

    testWidgets('release with no SERVER_URL asks for the address', (
      tester,
    ) async {
      await openSignIn(
        tester,
        environment: const AppEnvironment(isWeb: false, isDebug: false),
      );
      expect(field('Server address'), findsOneWidget);
      expect(find.text(SignInScreen.advancedLabel), findsNothing);
      await tester.enterText(field('Email'), 'alex@example.com');
      await tester.enterText(field('Password'), 'x');
      await tapSignIn(tester);
      expect(find.text('Enter your server address.'), findsOneWidget);
    });
  });

  testWidgets('forgot password sends a reset link for the typed email', (
    tester,
  ) async {
    when(() => server.users.requestPasswordReset(any())).thenAnswer((_) async {});
    await openSignIn(tester);
    await tester.enterText(field('Email'), 'alex@example.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordDialog), findsOneWidget);

    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();
    verify(() => server.users.requestPasswordReset('alex@example.com')).called(1);
    expect(
      find.text(ForgotPasswordDialog.sentMessage('alex@example.com')),
      findsOneWidget,
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordDialog), findsNothing);
  });

  testWidgets('after a session ends, the reason and email are shown', (
    tester,
  ) async {
    final prefs = InMemoryAuthPrefs(
      mode: AppMode.server,
      serverUrl: testServer,
      lastEmail: 'alex@example.com',
    );
    final auth = fakeAuth(server: server, prefs: prefs);
    await auth.init();
    expect(auth.state, isA<SessionEnded>());
    await pumpApp(tester, auth: auth, width: TestWidths.compact);
    expect(currentPath(tester), '/sign-in');
    expect(
      tester.widget<EditableText>(
        find.descendant(of: field('Email'), matching: find.byType(EditableText)),
      ).controller.text,
      'alex@example.com',
    );
    expect(find.text('Sign out of this device instead'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
  });
}
