import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the PocketBase session (token and user record, as one JSON string)
/// is kept between launches.
abstract interface class SessionStorage {
  Future<String?> read();
  Future<void> write(String data);
  Future<void> clear();
}

/// Android: the Keystore-encrypted flutter_secure_storage.
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'pb_session';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String data) => _storage.write(key: _key, value: data);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Web: PocketBase's own approach, the browser's localStorage (through
/// shared_preferences). Browsers have no Keystore equivalent.
class BrowserSessionStorage implements SessionStorage {
  BrowserSessionStorage._(this._prefs);

  static const _key = 'pb_auth';

  static Future<BrowserSessionStorage> create() async =>
      BrowserSessionStorage._(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: {_key},
          ),
        ),
      );

  final SharedPreferencesWithCache _prefs;

  @override
  Future<String?> read() async => _prefs.getString(_key);

  @override
  Future<void> write(String data) => _prefs.setString(_key, data);

  @override
  Future<void> clear() => _prefs.remove(_key);
}

/// In-memory [SessionStorage] for tests.
class InMemorySessionStorage implements SessionStorage {
  InMemorySessionStorage([this.data]);

  String? data;

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String value) async => data = value.isEmpty ? null : value;

  @override
  Future<void> clear() async => data = null;
}
