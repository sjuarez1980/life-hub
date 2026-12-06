import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/features/auth/email_link_screens.dart';
import 'package:life_hub/features/auth/sign_in_screen.dart';
import 'package:life_hub/features/auth/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late FakeServer server;
  late AuthController auth;

  setUp(() async {
    server = FakeServer();
    auth = fakeAuth(server: server);
    await auth.init();
  });

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  final expired = ClientException(
    statusCode: 400,
    response: {
      'data': {
        'token': {'code': 'validation_invalid_token', 'message': 'Invalid or expired token.'},
      },
    },
  );

  Future<void> choosePassword(WidgetTester tester, String password) async {
    await tester.enterText(field('New password'), password);
    await tester.enterText(field('Confirm new password'), password);
    await tester.tap(find.text(ResetPasswordScreen.saveLabel));
    await tester.pumpAndSettle();
  }

  group('choose your password', () {
    for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded, 1920.0]) {
      testWidgets('opens without signing in at ${width}dp', (tester) async {
        await pumpApp(tester, auth: auth, width: width, location: '/reset-password/tok123');
        expect(find.byType(ResetPasswordScreen), findsOneWidget);
        expect(find.byType(WelcomeScreen), findsNothing);
        expect(find.text(ResetPasswordScreen.explanation), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('checks the password before sending', (tester) async {
      await pumpApp(tester, auth: auth, location: '/reset-password/tok123');
      await tester.enterText(field('New password'), 'short');
      await tester.enterText(field('Confirm new password'), 'other');
      await tester.tap(find.text(ResetPasswordScreen.saveLabel));
      await tester.pumpAndSettle();
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
      expect(find.text("The passwords don't match."), findsOneWidget);
      verifyNever(() => server.users.confirmPasswordReset(any(), any(), any()));
    });

    testWidgets('saves it with the token from the link, then goes to sign-in', (tester) async {
      when(
        () => server.users.confirmPasswordReset(any(), any(), any()),
      ).thenAnswer((_) async {});
      await pumpApp(tester, auth: auth, location: '/reset-password/tok123');
      await choosePassword(tester, 'my-own-password');

      verify(
        () => server.users.confirmPasswordReset('tok123', 'my-own-password', 'my-own-password'),
      ).called(1);
      expect(server.clients.last.$1, testServer);
      expect(find.text(ResetPasswordScreen.done), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
    });

    testWidgets('an expired link says how to get a new one', (tester) async {
      when(() => server.users.confirmPasswordReset(any(), any(), any())).thenThrow(expired);
      await pumpApp(tester, auth: auth, location: '/reset-password/old');
      await choosePassword(tester, 'my-own-password');
      expect(find.text(AuthFailure.linkExpired), findsOneWidget);
    });
  });

  group('confirm a new email', () {
    testWidgets('confirms with the password', (tester) async {
      when(() => server.users.confirmEmailChange(any(), any())).thenAnswer((_) async {});
      await pumpApp(tester, auth: auth, location: '/confirm-email/tok456');
      expect(find.text(ConfirmEmailScreen.explanation), findsOneWidget);
      await tester.tap(find.text(ConfirmEmailScreen.confirmLabel));
      await tester.pumpAndSettle();
      expect(find.text('Enter your password.'), findsOneWidget);

      await tester.enterText(field('Password'), 'my-password');
      await tester.tap(find.text(ConfirmEmailScreen.confirmLabel));
      await tester.pumpAndSettle();
      verify(() => server.users.confirmEmailChange('tok456', 'my-password')).called(1);
      expect(find.text(ConfirmEmailScreen.done), findsOneWidget);
    });

    testWidgets('a wrong password is reported', (tester) async {
      when(() => server.users.confirmEmailChange(any(), any())).thenThrow(
        ClientException(statusCode: 400, response: {'data': <String, Object?>{}}),
      );
      await pumpApp(tester, auth: auth, location: '/confirm-email/tok456');
      await tester.enterText(field('Password'), 'wrong-password');
      await tester.tap(find.text(ConfirmEmailScreen.confirmLabel));
      await tester.pumpAndSettle();
      expect(find.text(AuthFailure.wrongCurrentPassword), findsOneWidget);
    });

    testWidgets('opens even while signed in, without the app around it', (tester) async {
      server.acceptSignIn(testUser());
      await auth.signIn(serverUrl: testServer, email: 'alex@example.com', password: 'pw-123456');
      await pumpApp(tester, auth: auth, location: '/confirm-email/tok456');
      expect(find.byType(ConfirmEmailScreen), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);
    });
  });
}
