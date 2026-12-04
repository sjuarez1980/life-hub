import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/local_network.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/local_data.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocketbase/pocketbase.dart';

class MockPocketBase extends Mock implements PocketBase {}

class MockRecordService extends Mock implements RecordService {}

const testServer = 'http://10.0.2.2:8090';

/// Call once per test file (in setUpAll) before using `any()` for bodies.
void registerPocketBaseFallbacks() {
  registerFallbackValue(<String, dynamic>{});
}

/// A signed JWT-shaped token that expires after [expiresIn] (the client
/// only reads `exp`; the signature is never checked on this side).
String fakeToken({Duration expiresIn = const Duration(days: 7)}) {
  String part(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp =
      DateTime.now().add(expiresIn).millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'exp': exp, 'type': 'auth'})}.signature';
}

/// A users record as the server would return it.
RecordModel testUser({
  String id = 'user00000000001',
  String email = 'alex@example.com',
  String name = 'Alex',
  bool temporaryPassword = false,
}) => RecordModel({
  'id': id,
  'collectionId': '_pb_users_auth_',
  'collectionName': 'users',
  'email': email,
  'name': name,
  'password_change_required': temporaryPassword,
});

/// A pretend PocketBase server: every client the app makes is a mock whose
/// `users` collection answers as the tests set up.
class FakeServer {
  /// By default a token refresh succeeds and keeps the same user.
  FakeServer() {
    when(() => users.authRefresh()).thenAnswer((_) async {
      final record = store!.record!;
      final token = fakeToken();
      store!.save(token, record);
      return RecordAuth(token: token, record: record);
    });
  }

  final users = MockRecordService();

  /// Every client the app created: (server address, client).
  final clients = <(String, MockPocketBase)>[];

  /// The auth store of the most recent client.
  AuthStore? store;

  PocketBase factory(String url, AuthStore authStore) {
    final pb = MockPocketBase();
    store = authStore;
    when(() => pb.authStore).thenReturn(authStore);
    when(() => pb.collection('users')).thenReturn(users);
    clients.add((url, pb));
    return pb;
  }

  /// Sign-in with [password] (any password when null) succeeds as [user].
  void acceptSignIn(RecordModel user, {String? password}) {
    when(
      () => users.authWithPassword(any(), password ?? any()),
    ).thenAnswer((_) async {
      final token = fakeToken();
      store!.save(token, user);
      return RecordAuth(token: token, record: user);
    });
  }

  /// Sign-in fails with [error].
  void rejectSignIn(ClientException error) {
    when(() => users.authWithPassword(any(), any())).thenThrow(error);
  }

  /// Password changes succeed, like the real server: the flag is cleared
  /// and signing in again returns the updated user.
  void acceptPasswordChange(RecordModel user) {
    final updated = RecordModel({
      ...user.data,
      'password_change_required': false,
    });
    when(() => users.update(any(), body: any(named: 'body'))).thenAnswer((
      _,
    ) async {
      store!.save(store!.token, updated);
      acceptSignIn(updated);
      return updated;
    });
  }
}

/// A local database stand-in that remembers being cleared.
class FakeLocalData implements LocalData {
  FakeLocalData({this.unsynced = 0});

  int unsynced;
  int clears = 0;

  @override
  Future<int> unsyncedChangeCount() async => unsynced;

  @override
  Future<void> clearAll() async {
    clears++;
    unsynced = 0;
  }
}

/// An HTTP client that fails on any request and counts the attempts.
class FailingHttpClient extends http.BaseClient {
  int attempts = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    attempts++;
    throw StateError('Network call attempted: ${request.method} ${request.url}');
  }
}

/// A controller wired to [server], with in-memory storage.
AuthController fakeAuth({
  required FakeServer server,
  AuthPrefs? prefs,
  SessionStorage? sessions,
  AppEnvironment environment = const AppEnvironment(
    isWeb: false,
    isDebug: true,
  ),
  LocalData? localData,
  LocalNetworkPermission localNetwork = const NoLocalNetworkCheck(),
  Duration refreshInterval = const Duration(hours: 6),
}) => AuthController(
  prefs: prefs ?? InMemoryAuthPrefs(),
  sessions: sessions ?? InMemorySessionStorage(),
  environment: environment,
  pocketBaseFactory: server.factory,
  localData: localData ?? FakeLocalData(),
  localNetwork: localNetwork,
  refreshInterval: refreshInterval,
);
