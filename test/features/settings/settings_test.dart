import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/features/auth/sign_out_flow.dart';
import 'package:life_hub/features/auth/welcome_screen.dart';
import 'package:life_hub/features/settings/account_page.dart';
import 'package:life_hub/features/settings/change_email_page.dart';
import 'package:life_hub/features/settings/change_password_page.dart';
import 'package:life_hub/features/settings/connect_server_page.dart';
import 'package:life_hub/features/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  group('device-only', () {
    for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded]) {
      testWidgets('Settings shows where the data lives at ${width}dp', (
        tester,
      ) async {
        await pumpApp(tester, width: width, location: '/settings');
        expect(find.text(SettingsPage.deviceOnlyNote), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('"Connect to a server later" opens its placeholder', (
      tester,
    ) async {
      await pumpApp(tester, location: '/settings');
      await tester.tap(find.text(SettingsPage.connectLabel));
      await tester.pumpAndSettle();
      expect(find.byType(ConnectServerPage), findsOneWidget);
      expect(find.text(ConnectServerPage.comingSoon), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/settings');
    });

    testWidgets('has no account pages', (tester) async {
      await pumpApp(tester, location: '/settings/account/password');
      expect(currentPath(tester), '/settings');
      expect(find.byType(ChangePasswordPage), findsNothing);
    });
  });

  group('signed in', () {
    late FakeServer server;
    late FakeLocalData localData;
    late AuthController auth;
    final user = testUser();

    setUp(() async {
      server = FakeServer()..acceptSignIn(user);
      localData = FakeLocalData();
      auth = fakeAuth(server: server, localData: localData);
      await auth.init();
      await auth.signIn(
        serverUrl: testServer,
        email: 'alex@example.com',
        password: 'correct-horse',
      );
    });

    testWidgets('Settings shows the account and links to Account', (
      tester,
    ) async {
      await pumpApp(tester, auth: auth, location: '/settings');
      expect(find.text(SettingsPage.deviceOnlyNote), findsNothing);
      expect(find.text('alex@example.com'), findsOneWidget);
      await tester.tap(find.text('Manage'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountPage), findsOneWidget);
      expect(find.text('Change password'), findsOneWidget);
      expect(find.text('Change email'), findsOneWidget);
    });

    testWidgets('signing out with nothing unsynced asks, then clears', (
      tester,
    ) async {
      await pumpApp(tester, auth: auth, location: '/settings/account');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(find.text(SignOutText.allSynced), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, SignOutText.confirm));
      await tester.pumpAndSettle();
      expect(auth.state, isA<ChoosingMode>());
      expect(localData.clears, 1);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('the sign-out dialog keeps a dialog width on a wide window', (
      tester,
    ) async {
      await pumpApp(tester, auth: auth, width: 1920, location: '/settings/account');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(
        tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(AlertDialog),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .width,
        lessThanOrEqualTo(AppSizes.dialogMaxWidth),
      );
    });

    testWidgets('signing out warns about unsynced changes and can be cancelled', (
      tester,
    ) async {
      localData.unsynced = 3;
      await pumpApp(tester, auth: auth, location: '/settings/account');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(find.text(SignOutText.unsynced(3)), findsOneWidget);
      expect(find.text(SignOutText.confirmAnyway), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(auth.state, isA<SignedIn>());
      expect(localData.clears, 0);
    });

    group('change password', () {
      testWidgets('checks the fields before sending', (tester) async {
        await pumpApp(tester, auth: auth, location: '/settings/account/password');
        await tester.enterText(field('Current password'), 'correct-horse');
        await tester.enterText(field('New password'), 'correct-horse');
        await tester.enterText(field('Confirm new password'), 'something-else');
        await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
        await tester.pumpAndSettle();
        expect(
          find.text('Choose a password different from the current one.'),
          findsOneWidget,
        );
        expect(find.text("The passwords don't match."), findsOneWidget);
        verifyNever(() => server.users.update(any(), body: any(named: 'body')));
      });

      testWidgets('a wrong current password is reported', (tester) async {
        when(() => server.users.update(any(), body: any(named: 'body'))).thenThrow(
          ClientException(
            statusCode: 400,
            response: {
              'data': {
                'oldPassword': {'message': 'Missing or invalid old password.'},
              },
            },
          ),
        );
        await pumpApp(tester, auth: auth, location: '/settings/account/password');
        await tester.enterText(field('Current password'), 'wrong-one');
        await tester.enterText(field('New password'), 'new-pass-123');
        await tester.enterText(field('Confirm new password'), 'new-pass-123');
        await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
        await tester.pumpAndSettle();
        expect(find.text(AuthFailure.wrongCurrentPassword), findsOneWidget);
      });

      testWidgets('success says other devices were signed out', (tester) async {
        server.acceptPasswordChange(user);
        await pumpApp(tester, auth: auth, location: '/settings/account/password');
        await tester.enterText(field('Current password'), 'correct-horse');
        await tester.enterText(field('New password'), 'new-pass-123');
        await tester.enterText(field('Confirm new password'), 'new-pass-123');
        await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
        await tester.pumpAndSettle();
        expect(find.text(ChangePasswordPage.done), findsOneWidget);
        expect(currentPath(tester), '/settings/account');
        expect(auth.state, isA<SignedIn>());
      });
    });

    group('change email', () {
      testWidgets('sends a confirmation link to the new address', (tester) async {
        when(() => server.users.requestEmailChange(any())).thenAnswer((_) async {});
        await pumpApp(tester, auth: auth, location: '/settings/account/email');
        await tester.enterText(field('New email'), 'new@example.com');
        await tester.enterText(field('Current password'), 'correct-horse');
        await tester.tap(find.text('Send confirmation link'));
        await tester.pumpAndSettle();
        verify(() => server.users.requestEmailChange('new@example.com')).called(1);
        expect(
          find.text(ChangeEmailPage.sentMessage('new@example.com')),
          findsOneWidget,
        );
      });

      testWidgets('refuses the current email', (tester) async {
        await pumpApp(tester, auth: auth, location: '/settings/account/email');
        await tester.enterText(field('New email'), 'Alex@Example.com');
        await tester.enterText(field('Current password'), 'correct-horse');
        await tester.tap(find.text('Send confirmation link'));
        await tester.pumpAndSettle();
        expect(find.text('That is already your email.'), findsOneWidget);
      });
    });
  });
}
