# The Life Hub

A single-user personal planner for Android and the web, built with Flutter
and a self-hosted PocketBase backend.

- Product spec: [docs/SPEC.md](docs/SPEC.md)
- Progress: [docs/PROGRESS.md](docs/PROGRESS.md)
- Working rules: [CLAUDE.md](CLAUDE.md)
- Backend: [backend/README.md](backend/README.md)

## Running it

Debug builds sign in to the local PocketBase server
(`backend\scripts\run-local.ps1`): `http://10.0.2.2:8090` on the Android
emulator, `http://127.0.0.1:8090` in Chrome, or your PC's LAN address on a
real phone (start the server with `-Http 0.0.0.0:8090` for that).

Release builds take the server address at build time:

```powershell
flutter build apk --release --dart-define=SERVER_URL=https://planner.example.com
```

Without `SERVER_URL`, the sign-in screen asks for the address. Either way,
"Advanced: use a different server" accepts any `https://` address.

### Generated code and web files

- The local database (Drift) uses generated code. After changing
  `lib/core/database/tables.dart`, run `dart run build_runner build` to
  update `app_database.g.dart`.
- The web build needs `web/sqlite3.wasm` and `web/drift_worker.js` (both
  checked in). `scripts\build-web-assets.ps1` downloads the wasm file again
  (checking its checksum) and recompiles the worker; run it after upgrading
  Drift or sqlite3.
- On the web the database wants the COOP/COEP headers; PocketBase sends them
  (`backend/pb_hooks/web_headers.pb.js`). Without them it still works, more
  slowly.

## Tests

- `flutter analyze` and `flutter test`: the app's unit and widget tests.
- `cd backend\tests; dart test`: server access rules (every collection,
  including categories, tags and tasks), field checks and the sync conflict
  rule (needs the local server).
- `flutter test --dart-define=SERVER_TESTS=true test/server`: sync between
  pretend devices against the real local server, including connecting a
  device-only planner with 200 records (needs the local server and
  `backend/.env.local`; set `PB_URL` for another port). Skipped in a plain
  `flutter test`.
- `scripts\run-integration-tests.ps1`: signs in and syncs for real on the
  emulator (needs the local server and `backend/.env.local`).
