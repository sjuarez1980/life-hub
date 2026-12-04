import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/core/sync/pocketbase_sync_backend.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:pocketbase/pocketbase.dart';

/// Where "Connect to a server" stands.
enum ConnectStep {
  /// Not started: show the sign-in form.
  signIn,

  /// Signed in with a temporary password: choose a new one first.
  newPassword,

  /// Looking at what the account already has on the server.
  checking,

  /// The account already has data: merge this planner into it, or cancel.
  askMerge,

  /// Moving the planner: re-owned and uploading, with progress.
  uploading,

  /// The connection dropped part way. Everything is safe; resume later.
  paused,

  /// Finished: the app now syncs with the server.
  done,
}

/// Makes the sync backend for the account being connected.
typedef ConnectBackendFactory = SyncBackend Function(PocketBase client);

/// "Connect to a server later", for device-only planners.
///
/// 1. Sign in (AuthController.signInToConnect); local data stays.
/// 2. If the account already has data, ask whether to merge or cancel.
/// 3. In one transaction: every local record gets the account as owner and
///    is queued for upload, and the stage `uploading` is saved.
/// 4. Upload everything (with progress), then pull the account's data.
/// 5. Switch to server mode (AuthController.finishConnect).
///
/// Safe to interrupt: the stage and queue are in the database, so the next
/// launch resumes step 4. Records keep the ids made on this device and the
/// upload is create-or-update, so nothing is created twice.
class ConnectController extends ChangeNotifier {
  ConnectController({
    required this._db,
    required this._auth,
    this._backendFor = PocketBaseSyncBackend.new,
    this._pageSize = 200,
    this._setups = const [],
    this._log = debugSyncLog,
  }) {
    _auth.addListener(_authChanged);
  }

  static const stageKey = 'connect_stage';
  static const userKey = 'connect_user';
  static const uploadingStage = 'uploading';

  static const pausedMessage =
      'The connection dropped. Everything is safe on this phone; '
      'continue when you are back online.';
  static const wrongAccountMessage =
      'Sign in with the account this planner is moving to';

  final AppDatabase _db;
  final AuthController _auth;
  final ConnectBackendFactory _backendFor;
  final int _pageSize;
  final List<PlannerSetup> _setups;
  final void Function(String message) _log;

  ConnectStep _step = ConnectStep.signIn;
  int _done = 0;
  int _total = 0;
  String? _message;
  String? _resumeUserId;
  bool _busy = false;

  ConnectStep get step => _step;

  /// Upload progress: records handled so far and in all.
  int get done => _done;
  int get total => _total;

  /// A problem to show (paused, wrong account, ...).
  String? get message => _message;

  /// True from the moment the planner starts moving until it has moved.
  /// The router keeps the app on the connect screen meanwhile.
  bool get inProgress =>
      _resumeUserId != null ||
      _step == ConnectStep.uploading ||
      _step == ConnectStep.paused;

  /// Reads a move left unfinished last time. Call once at startup, after
  /// AuthController.init.
  Future<void> init() async {
    if (await _db.readMeta(stageKey) != uploadingStage) return;
    _resumeUserId = await _db.readMeta(userKey);
    final account = _auth.connectingAccount;
    if (account != null && account.id == _resumeUserId) {
      _step = ConnectStep.paused;
      _message = null;
    } else {
      _step = ConnectStep.signIn;
      _message = '$wrongAccountMessage to continue.';
    }
    notifyListeners();
  }

  /// Step 1: sign in. Throws [AuthFailure] for the form to show.
  Future<void> signIn({
    required String serverUrl,
    required String email,
    required String password,
  }) async {
    final account = await _auth.signInToConnect(
      serverUrl: serverUrl,
      email: email,
      password: password,
    );
    final resumeFor = _resumeUserId;
    if (resumeFor != null && account.id != resumeFor) {
      await _auth.cancelConnect();
      throw const AuthFailure('$wrongAccountMessage (the one you started with).');
    }
    _message = null;
    if (_auth.connectingNeedsNewPassword) {
      _set(ConnectStep.newPassword);
      return;
    }
    await _afterSignIn();
  }

  /// Step 1b: replace a temporary password. Throws [AuthFailure].
  Future<void> setNewPassword(String newPassword) async {
    await _auth.replaceTemporaryPassword(newPassword: newPassword);
    await _afterSignIn();
  }

  /// Step 2 answer: merge this planner into the account's data.
  Future<void> merge() => _start();

  /// Step 2 answer (or leaving before anything moved): stay device-only.
  Future<void> cancel() async {
    if (_resumeUserId != null) return; // already moving; only resume
    await _auth.cancelConnect();
    _message = null;
    _set(ConnectStep.signIn);
  }

  /// Continues an upload that was interrupted.
  Future<void> resume() => _upload();

  Future<void> _afterSignIn() async {
    if (_resumeUserId != null) return _upload();
    final client = _auth.connectingClient!;
    _set(ConnectStep.checking);
    final backend = _backendFor(client);
    try {
      final existing = await backend.hasAnyData([
        for (final t in _db.syncedTables) t.actualTableName,
      ]);
      if (existing) {
        _set(ConnectStep.askMerge);
      } else {
        await _start();
      }
    } on SyncOffline {
      _message = pausedMessage;
      _set(ConnectStep.signIn);
      await _auth.cancelConnect();
    } finally {
      await backend.close();
    }
  }

  /// Step 3: re-own and queue everything, in one transaction.
  Future<void> _start() async {
    final account = _auth.connectingAccount;
    if (account == null) throw StateError('Not signed in to a server.');
    final profile = _auth.state.ownerId;
    await _db.transaction(() async {
      final now = Variable<DateTime>(DateTime.now().toUtc());
      for (final table in _db.syncedTables) {
        await _db.customUpdate(
          'UPDATE "${table.actualTableName}" '
          "SET owner = ?, sync_state = 'pending'",
          variables: [Variable<String>(account.id)],
          updates: {table},
          updateKind: UpdateKind.update,
        );
      }
      if (profile != null) {
        for (final setup in _setups) {
          await setup.ownerChanged(_db, from: profile, to: account.id);
        }
      }
      for (final table in _db.syncedTables) {
        final name = '"${table.actualTableName}"';
        // Oldest first, so related records arrive in the order they were made.
        await _db.customUpdate(
          'INSERT INTO outbox (collection, record_id, queued_at) '
          'SELECT ?, id, ? FROM $name WHERE true ORDER BY client_updated, id '
          'ON CONFLICT (collection, record_id) DO NOTHING',
          variables: [Variable<String>(table.actualTableName), now],
          updates: {_db.outbox},
          updateKind: UpdateKind.insert,
        );
      }
      await _db.writeMeta(userKey, account.id);
      await _db.writeMeta(stageKey, uploadingStage);
    });
    _resumeUserId = account.id;
    await _upload();
  }

  /// Step 4 and 5: upload, pull the account's data, switch modes.
  Future<void> _upload() async {
    if (_busy) return;
    final client = _auth.connectingClient;
    if (client == null) {
      _message = '$wrongAccountMessage to continue.';
      _set(ConnectStep.signIn);
      return;
    }
    _busy = true;
    _message = null;
    _set(ConnectStep.uploading);
    final backend = _backendFor(client);
    final service = SyncService(
      db: _db,
      backend: backend,
      pageSize: _pageSize,
      log: _log,
    );
    try {
      await service.pushOutbox(
        onProgress: (done, total) {
          _done = done;
          _total = total;
          notifyListeners();
        },
      );
      await service.uploadFiles();
      for (final table in _db.syncedTables) {
        await service.pull(table.actualTableName);
      }
      await _db.transaction(() async {
        await _db.writeMeta(stageKey, null);
        await _db.writeMeta(userKey, null);
      });
      _resumeUserId = null;
      await _auth.finishConnect();
      _set(ConnectStep.done);
    } on SyncOffline catch (error) {
      _log('connect paused: ${error.cause}');
      _message = pausedMessage;
      _set(ConnectStep.paused);
    } on SyncUnauthorized {
      await _auth.cancelConnect();
      _message = '$wrongAccountMessage again to continue.';
      _set(ConnectStep.signIn);
    } finally {
      _busy = false;
      await backend.close();
    }
  }

  void _authChanged() {
    // Signed out of the connecting session elsewhere (for example the
    // password changed on another device): sign in again to continue.
    if (_auth.state is DeviceOnly &&
        _auth.connectingAccount == null &&
        const {ConnectStep.newPassword, ConnectStep.askMerge}.contains(_step)) {
      _set(ConnectStep.signIn);
    }
  }

  void _set(ConnectStep step) {
    _step = step;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_authChanged);
    super.dispose();
  }
}
