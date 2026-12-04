import 'package:drift_flutter/drift_flutter.dart';
import 'package:life_hub/core/database/app_database.dart';

/// Opens the app's database file.
///
/// Android: a SQLite file in the app's private files folder.
/// Web: SQLite compiled to WebAssembly, running in a worker, stored in the
/// browser's private file system (OPFS) where available and IndexedDB
/// otherwise. The two files it loads, web/sqlite3.wasm and
/// web/drift_worker.js, come from scripts/build-web-assets.ps1.
AppDatabase openAppDatabase() => AppDatabase(
  driftDatabase(
    name: 'life_hub',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  ),
);
