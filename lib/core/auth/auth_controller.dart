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
import 'package:life_hub/core/ids.dart';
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

  /// Device-only mode, part way through "Connect to a server": signed in to
  /// this account, but the planner hasn't moved yet (see ConnectController).
  Account? _connecting;

  /// The temporary password from this sign-in, kept in memory only so the
  /// "choose your own password" screen doesn't have to ask for it again.
  String? _temporaryPassword;

  AuthState get state => _state;
  AppEnvironment get environment => _env;
  AuthPrefs get prefs => _prefs;

  /// The signed-in PocketBase client, for the sync service.
  PocketBase? get client => _state is SignedIn ? _pb : null;

  /// While connecting a device-only planner to a server: the account signed
  /// in to, and its client. Null otherwise.
  Account? get connectingAccount => _state is DeviceOnly ? _connecting : null;
  PocketBase? get connectingClient => connectingAccount == null ? null : _pb;

  /// Whether the account being connected must choose a new password first.
  bool get connectingNeedsNewPassword => _connectingTemporary;
  bool _connectingTemporary = false;

  /// Whether the temporary password is still known from this sign-in.
  bool get knowsTemporaryPassword => _temporaryPassword != null;

  /// Restores the previous session, if any. Call once before showing the app.
  Future<void> init() async {
    final mode = _prefs.mode;
    final profileId = _prefs.deviceProfileId;
    final serverUrl = _prefs.serverUrl;

    if (mode == AppMode.deviceOnly && _env.allowsDeviceOnly && profileId != null) {
      await _restoreConnecting(serverUrl);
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
      if (connectingAccount != null) {
        await cancelConnect();
        throw const AuthFailure(passwordChangedSignInAgain);
      }
      _endSession(passwordChangedSignInAgain);
      return;
    }
    final record = pb.authStore.record!;
    if (connectingAccount != null) {
      _connecting = _accountFor(record);
      _connectingTemporary = false;
      notifyListeners();
      return;
    }
    _set(_stateFor(record));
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

  /// Finishes a "choose your password" email link (a new account or a
  /// forgotten password): sets [password] with the link's [token]. Nobody
  /// needs to be signed in. Throws [AuthFailure].
  Future<void> confirmPasswordReset({
    required String serverUrl,
    required String token,
    required String password,
  }) async {
    final pb = _factory(serverUrl, AuthStore());
    try {
      await pb.collection(usersCollection).confirmPasswordReset(token, password, password);
    } catch (error) {
      throw AuthFailure.from(error);
    }
  }

  /// Finishes a "confirm your new email" link, which needs the account's
  /// [password]. Sessions on other devices end (the server signs them out).
  /// Throws [AuthFailure].
  Future<void> confirmEmailChange({
    required String serverUrl,
    required String token,
    required String password,
  }) async {
    final pb = _factory(serverUrl, AuthStore());
    try {
      await pb.collection(usersCollection).confirmEmailChange(token, password);
    } catch (error) {
      throw AuthFailure.from(error, badRequest: AuthFailure.wrongCurrentPassword);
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

  /// "Connect to a server" step 1, from device-only mode: signs in to
  /// [serverUrl] without changing modes or touching local data. The
  /// planner moves later (ConnectController), then [finishConnect] switches
  /// to server mode. Throws [AuthFailure].
  Future<Account> signInToConnect({
    required String serverUrl,
    required String email,
    required String password,
  }) async {
    if (_state is! DeviceOnly) {
      throw StateError('Only a device-only planner can be connected.');
    }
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
    await _prefs.setServerUrl(serverUrl);
    _connecting = _accountFor(record);
    _connectingTemporary = _needsNewPassword(record);
    _temporaryPassword = _connectingTemporary ? password : null;
    notifyListeners();
    return _connecting!;
  }

  /// "Connect to a server", last step: the planner is on the server, so
  /// switch to server mode as the connected account.
  Future<void> finishConnect() async {
    final account = connectingAccount;
    if (account == null) throw StateError('Not connecting to a server.');
    await _prefs.setMode(AppMode.server);
    await _prefs.setServerUrl(account.serverUrl);
    await _prefs.setLastUserId(account.id);
    await _prefs.setLastEmail(account.email);
    _connecting = null;
    _connectingTemporary = false;
    _temporaryPassword = null;
    _set(SignedIn(account));
    _startRefreshing();
  }

  /// Leaves "Connect to a server" before anything moved: forgets the
  /// session and stays in device-only mode.
  Future<void> cancelConnect() async {
    _connecting = null;
    _connectingTemporary = false;
    _temporaryPassword = null;
    _pb?.authStore.clear();
    await _sessions.clear();
    await _disconnect();
    notifyListeners();
  }

  Future<void> _restoreConnecting(String? serverUrl) async {
    final saved = await _sessions.read();
    if (serverUrl == null || saved == null || saved.isEmpty) return;
    final pb = _connect(serverUrl, initial: saved);
    final record = pb.authStore.record;
    if (_tokenIsValid(pb.authStore) && record != null && record.id.isNotEmpty) {
      _connecting = _accountFor(record);
      _connectingTemporary = _needsNewPassword(record);
    } else {
      await cancelConnect();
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
    DeviceOnly() => _connecting,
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
    // Not awaited: nothing depends on it, and its done-future can belong to
    // the root zone, which never completes under a widget test's fake clock.
    final cancelling = events?.cancel();
    if (cancelling != null) unawaited(cancelling);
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
    final account = _accountFor(record);
    return _needsNewPassword(record)
        ? PasswordChangeRequired(account)
        : SignedIn(account);
  }

  Account _accountFor(RecordModel record) => Account(
    id: record.id,
    email: record.get<String>('email', ''),
    name: record.get<String>('name', ''),
    serverUrl: _pbUrl ?? '',
  );

  static bool _needsNewPassword(RecordModel record) =>
      record.get<bool>('password_change_required', false);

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
