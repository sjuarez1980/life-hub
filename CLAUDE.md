# The Life Hub — standing rules

The Life Hub is a single-user personal planner for Android phones, Android
tablets and the web, built from one Flutter codebase with a self-hosted
PocketBase backend. `docs/SPEC.md` describes the product (it still says
"My Life Planner"; the app is called **The Life Hub** everywhere).
Progress is tracked in `docs/PROGRESS.md`.

## Project facts

- Flutter project `life_hub`, Android package `com.juarezcloud.lifehub`.
- Platforms: Android (minSdk 26) and web only.
- Layout: `lib/app` (shell, routing, theme), `lib/core` (database, sync,
  auth, utilities), `lib/features/<section>` (one folder per section),
  `backend/` (PocketBase migrations, hooks, tests, Docker), `test/` mirrors
  `lib/`, `integration_test/` for end-to-end tests.

## Data and privacy

1. **One account = one person's private planner.** Every user-data record
   has an `owner` field, and every PocketBase collection rule requires
   `owner = @request.auth.id`. One account's data must never be visible to
   another. There is no sharing between accounts in this version.
   Every user-data collection is created in a migration with
   `createOwnedCollection()` from `backend/pb_hooks/lib/owned_collection.js`,
   never with `new Collection(...)`; the schema changes only through
   migrations in `backend/pb_migrations` (see `backend/README.md`).
2. **One source of truth.** A task, event, recipe or grocery item is stored
   once. Other places link to it by id; never copy it.
3. **No fake data.** Screens with nothing saved show a friendly empty state.
   Sample data lives only in test fixtures and a debug-only demo seed that
   cannot run in release builds.
4. **Offline first.** Screens read only from the local Drift database.
   Writes go to Drift plus a sync outbox. Only the sync service, auth and
   file uploads talk to PocketBase.
5. **Money** is stored as integer cents. **Timestamps** are stored in UTC.
   **All-day dates** are stored as plain dates (no time, no time zone).

## UI

6. **Adaptive sizes:** compact < 600dp, medium 600–839dp, expanded ≥ 840dp
   (see `lib/app/layout/breakpoints.dart`). Every screen must work at all
   three, and on a 1920px-wide browser window.
7. **Theme only.** Colors, fonts, spacing and corner radii come only from
   `lib/app/theme`. No hard-coded colors anywhere else.

## How we work

8. **Every step:** write unit and widget tests, run `flutter analyze` and
   `flutter test` (both must be clean), and finish with a short manual
   checklist the user can follow.
9. **Never commit or push until the user says so.**
10. **Packages:** use current stable versions. Before adding a new package,
    say what it is and why it is needed, and wait for agreement.
11. **Never commit secrets** (`.env*`, keystores, `android/key.properties`,
    PocketBase data). Any command the user must run themselves gets a plain
    explanation of what it does.
