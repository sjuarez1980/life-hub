import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/features/auth/welcome_screen.dart';
import 'package:pocketbase/pocketbase.dart';

import '../helpers/fake_pocketbase.dart';
import '../helpers/pump_app.dart';

/// Fails (and counts) any dart:io HTTP connection.
class _NoNetworkOverrides extends HttpOverrides {
  int attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw StateError('dart:io network access attempted');
  }
}

/// Device-only mode must make no network calls at all: every PocketBase
/// client would use an HTTP client that fails on any request, and dart:io
/// connections fail too. The app is walked through every page.
void main() {
  late _NoNetworkOverrides io;
  late HttpOverrides? previous;
  late FailingHttpClient http;
  late List<String> clientsCreated;
  late AuthController auth;
  late InMemoryAuthPrefs prefs;

  PocketBase failingPocketBase(String url, AuthStore store) {
    clientsCreated.add(url);
    return PocketBase(url, authStore: store, httpClientFactory: () => http);
  }

  setUp(() async {
    previous = HttpOverrides.current;
    io = _NoNetworkOverrides();
    HttpOverrides.global = io;
    http = FailingHttpClient();
    clientsCreated = [];
    prefs = InMemoryAuthPrefs();
    auth = AuthController(
      prefs: prefs,
      sessions: InMemorySessionStorage(),
      environment: androidDebug,
      pocketBaseFactory: failingPocketBase,
    );
    await auth.init();
  });

  tearDown(() => HttpOverrides.global = previous);

  void expectNoNetwork() {
    expect(clientsCreated, isEmpty, reason: 'no PocketBase client was made');
    expect(http.attempts, 0, reason: 'no HTTP request was sent');
    expect(io.attempts, 0, reason: 'no dart:io connection was opened');
  }

  testWidgets('choosing device-only and using every page stays offline', (
    tester,
  ) async {
    await pumpApp(tester, auth: auth, width: TestWidths.compact);
    await tester.tap(find.text(WelcomeScreen.deviceOnlyLabel));
    await tester.pumpAndSettle();
    expect(auth.state, isA<DeviceOnly>());

    for (final path in [
      for (final section in AppSection.values) section.path,
      AuthRoutes.connectServer,
    ]) {
      routerOf(tester).go(path);
      await tester.pumpAndSettle();
      expect(currentPath(tester), path);
    }
    // Let any timers (such as token refresh) fire.
    await tester.pump(const Duration(days: 1));
    expectNoNetwork();
  });

  testWidgets('reopening the app in device-only mode stays offline', (
    tester,
  ) async {
    await auth.chooseDeviceOnly();
    final reopened = AuthController(
      prefs: prefs,
      sessions: InMemorySessionStorage(),
      environment: androidDebug,
      pocketBaseFactory: failingPocketBase,
    );
    await reopened.init();
    expect(reopened.state, isA<DeviceOnly>());

    await pumpApp(tester, auth: reopened, location: '/settings');
    await tester.pump(const Duration(days: 1));
    expectNoNetwork();
  });

  test('the failing client really does fail', () async {
    final pb = failingPocketBase('http://127.0.0.1:8090', AuthStore());
    await expectLater(pb.health.check(), throwsA(isA<ClientException>()));
    expect(http.attempts, 1);
  });
}
