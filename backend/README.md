# The Life Hub — backend

Self-hosted [PocketBase](https://pocketbase.io) **0.40.6**. The schema lives in
git as JS migrations; the server applies them on start.

| Folder | What it holds |
| --- | --- |
| `pb_migrations/` | Schema migrations (applied in filename order) |
| `pb_hooks/` | Server hooks (`*.pb.js`) and shared JS in `lib/` |
| `scripts/` | Download and run PocketBase on Windows |
| `tests/` | Dart access-rule tests against the running local server |
| `docker/` | Dockerfile, compose file and `.env.example` for the Dockge stack |
| `bin/`, `pb_data/` | The PocketBase binary and local database — gitignored |

## Local development

Run these from the repository root.

1. **Download PocketBase** (once, or after the version changes). This fetches
   the pinned release from GitHub, checks its checksum and puts
   `pocketbase.exe` in `backend/bin/`:

   ```powershell
   powershell -ExecutionPolicy Bypass -File backend\scripts\get-pocketbase.ps1
   ```

2. **Start the server.** It stays running in that window; stop it with Ctrl+C.
   Data goes to `backend/pb_data/`. Delete that folder to start from scratch.

   ```powershell
   powershell -ExecutionPolicy Bypass -File backend\scripts\run-local.ps1
   ```

   Dashboard: <http://127.0.0.1:8090/_/> · API: <http://127.0.0.1:8090/api/>

3. **Create your superuser** (first time only, while the server is running).
   Either open the one-time setup link the server prints on start
   (`.../_/#/pbinstall/...`) and fill in the form, or run this, which creates
   or updates a superuser directly in the local database:

   ```powershell
   backend\bin\pocketbase.exe superuser upsert you@example.com "a-long-password" --dir backend\pb_data
   ```

   This account is local only; it never leaves your machine.

4. **Create your app account.** Public sign-up is off, so in the Dashboard open
   *Collections → users → New record* and add yourself (email, password, name).

## Accounts and passwords

Each person owns their password; the admin never needs to know it.

- **New accounts get a temporary password.** Whenever a superuser sets a
  password (creating an account, or resetting one in the Dashboard), the
  server marks it temporary (`password_change_required`,
  `pb_hooks/password_change.pb.js`). At the next sign-in the app asks the
  person to choose their own before anything else. Hand over temporary
  passwords privately; they stop working once replaced.
- **Changing a password** (in the app: Settings → Account → Change password)
  needs the current one. PocketBase then ends every session for that account,
  so other phones, tablets and browsers are signed out.
- **Forgot password** and **Change email** send emails, so they need mail set
  up: Dashboard → *Settings → Mail settings* (SMTP server, sender address).
  Also set *Settings → Application → Application URL* to the server's public
  address: the links in those emails open the web app's own pages
  (`/reset-password/<token>` and `/confirm-email/<token>`, set by migration
  `1796342414_email_links.js`) where the person chooses the new password or
  confirms the new email. They never point at the Dashboard (`/_/`), which
  the proxy blocks from outside the LAN. Until mail is set up, the app still
  says "a link is on its way", but nothing arrives.
- **New accounts without a temporary password:** create the account with a
  random password you throw away, then use *Send password reset email* on
  the record; the person chooses their own (docs/DEPLOYMENT.md, Part 7).

## Schema rules

Every user-data collection is created with `createOwnedCollection()` from
`pb_hooks/lib/owned_collection.js`, never with `new Collection(...)`:

```js
migrate((app) => {
  const { createOwnedCollection } = require(`${__hooks}/lib/owned_collection.js`);
  createOwnedCollection(app, {
    name: "tasks",
    fields: [new TextField({ name: "title", required: true })],
  });
}, (app) => {
  const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
  dropCollection(app, "tasks");
});
```

That adds `owner` (required relation to users), `deleted`, `client_updated`,
`created`/`updated`, an `(owner, updated)` index, and these API rules:

| Rule | Value |
| --- | --- |
| list / view / delete | `owner = @request.auth.id` |
| create | `@request.auth.id != "" && @request.body.owner = @request.auth.id` |
| update | `owner = @request.auth.id && (@request.body.owner:isset = false \|\| @request.body.owner = @request.auth.id)` |

The update rule also stops an owner handing a record to another account.
`tests/test/collection_convention_test.dart` fails if any collection on the
server breaks this convention.

Auto-migrations are off, so don't change collections in the Dashboard: write
a migration instead. Name it `<unix-seconds>_<what>.js` so it sorts last.

### Collections

| Collection | Migration | Fields (besides the base ones) |
| --- | --- | --- |
| `sync_probe` | `1796342401`, `1796342403` | title, attachment (debug only) |
| `categories` | `1796342404_tasks.js` | name, color, icon, section, sort |
| `tags` | `1796342404_tasks.js` | name, color |
| `tasks` | `1796342404_tasks.js`, `1796342406_notes_lists.js`, `1796342418_home_projects.js` | title, notes, due_date, due_time, priority, status, category, tags, recurrence, focus_date, section, project_id, person_id, estimated_minutes, completed_at, sort_order, rolled_from_date, reminder_minutes, parent_task_id (a subtask's task; project tasks have section "home" and project_id) |
| `events` | `1796342405_events.js`, `1796342416_family_calendar.js` | title, start_date, end_date, start_time, end_time, all_day, category, person_id, location, notes, reminder_minutes, recurrence, exception_dates, linked_type (task, appointment, bill, meal, workout, memory, activity), linked_id, time_zone, series_id, original_date, event_type (school, practice, game, performance, competition, appointment, trip) |
| `user_settings` | `1796342405_events.js`, `1796342407_week_start.js`, `1796342409_daily_notes.js`, `1796342412_settings.js`, `1796342413_dashboard.js`, `1796342420_routines_inventory.js` | time_zone, show_us_holidays, week_start, day_start, day_end ("HH:00"), display_name, avatar (protected image, 5 MB), date_format, default_calendar_view, default_reminder_minutes, theme_mode, font_size, weather_city/lat/lon, notifications, dashboard_layout (JSON: card order and visibility, quick links), privacy_mode, dashboard_quote, show_inventory (whether the optional home inventory is turned on) (one record per account) |
| `notes` | `1796342406_notes_lists.js`, `1796342410_notes_page.js` | title, content (markdown), category, tags, pinned, archived, links (JSON list of {type, id}: task, event, project or recipe) |
| `lists` | `1796342406_notes_lists.js`, `1796342411_lists_page.js`, `1796342417_family_hub.js` | name, list_type, archived, sort_order, is_template, is_active_grocery (unique per account among records not deleted: one active grocery list) |
| `list_items` | `1796342406_notes_lists.js`, `1796342411_lists_page.js` | list_id, name, quantity, checked, notes, sort_order, unit, category, priority (none/low/medium/high), due_date, assigned_person_id, source_type (recipe or project), source_id |
| `weekly_plans` | `1796342408_weekly_plans.js` | week_start, top_priorities (JSON, up to three {title, done}), focus, notes, reflection (one record per week) |
| `daily_notes` | `1796342409_daily_notes.js` | date, intention, notes, tomorrow_reminders (JSON list of text; one record per day) |
| `note_attachments` | `1796342410_notes_page.js` | note_id, name, mime_type, size, file (protected, up to 20 MB: downloads need the owner's file token; the file is removed when the record is deleted) |
| `family_members` | `1796342415_family_members.js`, `1796342416_family_calendar.js`, `1796342417_family_hub.js` | name (required), nickname, photo (protected image, up to 5 MB; removed when the profile is deleted), birthday (plain date; age is worked out in the app, never stored), show_age, grade, school, color (a category name), activities (JSON list of text), interests, contacts (JSON list of {name, role, phone}), notes, sort_order, dashboard_fields (JSON list of photo, nickname, age, grade, school, activities, interests; empty means the defaults: photo and activities), birthday_reminder (minutes before 9 AM on the birthday; empty for none), school_info (JSON {teacher, room, phone, hours, notes}; never on the Dashboard). Birthdays are worked out in the app each year, never stored as events |
| `activities` | `1796342416_family_calendar.js` | person_id, name (required), season_start, season_end (plain dates, required), schedule (JSON list of weekly times {id, kind, days, start_time, end_time, location, event_id}; each is one repeating event linked back with linked_type "activity", made once and kept in step by the app), location, coach (JSON {name, role, phone}), notes, category, reminder_minutes, packing_list_id |
| `home_projects` | `1796342418_home_projects.js` | name (required), area (room or area), description, priority (none/low/medium/high), budget_cents (whole cents, not negative), start_date, target_date (plain dates), status (idea, planned, in_progress, on_hold, done), notes, materials_list_id (a list of type home_projects in Lists), sort_order (order within its status column) |
| `project_photos` | `1796342418_home_projects.js` | project_id (required), label (before, after, other), caption, name, mime_type, size, file (protected, up to 20 MB; removed when the record is deleted) |
| `maintenance_items` | `1796342419_home_maintenance.js` | name (required), interval_count (1–1000) and interval_unit (days, weeks, months, years), last_completed, next_due (plain dates; next_due is worked out by the app from last_completed and the interval, or is the first due day for something never done), provider_name, provider_phone, notes, starter_key (the starter checklist entry it came from). Due days are shown on the calendar and reminded by the app, never stored as events |
| `maintenance_logs` | `1796342419_home_maintenance.js` | item_id (required), date (required, plain date), cost_cents (whole cents, not negative), notes: one record each time an item is done |
| `maintenance_receipts` | `1796342419_home_maintenance.js` | item_id (required), log_id (the history entry it came with, if any), name, mime_type, size, file (protected, up to 20 MB; removed when the record is deleted) |
| `routines` | `1796342420_routines_inventory.js` | name (required), area, frequency (daily, weekly, monthly, seasonal; required), days (JSON list of weekdays 1–7, Monday first; a weekly routine needs at least one, checked by the app), day_of_month (1–31; past the month's end means its last day), seasons (JSON list of spring, summer, fall, winter; none means every season), person_id (the family member it is for, optional), notes, sort_order. When it is due is worked out by the app, never stored |
| `routine_completions` | `1796342420_routines_inventory.js` | routine_id (required), date (required, plain date): one record per routine per day it was done; the id is worked out from both, so two devices ticking the same day make one record |
| `inventory_items` | `1796342420_routines_inventory.js` | name (required), location, quantity and price_cents (whole numbers, not negative), purchase_date and warranty_end (plain dates), receipt_name, receipt_type, receipt (protected file up to 20 MB; removed when the item is deleted), notes. The app shows the inventory only when show_inventory is on in user_settings |

Conventions in these collections:

- **Links are plain ids, not relation fields** (a task's `category`,
  `project_id`, `person_id`; `tags` is a JSON list of ids). The app saves
  changes offline and sends them later, oldest first, so a task can reach
  the server before a category it was linked to afterwards; a relation
  field would refuse it. Owner rules keep every record private either way.
- **Dates without a time** (`due_date`, `focus_date`, `rolled_from_date`)
  are `YYYY-MM-DD` text; `due_time` is `HH:MM` local time; `completed_at`
  is a UTC timestamp.
- **Colors** are theme color names (`work`, `home`, ...), never color values.
- **priority** is none/low/medium/high and **status** is
  not_started/in_progress/completed/postponed/archived; both required.
- **Events**: `start_time`/`end_time` are `HH:MM` wall-clock times in the
  event's `time_zone` (an IANA name such as `America/Denver`); all-day
  events have no times. A repeating event is one record with an RRULE in
  `recurrence` and skipped dates in `exception_dates` (JSON list of
  `YYYY-MM-DD`). A changed occurrence is its own record with `series_id`
  (the repeating event) and `original_date` (the date it replaces).
  `linked_type` is task/appointment/bill/meal/workout/memory, with the
  record's id in `linked_id`.
- **Reminders** (`reminder_minutes` on tasks and events) are a JSON list of
  minutes before the due or start time; `[0]` means at the time.
- **Lists**: `list_type` is grocery/todo/packing/shopping/gift_ideas/
  school_supplies/home_projects/travel/errands/custom/outing_ideas; an item's list is
  the plain id in `list_id`.
- **Records the app makes by rule** (default categories, the quick-add
  To-do list, the next repeat of a task) have ids worked out from the owner
  or the task they follow, and
  `client_updated` = 2000-01-01. Two devices making the same one make the
  same record, and any edit a person made wins.

## Hooks

| Hook | What it does |
| --- | --- |
| `password_change.pb.js` | Treats a password set by a superuser as temporary |
| `stale_write.pb.js` | Sync conflict rule: refuses (409) an update whose `client_updated` is older than the stored one, so the newer edit wins. An equal time is accepted (the same change sent again). Superusers are exempt. |
| `note_attachments.pb.js` | When a note attachment is deleted (soft delete), removes its stored file so deleted photos don't stay on the server. |
| `family_members.pb.js` | When a family profile is deleted (soft delete), removes its photo from the server. |
| `project_photos.pb.js` | When a project photo is deleted (soft delete), removes its stored file from the server. |
| `maintenance_receipts.pb.js` | When a maintenance receipt is deleted (soft delete), removes its stored file from the server. |
| `inventory_items.pb.js` | When an inventory item is deleted (soft delete), removes its receipt file from the server. |
| `web_headers.pb.js` | Adds the COOP/COEP headers the web app's database wants, on everything except `/api/` and `/_/` |

Sync uses `updated` (the server's time) only as a cursor for "what changed
since"; `client_updated` (the device's time) decides conflicts. File fields
(such as `sync_probe.attachment`) change only through file uploads: the app
never sends a file name inside a record.

## Backend tests

They need the local server running and a superuser to create and remove
throwaway test users. Copy `backend/.env.example` to `backend/.env.local`
(gitignored) and fill in a local superuser, or set the same names as
environment variables. Then:

```powershell
cd backend\tests
dart pub get
dart test
```

## Deployment

`scripts/build-release.ps1 -Domain <your domain>` builds the web app and
assembles `build/stack/lifehub`: the `docker/` files plus `pb_migrations`,
`pb_hooks` and the web build as `pb_public`. That folder is the Dockge stack
(build context) on the NAS. The image runs the same pinned PocketBase as user
568 (TrueNAS apps), with migrations applied on start, the database on the
bind mount `/mnt/olympus/stacks/lifehub/pb_data`, settings encrypted with
`PB_ENCRYPTION_KEY` from the stack's `.env`, and a health check on
`/api/health`. Every step by hand (TrueNAS, Dockge, Nginx Proxy Manager,
PocketBase settings, Android signing) is in `docs/DEPLOYMENT.md`;
`scripts/smoke-test.ps1` checks the live site afterwards.
