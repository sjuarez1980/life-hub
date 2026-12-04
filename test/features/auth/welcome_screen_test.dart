import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/features/auth/sign_in_screen.dart';
import 'package:life_hub/features/auth/welcome_screen.dart';

import '../../helpers/pump_app.dart';

Future<AuthController> firstLaunch(AppEnvironment environment) async {
  final auth = AuthController(
    prefs: InMemoryAuthPrefs(),
    sessions: InMemorySessionStorage(),
    environment: environment,
    pocketBaseFactory: noServerAllowed,
  );
  await auth.init();
  return auth;
}

void main() {
  for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded]) {
    testWidgets('first launch shows the welcome screen at ${width}dp', (
      tester,
    ) async {
      await pumpApp(tester, width: width, auth: await firstLaunch(androidDebug));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Android offers both choices', (tester) async {
    await pumpApp(tester, auth: await firstLaunch(androidDebug));
    expect(find.text(WelcomeScreen.signInLabel), findsOneWidget);
    expect(find.text(WelcomeScreen.deviceOnlyLabel), findsOneWidget);
    expect(find.text(WelcomeScreen.webNote), findsNothing);
  });

  testWidgets('the web offers only sign-in, and says why', (tester) async {
    await pumpApp(tester, auth: await firstLaunch(webDebug));
    expect(find.text(WelcomeScreen.signInLabel), findsOneWidget);
    expect(find.text(WelcomeScreen.deviceOnlyLabel), findsNothing);
    expect(find.text(WelcomeScreen.webNote), findsOneWidget);
  });

  testWidgets('"Use on this device only" goes straight into the app', (
    tester,
  ) async {
    final auth = await firstLaunch(androidDebug);
    await pumpApp(tester, auth: auth);
    await tester.tap(find.text(WelcomeScreen.deviceOnlyLabel));
    await tester.pumpAndSettle();
    expect(auth.state, isA<DeviceOnly>());
    expect(find.byType(AppShell), findsOneWidget);
    expect(currentPath(tester), '/');
  });

  testWidgets('"Sign in to my server" opens sign-in, and Back returns', (
    tester,
  ) async {
    await pumpApp(tester, auth: await firstLaunch(androidDebug));
    await tester.tap(find.text(WelcomeScreen.signInLabel));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(currentPath(tester), '/sign-in');

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('a page typed in before choosing opens after choosing', (
    tester,
  ) async {
    await pumpApp(tester, auth: await firstLaunch(androidDebug), location: '/notes');
    expect(currentPath(tester), '/welcome');
    await tester.tap(find.text(WelcomeScreen.deviceOnlyLabel));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/notes');
  });
}
