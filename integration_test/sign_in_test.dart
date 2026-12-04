// Signs in against a real PocketBase server, on a device or emulator, and
// syncs a record from the device's SQLite database to the server.
//
// Needs the local server running and a superuser to create a throwaway
// account. Run it with scripts\run-integration-tests.ps1, which passes:
//   PB_URL                 the server as the device sees it
//                          (the emulator reaches the PC as 10.0.2.2)
//   PB_SUPERUSER_EMAIL / PB_SUPERUSER_PASSWORD   from backend/.env.local
import 'dart:convert';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/local_network.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:life_hub/features/auth/set_password_screen.dart';
import 'package:life_hub/features/auth/sign_in_screen.dart';
import 'package:life_hub/features/auth/sign_out_flow.dart';
import 'package:life_hub/features/auth/welcome_screen.dart';
import 'package:life_hub/features/settings/change_password_page.dart';
import 'package:material_ui/material_ui.dart';

const serverUrl = String.fromEnvironment(
  'PB_URL',
  defaultValue: ServerAddress.emulatorUrl,
);
const superEmail = String.fromEnvironment('PB_SUPERUSER_EMAIL');
const superPassword = String.fromEnvironment('PB_SUPERUSER_PASSWORD');

String randomPassword() {
  final r = Random.secure();
  return List.generate(20, (_) => r.nextInt(36).toRadixString(36)).join();
}

/// Just enough of the REST API to create and remove the test account.
class Admin {
  Admin._(this.token);

  final String token;

  static Future<Admin> signIn() async {
    final res = await http.post(
      Uri.parse('$serverUrl/api/collections/_superusers/auth-with-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'identity': superEmail, 'password': superPassword}),
    );
    expect(res.statusCode, 200, reason: 'superuser sign-in: ${res.body}');
    return Admin._((jsonDecode(res.body) as Map<String, dynamic>)['token'] as String);
  }

  Future<String> createUser(String email, String password) async {
    final res = await http.post(
      Uri.parse('$serverUrl/api/collections/users/records'),
      headers: {'Content-Type': 'application/json', 'Authorization': token},
      body: jsonEncode({
        'email': email,
        'password': password,
        'passwordConfirm': password,
        'name': 'Integration Test',
      }),
    );
    expect(res.statusCode, 200, reason: 'create user: ${res.body}');
    return (jsonDecode(res.body) as Map<String, dynamic>)['id'] as String;
  }

  /// Titles of the user's sync_probe records, as the server holds them.
  Future<List<String>> probeTitles(String userId) async {
    final res = await http.get(
      Uri.parse('$serverUrl/api/collections/sync_probe/records').replace(
        queryParameters: {'filter': "owner = '$userId'"},
      ),
      headers: {'Authorization': token},
    );
    expect(res.statusCode, 200, reason: 'list probes: ${res.body}');
    final items = (jsonDecode(res.body) as Map<String, dynamic>)['items'] as List<dynamic>;
    return [for (final item in items) (item as Map<String, dynamic>)['title'] as String];
  }

  Future<void> deleteUser(String id) => http.delete(
    Uri.parse('$serverUrl/api/collections/users/records/$id'),
    headers: {'Authorization': token},
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Admin admin;
  late String userId;
  final email = 'it-${DateTime.now().millisecondsSinceEpoch}@lifehub.test';
  final temporary = randomPassword();
  final chosen = randomPassword();
  final changed = randomPassword();

  setUpAll(() async {
    expect(superEmail, isNotEmpty, reason: 'pass PB_SUPERUSER_EMAIL');
    // Android 17+ needs local-network permission to reach the PC. A test
    // can't tap the system dialog, so the run script grants it with adb;
    // wait for that here.
    final permission = AndroidLocalNetworkPermission();
    for (var i = 0; i < 120 && await permission.status() == 'denied'; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    expect(
      await permission.status(),
      isNot('denied'),
      reason: 'grant ACCESS_LOCAL_NETWORK (the run script does this)',
    );
    admin = await Admin.signIn();
    userId = await admin.createUser(email, temporary);
  });

  tearDownAll(() => admin.deleteUser(userId));

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final target = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(target);
    await tester.enterText(target, text);
    await tester.pumpAndSettle();
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
  }

  Future<void> signIn(WidgetTester tester, String password) async {
    // The screen remembers the last server, so "Advanced" may already be open.
    if (find.widgetWithText(TextFormField, 'Server address').evaluate().isEmpty) {
      await tapText(tester, SignInScreen.advancedLabel);
    }
    await type(tester, 'Server address', serverUrl);
    await type(tester, 'Email', email);
    await type(tester, 'Password', password);
    await tapText(tester, 'Sign in');
  }

  testWidgets('sign in, replace the temporary password, change it, sign out', (
    tester,
  ) async {
    final sessions = SecureSessionStorage();
    await sessions.clear();
    final db = AppDatabase(NativeDatabase.memory());
    final auth = AuthController(
      prefs: InMemoryAuthPrefs(),
      sessions: sessions,
      environment: const AppEnvironment(isWeb: false, isDebug: true),
      localNetwork: AndroidLocalNetworkPermission(),
      localData: db,
    );
    await auth.init();
    final sync = SyncController(db: db, auth: auth);
    addTearDown(() async {
      sync.dispose();
      await db.close();
    });
    await tester.pumpWidget(
      LifeHubApp(auth: auth, sync: sync, sideMenuStore: InMemorySideMenuStore()),
    );
    await tester.pumpAndSettle();

    // First launch: welcome, then sign in with the admin's temporary password.
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tapText(tester, WelcomeScreen.signInLabel);
    await signIn(tester, temporary);

    // A temporary password must be replaced before anything else.
    await waitFor(tester, find.byType(SetPasswordScreen));
    await type(tester, 'New password', chosen);
    await type(tester, 'Confirm new password', chosen);
    await tapText(tester, 'Save password');
    await waitFor(tester, find.byType(AppShell));
    expect(auth.state, isA<SignedIn>());
    expect(await sessions.read(), contains('"token"'), reason: 'saved in Keystore');

    // Settings > Account > Change password.
    GoRouter.of(tester.element(find.byType(Navigator).first)).go('/settings/account/password');
    await tester.pumpAndSettle();
    await type(tester, 'Current password', chosen);
    await type(tester, 'New password', changed);
    await type(tester, 'Confirm new password', changed);
    await tapText(tester, 'Change password');
    await waitFor(tester, find.text(ChangePasswordPage.done));
    expect(auth.state, isA<SignedIn>(), reason: 'this device signed back in');

    // A token refresh against the server still works with the new session.
    await auth.refreshSession();
    expect(auth.state, isA<SignedIn>());

    // Sync: a record saved in this device's SQLite database reaches the server.
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(syncProbePath);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'New record title'), 'From Android');
    await tapText(tester, 'Add');
    await waitFor(tester, find.textContaining('· synced'));
    expect(await admin.probeTitles(userId), ['From Android']);

    // Sign out: back to welcome, session gone from the Keystore.
    GoRouter.of(tester.element(find.byType(Navigator).first)).go('/settings/account');
    await tester.pumpAndSettle();
    await tapText(tester, 'Sign out');
    await tapText(tester, SignOutText.confirm);
    await waitFor(tester, find.byType(WelcomeScreen));
    expect(await sessions.read(), isNull);

    // The changed password works; the app opens straight into the planner.
    await tapText(tester, WelcomeScreen.signInLabel);
    await signIn(tester, changed);
    await waitFor(tester, find.byType(AppShell));
    expect((auth.state as SignedIn).account.email, email);

    // Forgot password: the server accepts the request.
    await auth.requestPasswordReset(serverUrl: serverUrl, email: email);

    await auth.signOut();
    await tester.pumpAndSettle();
  });
}
