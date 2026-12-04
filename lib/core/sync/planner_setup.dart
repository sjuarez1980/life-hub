import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// What a [PlannerSetup] gets once the planner is open and up to date.
class PlannerReady {
  const PlannerReady({
    required this.db,
    required this.writer,
    required this.ownerId,
    required this.server,
  });

  final AppDatabase db;
  final LocalWriter writer;

  /// The account id, or the local profile id in device-only mode.
  final String ownerId;

  /// True when the planner syncs with a server (and the first full pull of
  /// this session has finished); false in device-only mode.
  final bool server;

  /// Whether the server has ever sent this device a record of
  /// [collection] for this account, deleted ones included: the pull cursor
  /// moves past every record the server returns.
  Future<bool> serverEverHad(String collection) async {
    final cursor = await (db.select(db.syncCursors)
          ..where((c) => c.collection.equals(collection)))
        .getSingleOrNull();
    return cursor != null;
  }
}

/// Work a feature does around the sync engine without the engine knowing
/// the feature (for example adding default categories to a new planner).
abstract interface class PlannerSetup {
  /// Called once per opened planner: at once in device-only mode, and with
  /// a server after the first sync of the session that pulled everything.
  /// Must be safe to run again (on every launch, on several devices).
  Future<void> plannerReady(PlannerReady ready);

  /// Called inside the transaction that moves a device-only planner to an
  /// account, after every record's owner changed from [from] to [to] and
  /// before the records are queued for upload.
  Future<void> ownerChanged(
    AppDatabase db, {
    required String from,
    required String to,
  });
}
