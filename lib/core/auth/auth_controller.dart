import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/local_network.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/local_data.dart';
import 'package:pocketbase/pocketbase.dart';

/// Makes the PocketBase client for a server address. Tests swap this out;
/// in device-only mode it is never called.
typedef PocketBaseFactory = PocketBase Function(String url, AuthStore store);

PocketBase defaultPocketBaseFactory(String url, AuthStore store) =>
    PocketBase(url, authStore: store);

/// Sign-in, sessions and the two ways to use the app.
///
/// Only this class (and later the sync service and file uploads) talks to
/// PocketBase. In device-only mode it never creates a client at all.
class AuthController extends ChangeNotifier {
  AuthController({
    required this._prefs,
    required this._sessions,
    required AppEnvironment environment,
    PocketBaseFactory pocketBaseFactory = defaultPocketBaseFactory,
    this._localData = const NoLocalDataYet(),
    this._localNetwork = const NoLocalNetworkCheck(),
    this._refreshInterval = const Duration(hours: 6),
    Random? random,
  }) : _env = environment,
       _factory = pocketBaseFactory,
       _random = random ?? Random.secure();

  final AuthPrefs _prefs;
  final SessionStorage _sessions;
  final AppEnvironment _env;
  final PocketBaseFactory _factory;
  final LocalData _localData;
  final LocalNetworkPermission _localNetwork;
  final Duration _refreshInterval;
  final Random _random;

  static const usersCollection = 'users';
  static const sessionExpired =
      'Your session has expired. Please sign in again.';
  static const sessionEnded = 'Your session has ended. Please sign in again.';
  static const passwordChangedSignInAgain =
      'Your password was changed. Please sign in with your new password.';

  AuthState _state = const ChoosingMode();
  PocketBase? _pb;
  String? _pbUrl;
  StreamSubscription<AuthStoreEvent>? _storeEvents;
  Timer? _refreshTimer;

  /// The temporary password from this sign-in, kept in memory only so the
  /// "choose your own password" screen doesn't have to ask for it again.
  String? _temporaryPassword;

  AuthState get state => _state;
  AppEnvironment get environment => _env;
  AuthPrefs get prefs => _prefs;

  /// The signed-in PocketBase client, for the sync service (Step 0.6).
  PocketBase? get client => _state is SignedIn ? _pb : null;

  /// Whether the temporary password is still known from this sign-in.
  bool get knowsTemporaryPassword => _temporaryPassword != null;

  /// Restores the previous session, if any. Call once before showing the app.
  Future<void> init() async {
    final mode = _prefs.mode;
    final profileId = _prefs.deviceProfileId;
    final serverUrl = _prefs.serverUrl;

    if (mode == AppMode.deviceOnly && _env.allowsDeviceOnly && profileId != null) {
      _set(DeviceOnly(profileId));
      return;
    }
    if (mode == AppMode.server && serverUrl != null) {
      final saved = await _sessions.read();
      final pb = _connect(serverUrl, initial: saved);
      final record = pb.authStore.record;
      if (_tokenIsValid(pb.authStore) && record != null && record.id.isNotEmpty) {
        _set(_stateFor(record));
        _startRefreshing();
        unawaited(refreshSession());
      } else {
        if (pb.authStore.token.isNotEmpty) pb.authStore.clear();
        _set(
          SessionEnded(
            email: _prefs.lastEmail,
            message: saved == null || saved.isEmpty ? null : sessionExpired,
          ),
        );
      }
      return;
    }
    _set(const ChoosingMode());
  }

  /// Use the app with no account. Makes no network calls.
  Future<void> chooseDeviceOnly() async {
    if (!_env.allowsDeviceOnly) {
      throw StateError('Device-only mode is not available on the web.');
    }
    final id = _prefs.deviceProfileId ?? newLocalId(_random);
    await _prefs.setDeviceProfileId(id);
    await _prefs.setMode(AppMode.deviceOnly);
    _set(DeviceOnly(id));
  }

  /// Signs in with email and password. Throws [AuthFailure].
  Future<void> signIn({
    required String serverUrl,
    required String email,
    required String password,
  }) async {
    await _checkLocalNetwork(serverUrl);
    final pb = _connect(serverUrl);
    try {
      await pb
          .collection(usersCollection)
          .authWithPassword(email.trim(), password);
    } catch (error) {
      throw AuthFailure.from(error, badRequest: AuthFailure.wrongCredentials);
    }
    final record = pb.authStore.record!;

    // Another account's data must never show up here.
    final previousUser = _prefs.lastUserId;
    if (previousUser != null &&
        (previousUser != record.id || _prefs.serverUrl != serverUrl)) {
      await _localData.clearAll();
    }
    await _prefs.setMode(AppMode.server);
    await _prefs.setServerUrl(serverUrl);
    await _prefs.setLastUserId(record.id);
    await _prefs.setLastEmail(record.get<String>('email', email.trim()));

    final next = _stateFor(record);
    _temporaryPassword = next is PasswordChangeRequired ? password : null;
    _set(next);
    _startRefreshing();
  }

  /// Changes the password. The server then ends every session for the
  /// account (other devices are signed out); this device signs straight
  /// back in with the new password. Throws [AuthFailure].
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final pb = _pb;
    final account = _account;
    if (pb == null || account == null) {
      throw const AuthFailure(sessionEnded);
    }
    try {
      await pb.collection(usersCollection).update(
        account.id,
        body: {
          'oldPassword': currentPassword,
          'password': newPassword,
          'passwordConfirm': newPassword,
        },
      );
    } catch (error) {
      throw AuthFailure.from(error);
    }
    _temporaryPassword = null;
    try {
      await pb
          .collection(usersCollection)
          .authWithPassword(account.email, newPassword);
    } catch (_) {
      _endSession(passwordChangedSignInAgain);
      return;
    }
    _set(_stateFor(pb.authStore.record!));
  }

  /// Replaces a temporary password. [currentPassword] is only needed when
  /// the app no longer remembers the temporary one (after a restart).
  Future<void> replaceTemporaryPassword({
    required String newPassword,
    String? currentPassword,
  }) {
    final current = currentPassword ?? _temporaryPassword;
    if (current == null) {
      throw const AuthFailure('Enter the temporary password you signed in with.');
    }
    return changePassword(currentPassword: current, newPassword: newPassword);
  }

  /// Asks the server to email a confirmation link to [newEmail]. The email
  /// changes once the link is opened. Checks [password] first. Throws
  /// [AuthFailure].
  Future<void> requestEmailChange({
    required String password,
    required String newEmail,
  }) async {
    final pb = _pb;
    final account = _account;
    if (pb == null || account == null) {
      throw const AuthFailure(sessionEnded);
    }
    final users = pb.collection(usersCollection);
    try {
      await users.authWithPassword(account.email, password);
    } catch (error) {
      throw AuthFailure.from(
        error,
        badRequest: AuthFailure.wrongCurrentPassword,
      );
    }
    try {
      await users.requestEmailChange(newEmail.trim());
    } catch (error) {
      throw AuthFailure.from(error);
    }
  }

  /// Asks the server to email a password-reset link. The server answers the
  /// same whether or not the account exists. Throws [AuthFailure].
  Future<void> requestPasswordReset({
    required String serverUrl,
    required String email,
  }) async {
    await _checkLocalNetwork(serverUrl);
    final pb = (_pb != null && _pbUrl == serverUrl)
        ? _pb!
        : _factory(serverUrl, AuthStore());
    try {
      await pb.collection(usersCollection).requestPasswordReset(email.trim());
    } catch (error) {
      throw AuthFailure.from(error);
    }
  }

  /// Refreshes the session token. Offline is fine (the app keeps working
  /// from local data); a rejected token ends the session.
  Future<void> refreshSession() async {
    final pb = _pb;
    if (pb == null || !(_state is SignedIn || _state is PasswordChangeRequired)) {
      return;
    }
    try {
      await pb.collection(usersCollection).authRefresh();
    } on ClientException catch (error) {
      if (const {401, 403, 404}.contains(error.statusCode)) {
        _endSession(sessionEnded);
      }
    }
  }

  /// Changes made on this device that haven't reached the server yet, to
  /// warn about before signing out.
  Future<int> unsyncedChangeCount() => _localData.unsyncedChangeCount();

  /// Signs out: forgets the session and deletes this device's copy of the
  /// planner. The data stays on the server.
  Future<void> signOut() async {
    _stopRefreshing();
    _temporaryPassword = null;
    // Change state first, so the auth store's "cleared" event is not
    // mistaken for a session that ended on its own.
    _set(const ChoosingMode());
    await _localData.clearAll();
    _pb?.authStore.clear();
    await _sessions.clear();
    await _prefs.setMode(null);
    await _prefs.setLastUserId(null);
    await _prefs.setLastEmail(null);
    await _disconnect();
  }

  Future<void> _checkLocalNetwork(String serverUrl) async {
    if (!await _localNetwork.ensureAllowedFor(serverUrl)) {
      throw const AuthFailure(AuthFailure.localNetworkDenied);
    }
  }

  Account? get _account => switch (_state) {
    SignedIn(:final account) => account,
    PasswordChangeRequired(:final account) => account,
    _ => null,
  };

  PocketBase _connect(String url, {String? initial}) {
    if (_pb != null && _pbUrl == url) return _pb!;
    unawaited(_disconnect());
    final store = AsyncAuthStore(
      save: _sessions.write,
      clear: _sessions.clear,
      initial: initial,
    );
    final pb = _factory(url, store);
    _pb = pb;
    _pbUrl = url;
    _storeEvents = store.onChange.listen(_onStoreChange);
    return pb;
  }

  Future<void> _disconnect() async {
    final events = _storeEvents;
    _storeEvents = null;
    _pb = null;
    _pbUrl = null;
    await events?.cancel();
  }

  void _onStoreChange(AuthStoreEvent event) {
    final active = _state is SignedIn || _state is PasswordChangeRequired;
    if (!active) return;
    if (event.token.isEmpty) {
      // Cleared by the client after the server rejected the token.
      _endSession(sessionEnded);
    } else if (event.record != null && event.record!.id.isNotEmpty) {
      _set(_stateFor(event.record!));
    }
  }

  void _endSession(String message) {
    final account = _account;
    if (account == null) return;
    _stopRefreshing();
    _temporaryPassword = null;
    _set(SessionEnded(message: message, email: account.email));
    final pb = _pb;
    if (pb != null && pb.authStore.token.isNotEmpty) pb.authStore.clear();
  }

  AuthState _stateFor(RecordModel record) {
    final account = Account(
      id: record.id,
      email: record.get<String>('email', ''),
      name: record.get<String>('name', ''),
      serverUrl: _pbUrl ?? '',
    );
    return record.get<bool>('password_change_required', false)
        ? PasswordChangeRequired(account)
        : SignedIn(account);
  }

  static bool _tokenIsValid(AuthStore store) {
    if (store.token.isEmpty) return false;
    try {
      return store.isValid;
    } on Object {
      return false;
    }
  }

  void _startRefreshing() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) => refreshSession());
  }

  void _stopRefreshing() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  void _set(AuthState next) {
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopRefreshing();
    unawaited(_storeEvents?.cancel());
    super.dispose();
  }
}

/// A new local id in PocketBase's format (15 characters, a–z and 0–9), so
/// device-only records can later move to a server unchanged.
String newLocalId([Random? random]) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final r = random ?? Random.secure();
  return List.generate(15, (_) => chars[r.nextInt(chars.length)]).join();
}
