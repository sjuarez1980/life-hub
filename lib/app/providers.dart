import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_controller.dart';

/// The app-wide [SyncController]. LifeHubApp provides it (tests too, by
/// pumping LifeHubApp or overriding this provider).
final syncControllerProvider = Provider<SyncController>(
  (ref) => throw UnimplementedError('Provided by LifeHubApp'),
);

/// The local database: screens read only from here.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => ref.watch(syncControllerProvider).database,
);

/// How repositories change synced data (local database plus outbox).
final localWriterProvider = Provider<LocalWriter>(
  (ref) => ref.watch(syncControllerProvider).writer,
);

/// Attached files' bytes on this device (downloaded from the server once
/// when needed).
final fileStoreProvider = Provider<FileStore>((ref) {
  final sync = ref.watch(syncControllerProvider);
  return FileStore(sync.database, sync.downloadFile);
});

/// The clock, so tests can fix "now" and "today".
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
