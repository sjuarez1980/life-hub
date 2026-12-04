// The web worker that runs the local database in the browser.
//
// Compiled to web/drift_worker.js by scripts/build-web-assets.ps1; the
// app loads that file (see lib/core/database/open_database.dart).
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
