import 'package:shared_preferences/shared_preferences.dart';

/// How this install of the app is used.
enum AppMode { server, deviceOnly }

/// Non-secret sign-in settings kept on the device. The session token itself
/// lives in a [SessionStorage], never here.
abstract interface class AuthPrefs {
  AppMode? get mode;
  Future<void> setMode(AppMode? mode);

  /// The local profile id used in device-only mode.
  String? get deviceProfileId;
  Future<void> setDeviceProfileId(String? id);

  /// The server address last signed in to.
  String? get serverUrl;
  Future<void> setServerUrl(String? url);

  /// The PC's LAN address, for debug builds on a real phone.
  String? get lanHost;
  Future<void> setLanHost(String? host);

  /// The account whose data is in the local database, so signing in as
  /// someone else clears it first.
  String? get lastUserId;
  Future<void> setLastUserId(String? id);

  /// Filled in on the sign-in screen after a session ends.
  String? get lastEmail;
  Future<void> setLastEmail(String? email);
}

/// [AuthPrefs] backed by shared_preferences (localStorage on web).
class SharedPrefsAuthPrefs implements AuthPrefs {
  SharedPrefsAuthPrefs._(this._prefs);

  static const _mode = 'auth_mode';
  static const _profile = 'auth_device_profile_id';
  static const _server = 'auth_server_url';
  static const _lan = 'auth_lan_host';
  static const _lastUser = 'auth_last_user_id';
  static const _lastEmail = 'auth_last_email';

  static Future<SharedPrefsAuthPrefs> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_mode, _profile, _server, _lan, _lastUser, _lastEmail},
      ),
    );
    return SharedPrefsAuthPrefs._(prefs);
  }

  final SharedPreferencesWithCache _prefs;

  Future<void> _set(String key, String? value) =>
      value == null ? _prefs.remove(key) : _prefs.setString(key, value);

  @override
  AppMode? get mode => switch (_prefs.getString(_mode)) {
    'server' => AppMode.server,
    'deviceOnly' => AppMode.deviceOnly,
    _ => null,
  };

  @override
  Future<void> setMode(AppMode? mode) => _set(_mode, mode?.name);

  @override
  String? get deviceProfileId => _prefs.getString(_profile);

  @override
  Future<void> setDeviceProfileId(String? id) => _set(_profile, id);

  @override
  String? get serverUrl => _prefs.getString(_server);

  @override
  Future<void> setServerUrl(String? url) => _set(_server, url);

  @override
  String? get lanHost => _prefs.getString(_lan);

  @override
  Future<void> setLanHost(String? host) => _set(_lan, host);

  @override
  String? get lastUserId => _prefs.getString(_lastUser);

  @override
  Future<void> setLastUserId(String? id) => _set(_lastUser, id);

  @override
  String? get lastEmail => _prefs.getString(_lastEmail);

  @override
  Future<void> setLastEmail(String? email) => _set(_lastEmail, email);
}

/// In-memory [AuthPrefs] for tests.
class InMemoryAuthPrefs implements AuthPrefs {
  InMemoryAuthPrefs({
    this.mode,
    this.deviceProfileId,
    this.serverUrl,
    this.lanHost,
    this.lastUserId,
    this.lastEmail,
  });

  @override
  AppMode? mode;
  @override
  String? deviceProfileId;
  @override
  String? serverUrl;
  @override
  String? lanHost;
  @override
  String? lastUserId;
  @override
  String? lastEmail;

  @override
  Future<void> setMode(AppMode? value) async => mode = value;
  @override
  Future<void> setDeviceProfileId(String? value) async =>
      deviceProfileId = value;
  @override
  Future<void> setServerUrl(String? value) async => serverUrl = value;
  @override
  Future<void> setLanHost(String? value) async => lanHost = value;
  @override
  Future<void> setLastUserId(String? value) async => lastUserId = value;
  @override
  Future<void> setLastEmail(String? value) async => lastEmail = value;
}
