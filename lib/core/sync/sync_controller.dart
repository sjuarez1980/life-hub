import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/connect_controller.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/network_signal.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/core/sync/pocketbase_sync_backend.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/core/sync/sync_status.dart';

/// Picks the backend for a sign-in state: PocketBase when signed in, none
/// in device-only mode, nothing while no planner is open.
typedef BackendFactory = SyncBackend? Function(AuthState state, AuthController auth);

SyncBackend? defaultBackendFor(AuthState state, AuthController auth) =>
    switch (state) {
      DeviceOnly() => const NoSyncBackend(),
      SignedIn() when auth.client != null => PocketBaseSyncBackend(auth.client!),
      _ => null,
    };

/// Keeps sync running for whoever is signed in.
///
/// Chooses the [SyncBackend] from the sign-in state, and syncs:
/// - when a planner opens (app start or sign-in),
/// - when the app comes back to the foreground,
/// - when the network comes back,
/// - [debounce] after the last local change,
/// - when the server reports a change (live updates),
/// - every [interval] while the app is in the foreground,
/// - when asked ([syncNow], the retry button).
///
/// It is also the [WriteContext] for [writer], so repositories get the right
/// owner and never learn which backend is active.
class SyncController extends ChangeNotifier implements WriteContext {
  SyncController({
    required this._db,
    required this._auth,
    this._backendFor = defaultBackendFor,
    ConnectBackendFactory connectBackendFor = PocketBaseSyncBackend.new,
    this._network = const NoNetworkSignal(),
    this._debounce = const Duration(seconds: 2),
    this._interval = const Duration(minutes: 5),
    this._liveDelay = const Duration(milliseconds: 500),
    bool watchLifecycle = true,
    DateTime Function()? clock,
    this._setups = const [],
    this._log = debugSyncLog,
  }) {
    writer = LocalWriter(_db, this, clock: clock);
    connect = ConnectController(
      db: _db,
      auth: _auth,
      backendFor: connectBackendFor,
      setups: _setups,
      log: _log,
    );
    if (watchLifecycle) {
      _lifecycle = AppLifecycleListener(
        onResume: _resumed,
        onHide: _hidden,
      );
    }
    _networkEvents = _network.onlineChanges.listen((online) {
      if (online) unawaited(syncNow());
    });
    _auth.addListener(_authChanged);
    _authChanged();
  }

  final AppDatabase _db;
  final AuthController _auth;
  final BackendFactory _backendFor;
  final NetworkSignal _network;
  final Duration _debounce;
  final Duration _interval;
  final Duration _liveDelay;
  final List<PlannerSetup> _setups;
  final void Function(String message) _log;

  /// How repositories change synced data.
  late final LocalWriter writer;

  /// "Connect to a server later" for device-only planners. Call
  /// `connect.init()` once at startup to resume an unfinished move.
  late final ConnectController connect;

  AppLifecycleListener? _lifecycle;
  late final StreamSubscription<bool> _networkEvents;
  StreamSubscription<String>? _liveEvents;
  Timer? _debounceTimer;
  Timer? _intervalTimer;
  bool _foreground = true;

  Object? _sessionKey;
  SyncBackend? _backend;
  SyncService? _service;
  Future<void>? _setupsRun;

  SyncStatus get status => _service?.status.value ?? SyncStatus.idle;

  /// The local database, for repositories.
  AppDatabase get database => _db;

  /// The active service, for the connect-to-a-server flow and tests.
  SyncService? get service => _service;

  /// Downloads a stored file from the server (with a file token, so
  /// protected files work). Null when there is no server (device-only, or
  /// no planner open); throws when the download fails.
  Future<Uint8List?> downloadFile(String collection, String id, String fileName) async {
    final backend = _backend;
    if (backend == null || !backend.tracksChanges) return null;
    return backend.downloadFile(collection, id, fileName);
  }

  // WriteContext

  @override
  String get ownerId =>
      _auth.state.ownerId ?? (throw StateError('No planner is open.'));

  @override
  bool get tracksChanges => _backend?.tracksChanges ?? false;

  @override
  void localChanged() {
    if (!tracksChanges) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () => unawaited(syncNow()));
  }

  /// Syncs now. Never throws: problems show in [status].
  Future<void> syncNow({bool retryFailed = false}) async {
    final service = _service;
    if (service == null) return;
    try {
      await service.sync(retryFailed: retryFailed);
    } on SyncUnauthorized {
      // Let sign-in decide: a rejected session ends and the router shows
      // the sign-in screen.
      await _auth.refreshSession();
      return;
    }
    if (service == _service && service.pulledEverything) {
      await (_setupsRun ??= _runSetups(service));
    }
  }

  /// Runs every [PlannerSetup] once for this session (see
  /// PlannerSetup.plannerReady). A failure is logged and tried again after
  /// the next sync.
  Future<void> _runSetups(SyncService service) async {
    final ready = PlannerReady(
      db: _db,
      writer: writer,
      ownerId: ownerId,
      server: service.backend.tracksChanges,
    );
    for (final setup in _setups) {
      try {
        await setup.plannerReady(ready);
      } on Object catch (error, stack) {
        if (service != _service) return;
        _log('planner setup failed: $error\n$stack');
        _setupsRun = null;
      }
    }
  }

  void _authChanged() {
    final state = _auth.state;
    final key = switch (state) {
      SignedIn(:final account) => ('server', account.id, account.serverUrl),
      DeviceOnly(:final profileId) => ('device', profileId),
      _ => null,
    };
    if (key == _sessionKey) return;
    _sessionKey = key;
    _setupsRun = null;
    unawaited(_stop());
    final backend = key == null ? null : _backendFor(state, _auth);
    if (backend != null) _start(backend);
    notifyListeners();
  }

  void _start(SyncBackend backend) {
    _backend = backend;
    final service = SyncService(db: _db, backend: backend, log: _log);
    _service = service;
    service.status.addListener(notifyListeners);
    if (backend.tracksChanges) {
      _liveEvents = backend
          .changes([for (final t in _db.syncedTables) t.actualTableName])
          .listen(
            (_) {
              _debounceTimer?.cancel();
              _debounceTimer = Timer(_liveDelay, () => unawaited(syncNow()));
            },
            onError: (Object error) => _log('live updates: $error'),
          );
      _restartInterval();
    }
    unawaited(syncNow());
  }

  Future<void> _stop() async {
    _debounceTimer?.cancel();
    _intervalTimer?.cancel();
    final backend = _backend;
    final service = _service;
    _backend = null;
    _service = null;
    service?.status.removeListener(notifyListeners);
    service?.close();
    final cancelling = _liveEvents?.cancel();
    _liveEvents = null;
    await cancelling;
    await backend?.close();
  }

  void _restartInterval() {
    _intervalTimer?.cancel();
    if (!_foreground || !tracksChanges) return;
    _intervalTimer = Timer.periodic(_interval, (_) => unawaited(syncNow()));
  }

  void _resumed() {
    _foreground = true;
    _restartInterval();
    unawaited(syncNow());
  }

  void _hidden() {
    _foreground = false;
    _intervalTimer?.cancel();
  }

  @override
  void dispose() {
    _auth.removeListener(_authChanged);
    connect.dispose();
    _lifecycle?.dispose();
    unawaited(_networkEvents.cancel());
    unawaited(_stop());
    super.dispose();
  }
}
