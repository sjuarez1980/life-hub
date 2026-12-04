# Step 0.6 plan: offline-first data layer and sync

Status: proposed, waiting for approval. Nothing below is built yet.

## 0. Packages and downloads (need your OK)

| Package | Version | Why |
|---|---|---|
| drift | ^2.35.4 | Typed SQLite database, transactions, streams for screens |
| drift_flutter | ^0.3.1 | Opens the database on Android (app files folder) and web (wasm worker) |
| sqlite3 | ^3.9.2 | SQLite itself. Its build step fetches a prebuilt, hash-checked native SQLite for Android and for host tests |
| connectivity_plus | ^7.3.2 | "Back online" signal to trigger a sync |
| drift_dev (dev) | ^2.35.3 | Code generator for the tables |
| build_runner (dev) | ^2.17.1 | Runs the generator (`dart run build_runner build`) |

Download: `sqlite3.wasm` (758,836 bytes) from the GitHub release
`simolus3/sqlite3.dart` tag `sqlite3-3.9.2`, into `web/`, with its SHA-256
recorded in a script. `drift_worker.js` is compiled by us from a 3-line
Dart file (`web/drift_worker.dart`) with `dart compile js`, so nothing else
is downloaded. A script `scripts/build-web-assets.ps1` does both and
checks the hash.

Web storage: drift picks OPFS when the browser allows it and falls back to
IndexedDB. Best OPFS mode needs two response headers (COOP/COEP); I'll add
them to the PocketBase static serving with a small hook, and the app works
without them (IndexedDB).

## 1. Local database (`lib/core/database/`)

- `AppDatabase` (Drift), opened with `driftDatabase(...)`; one instance,
  created in `main.dart`, closed on dispose. Tests use an in-memory
  database.
- Base columns, as a Drift mixin `OwnedRecord` that every synced table
  uses:
  - `id` text primary key, 15 chars `[a-z0-9]`, generated on the device
    with `Random.secure()` (reuses `newLocalId()`).
  - `owner` text. The user id, or the local profile id in device-only mode.
  - `deleted` bool. Soft delete, so deletes reach other devices.
  - `client_updated` UTC timestamp. When this device last changed it.
  - `server_updated` UTC timestamp, nullable. The server's `updated`
    the last time we saw it.
  - `sync_state`: `synced`, `pending` or `error`.
- Plus `sync_probe` (title) as the first real table.
- Housekeeping tables:
  - `outbox`: `seq` autoincrement, `collection`, `record_id`, `op`
    (`upsert` / `delete` / `file`), `queued_at`, `attempts`,
    `last_error`.
  - `sync_cursors`: per collection, the last `(updated, id)` pulled.
  - `pending_files`: file bytes waiting to upload (collection,
    record id, field, name, bytes). Stored in the database so it works on
    the web too.
- `AppDatabase` implements `LocalData` (unsynced count = outbox rows;
  `clearAll()` empties every table), replacing `NoLocalDataYet`.

## 2. Writing data (`lib/core/sync/local_writer.dart`)

- Repositories call `LocalWriter.save(table, row)` and
  `LocalWriter.delete(table, id)`.
- Each call is one transaction: write the row (set `client_updated = now`,
  `sync_state = pending`) and add an outbox entry. If the record already
  has an outbox entry, the old entry stays (its position keeps the order)
  and no new one is added. The push always sends the row as it is now, so
  three quick edits become one request.
- Whether to add outbox entries comes from the active backend
  (`backend.tracksChanges`): false for `NoSyncBackend`, so device-only
  mode keeps the outbox empty. Repositories don't see this.
- The owner comes from the signed-in account or the local profile.
  Repositories never set it.
- After each write, the writer notifies the sync scheduler, which
  debounces 2 seconds.

## 3. SyncBackend interface (`lib/core/sync/sync_backend.dart`)

```dart
abstract interface class SyncBackend {
  bool get tracksChanges;
  Future<PushResult> push(String collection, Map<String, Object?> record);
  Future<PullPage> pull(String collection, SyncCursor? after, {int limit});
  Stream<String> changes(List<String> collections); // collection names
  Future<void> uploadFile(FileUpload file);
  Future<Uint8List> downloadFile(String collection, String id, String name);
  Future<bool> hasAnyData(List<String> collections);
}
```

- `NoSyncBackend`: `tracksChanges = false`; every call is a no-op or
  empty, and it never touches the network.
- `PocketBaseSyncBackend`: uses the signed-in client from
  `AuthController`.
  - **push**: `update(id)`. If that returns 404, `create` with the same
    id. If the create says the id already exists (an earlier attempt that
    was interrupted), `update`. Deletes are pushes with `deleted = true`.
  - **pull**: `getList` with filter
    `updated > c.updated || (updated = c.updated && id > c.id)`, sorted
    `updated,id`, 200 per page. The `id` tie-break means records that
    share a millisecond can't be skipped at a page edge.
  - **changes**: PocketBase realtime `subscribe('*')` per collection,
    unsubscribed when the backend is closed.
  - **files**: multipart update of the record's file field, and download
    by URL with the auth token.
- Later, a Google Drive backend implements the same interface. Nothing
  above the interface imports PocketBase.

## 4. SyncService (`lib/core/sync/sync_service.dart`)

One sync run, never two at once (a second request while running queues
exactly one more run):

1. **Push** the outbox in `seq` order. On success, store the returned
   `updated` as `server_updated`, set `synced`, and remove the entry.
   - Network error: stop and try again later; the status shows offline.
   - Rejected (4xx other than the stale-write case): mark the row
     `error`, record `last_error`, and move on.
2. **Pull** each collection, page by page. Each page's rows and its cursor
   are saved in one transaction, so an interrupted pull resumes from the
   last full page.
   - Server rows marked deleted remove the local row.
3. **Files**: upload `pending_files` after their record exists.

Status is a `ValueListenable<SyncStatus>`: deviceOnly, synced, syncing,
offline, or error (with a message and retry).

### Conflict rule: one decision for you

You wrote "the newer `server_updated` wins". `server_updated` is when the
change *reached the server*, so with that rule the device that syncs last
wins, even if its edit is older. Your test says "an offline edit made on
both devices resolves to the newer one", meaning the newer **edit**.

My recommendation:

- Compare `client_updated` (when the edit was made). The newer edit wins.
  Ties go to the server.
- `server_updated` is used only as the pull cursor.
- A small server hook (`pb_hooks/stale_write.pb.js`) rejects an update
  whose `client_updated` is older than the stored one, with HTTP 409.
  - The device treats 409 as "server wins": it drops its outbox entry,
    takes the server copy on the next pull, and logs the conflict in
    debug builds.
  - This makes the check safe even when two devices push at the same
    moment.
- On pull, a local row with a pending change is replaced only if the
  server copy has a newer `client_updated`. Otherwise the local edit is
  kept and pushed.
- Known limit: a device with a badly wrong clock can win or lose
  unfairly. Fine for one person's devices; noted in the docs.

## 5. When sync runs (`lib/core/sync/sync_scheduler.dart`)

- App start (after sign-in).
- Back to the foreground (`AppLifecycleListener`).
- Connectivity regained (connectivity_plus).
- 2 s after the last local write (debounced).
- Every 5 minutes while in the foreground.
- A realtime event (pulls just that collection).
- Retry button on the status indicator.

Realtime subscriptions are opened while online and closed when offline,
backgrounded or signed out.

## 6. Connect to a server later (device-only to server)

Replaces the placeholder at Settings › Connect to a server:

1. Sign in (the same form as the sign-in screen). In this flow, signing
   in does **not** clear local data.
2. Check whether the account already has data on the server. If it does,
   ask: "Merge this phone's planner into your account" or "Cancel". Cancel
   signs that session out and leaves device-only mode exactly as it was.
3. One transaction (so it either happens completely or not at all):
   - Change `owner` on every local record and pending file from the
     profile id to the user id.
   - Queue an outbox entry for every record.
   - Save the stage `uploading` with the account id.
4. Progress screen ("Uploading 120 of 200"). It drains the outbox, then
   pulls everything, so a merge brings in the account's existing data.
5. When finished: mode = server, backend = PocketBase, stage cleared.

If the app is closed or the network drops during step 4, the next launch
sees the stage and returns to the progress screen. Ids were made on the
device and a push is create-or-update, so records already sent are
updated rather than duplicated. A test checks the count on the server.

## 7. Sync status in the header

A small chip in `PageHeader`: Synced (check), Syncing (spinner),
Offline (cloud-off), Error (tap to retry, with the message in a tooltip),
On this device only. It uses theme colors only and is icon-only at compact
width.

## 8. Sync Probe screen (debug only)

`/debug/sync-probe`, shown only when `kDebugMode`, next to the design
gallery button in Settings. It lists `sync_probe` rows live from Drift,
with add, edit (rename) and delete, plus each row's `sync_state` and a
"Sync now" button.

## 9. Tests

Unit tests (fake backend, in-memory Drift):

- Id generation: format, length, alphabet, no repeats in 100k.
- Writer: row and outbox in one transaction (a failing write leaves
  neither); edits coalesce; device-only adds no outbox entries.
- Outbox order is kept; a failure in the middle stops at the right place
  and resumes.
- Cursor paging: 3 pages with ties on `updated` across a page edge; no
  record is missed or repeated; the cursor is saved per collection; an
  interrupted pull resumes.
- Conflicts: newer local edit wins; newer server edit wins; ties; 409
  handling.
- Scheduler: debounce, the 5-minute timer and the triggers (fake clock).
- Connect-later state machine: interrupted at every stage, then resumed.
- Widget tests: status indicator in every state at compact, medium and
  expanded widths; Sync Probe screen; connect flow (merge or cancel
  prompt, progress).

Backend test (Dart, against the local server): the stale-write hook
returns 409 and keeps the newer record.

Server sync tests (host-run Flutter tests tagged `server`, real
PocketBase, separate in-memory databases as "devices"):

1. Device 1 creates, edits and deletes while device 2 is offline; device 2
   syncs and matches exactly (rows and tombstones).
2. Both devices edit the same record offline; both sync; both end with the
   newer edit.
3. A device-only database with 200 records connects; the upload is cut off
   after about 100; it resumes; the server has exactly 200 records (no
   duplicates); a second device then pulls all 200.

These run on the PC, so they're fast and repeatable. The emulator
integration test also gets a short step (add a probe record on the device,
check it reaches the server) to prove native SQLite on Android.

## 10. Backend changes

- Migration: add an optional file field `attachment` to `sync_probe`, to
  prove file upload and download.
- Hook: `stale_write.pb.js` (409 on older `client_updated`), applied to
  every collection that has the base fields.
- Hook: COOP/COEP headers on the static web app.

## 11. Order of work

1. Packages, wasm file, Drift setup and base tables; web and Android open
   the database.
2. Writer, outbox and ids, with tests.
3. SyncBackend and its two implementations, plus the backend hooks and
   migration.
4. SyncService, then the scheduler.
5. Status indicator and Sync Probe screen.
6. Connect-later flow.
7. Server sync tests, then the emulator run and a browser check.

Then `flutter analyze` and `flutter test`, plus a manual checklist.
Nothing is committed until you say so.
