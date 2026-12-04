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

## Tests

- `flutter analyze` and `flutter test`: the app's unit and widget tests.
- `cd backend\tests; dart test`: server access rules (needs the local server).
- `scripts\run-integration-tests.ps1`: signs in for real on the emulator
  (needs the local server and `backend/.env.local`).
