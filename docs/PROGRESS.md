# The Life Hub — Progress

## Phase 0 — Project setup

- [x] Flutter app `life_hub` (Android + web), package `com.juarezcloud.lifehub`
- [x] Android minSdk 26, compile/target SDK 37
- [x] Folder layout: lib/app, lib/core, lib/features, backend, test, integration_test
- [x] Strict analysis options (flutter_lints + strict-casts, strict-raw-types)
- [x] CLAUDE.md standing rules
- [x] .gitignore
- [x] git init (main, remote origin) — not committed yet
- [x] Placeholder "The Life Hub" screen + widget test
- [x] Runs in Chrome and on the Android emulator

### Step 0.2 — Design system

- [x] Light and dark color tokens, 9 category colors (10 since Step 1.1: Home), WCAG AA contrast test
- [x] Bundled fonts: Great Vibes (script titles, 22sp+) and Nunito (variable), OFL licenses on the license page
- [x] Spacing, radius (cards 16dp), elevation and size tokens
- [x] Widgets: PlannerCard, ScriptTitle, StatCard, ChecklistRow, CategoryDot/PriorityDot, ProgressRing, EmptyState, SectionHeader, CowhideAccent
- [x] Debug-only Design Gallery (light and dark side by side)
- [x] Widget tests for every component; goldens for PlannerCard, StatCard, EmptyState (light + dark, made on Windows)

### Step 0.3 — App shell

- [x] go_router StatefulShellRoute with 15 section routes, placeholder pages with empty states, Page not found
- [x] Path URLs on web (/weekly, not /#/weekly); typed URLs and browser back verified
- [x] Compact: bottom bar (Dashboard, Calendar, Today, Lists, More) + drawer + FAB
- [x] Medium: icon NavigationRail with tooltips, menu button shows labels
- [x] Expanded: decorative side menu (W badge, cowhide, tagline, desert art), collapses to a rail; choice saved per device
- [x] Page header with script title, Dashboard greeting + date, global Add button (stub)
- [x] Web shortcuts: Ctrl/Cmd+K search (stub), N new item (stub, ignored while typing)
- [x] Deployment note: the web host must serve index.html for unknown paths (SPA fallback) so typed URLs work in production — handled by PocketBase's `--indexFallback` (Step 0.4 Docker setup)

### Step 0.4 — PocketBase backend (local)

- [x] PocketBase 0.40.6 pinned; `get-pocketbase.ps1` (checksum-verified download) and `run-local.ps1`
- [x] Schema as JS migrations in backend/pb_migrations (auto-migrate off)
- [x] Users: public sign-up off, view/update only themselves, name + avatar
- [x] Owned-collection convention via `createOwnedCollection()` (owner, deleted, client_updated, autodates, owner-only rules, owner can't be reassigned)
- [x] sync_probe collection for Step 0.6
- [x] Dart backend tests (two users, anonymous, convention check, version pin check)
- [x] Dockerfile + compose.yaml (same version, serves build/web as pb_public) — not deployed

### Step 0.5 — Sign-in and the two ways to use the app

- [x] Welcome screen: "Sign in to my server" / "Use on this device only" (web: sign-in only)
- [x] Sign-in: email + password (show/hide), clear errors, no sign-up, admin note; debug servers (emulator 10.0.2.2, Chrome 127.0.0.1, LAN IP field), release SERVER_URL via --dart-define plus "Advanced: use a different server"
- [x] Session in flutter_secure_storage (Android) / localStorage auth store (web); refreshed on start and every 6 hours; rejected tokens end the session
- [x] Sign out clears the session and local data, warning first about unsynced changes
- [x] Device-only mode: local profile id as owner, no network at all; Settings note; "Connect to a server later" placeholder for Step 0.6
- [x] Router: first launch → welcome, ended session → sign-in, temporary password → choose password, device-only/signed-in → app
- [x] Account: change password (signs out other devices), change email, forgot password, temporary passwords from the admin must be replaced
- [x] Backend: `password_change_required` flag + hook; tests for the password lifecycle
- [x] Unit, widget, no-network and integration tests
- [ ] Set up SMTP mail on the server so reset and email-change links are delivered (steps in docs/DEPLOYMENT.md, Part 6.3; done by hand at deployment)

### Step 0.6 — Offline-first storage and sync

- [x] Drift database on Android (native SQLite) and web (sqlite3.wasm + worker, checked in; `scripts/build-web-assets.ps1`)
- [x] Base record columns: id (15 chars, made on the device), owner, deleted, client_updated, server_updated, sync_state
- [x] Outbox written in the same transaction as the record; one entry per record, sent oldest first
- [x] SyncBackend interface with PocketBaseSyncBackend and NoSyncBackend; repositories only use LocalWriter
- [x] SyncService: push the outbox, upload waiting files, pull per collection by (updated, id) cursor in pages of 200
- [x] Conflict rule: the newer client_updated wins; enforced on the server by a 409 hook
- [x] Sync triggers: app open, back to foreground, network back, 2 s after a change, live updates, every 5 minutes
- [x] Connect a device-only planner to a server: re-own, upload with progress, merge-or-cancel when the account has data, resumes safely after an interruption or restart
- [x] Sync status in the page header (synced, syncing, offline, problem — tap to retry, on this device only)
- [x] Debug Sync probe screen (add, rename, delete, attach a file, sync now)
- [x] Unit and widget tests; real-server tests (two devices, offline conflicts, paging, files, live updates, 200-record connect with a dropped connection); emulator sync check

## Phase 1 — Core planner

### Step 1.1 — Task data layer

- [x] Packages: rrule 0.2.18 (repeat rules), flutter_riverpod 3.5.0 (providers)
- [x] Backend migration `1796342404_tasks.js`: categories, tags, tasks via `createOwnedCollection()`; links as plain ids, plain dates as `YYYY-MM-DD`, priority/status as required selects
- [x] Drift tables (schema version 2, upgrade from 1), synced by the existing engine; tags as a JSON list; empty server text is "none" locally
- [x] Repositories (tasks, categories, tags) and Riverpod providers; everything writes through LocalWriter
- [x] Queries: due on a date, in a range, overdue (open tasks only), today's focus, by section, by project, by person
- [x] Default categories (Work … Home, theme colors; Home color added) for a new planner only; ids derived from the owner so devices never duplicate them; a device-only planner's defaults take the account's ids when it connects
- [x] Repeating tasks: completing makes the next occurrence once (id derived from the completed task), RRULE via rrule; COUNT and UNTIL respected
- [x] LocalWriter.transaction: one transaction for several changes, no nested transactions, and the app is told about changes only after saving (fixes a sync failure found in the browser)
- [x] Debug Tasks screen (Settings › Tasks (debug))
- [x] Unit, widget, provider, backend access and real-server tests

### Step 1.2 — Calendar event data layer

- [x] Package: timezone 0.11.2 (full IANA database, worked out on the device)
- [x] Backend migration `1796342405_events.js`: events (every field in the spec, plus series_id and original_date for changed occurrences) and user_settings (one per account) via `createOwnedCollection()`
- [x] Drift tables (schema version 3, upgrade from 2); reminder_minutes and exception_dates as JSON lists
- [x] OccurrenceService: expands events, dated tasks and US holidays for any date range; repeats (RRULE), exceptions, changed occurrences, all-day and multi-day events, events past midnight; wall-clock times in each event's zone (DST-safe), shown in the planner's zone
- [x] Edit and delete a repeating event: this event / this and following / all events (series split with UNTIL or a shared COUNT; ids derived from the series and date so two devices never duplicate)
- [x] Conflicts: overlapping timed events on the same day (touching ones don't count)
- [x] US holidays on the device: 11 federal holidays with observed weekdays, plus Valentine's, Easter, Mother's and Father's Day, Halloween, Christmas Eve, New Year's Eve
- [x] Settings › Calendar: time zone (default America/Denver, searchable list) and "Show US holidays" (off by default), synced with the account; a device-only planner's settings move with it when it connects
- [x] Debug Calendar screen (Settings › Calendar (debug)): week view, conflicts, add, rename and delete with the scope question
- [x] Unit (month boundaries, DST in March and November, exceptions, splits, all-day, conflicts, holidays 2026 and 2027), widget, provider, backend access and real-server tests

### Step 1.3 — Quick capture and the task and event editors

- [x] Quick Add from the global + (FAB on compact, header Add button otherwise, N shortcut): Task, Event, Note, List item, Reminder; only the title is required, one tap or Enter saves; dates start as today with no time; "More details" opens the full editor with what was typed
- [x] Minimal storage for the new types (backend migration `1796342406_notes_lists.js`, Drift schema version 4, upgrade from 3): notes, lists and list_items via `createOwnedCollection()`; tasks gain `reminder_minutes`. A Reminder is a task due today that reminds at its time; list items with no list go to a "To-do" list made on first use (id derived from the owner, so two devices make one list)
- [x] Task editor: every Step 1.1 field (projects and people get pickers once those sections exist) plus the reminder
- [x] Event editor: every Step 1.2 field (linked items limited to tasks for now); moving the start keeps the length; changing a repeating event asks this event / this and following / all and sends only the fields that changed
- [x] Repeat picker: Never, Daily, Weekdays, Weekly on chosen days, Monthly (on the date or the weekday), Yearly, Custom (every N days/weeks/months/years, ending never, on a date or after N times); writes RRULE text and reads existing rules back
- [x] Compact screens: full-height bottom sheet; medium/expanded: centered dialog; unsaved-changes warning on Close and Back
- [x] Category picker with theme colors; tag picker creates tags inline (reuses a tag with the same name)
- [x] Debug screens open the editors (tap a task; "Edit … on day" for events)
- [x] Unit, widget (minimal save, full save, validation, repeat picker output, compact/medium/expanded/1920), backend access and real-server tests

### Step 1.4 — The Monthly page

- [x] Month grid with whole weeks from the week start in settings (Sunday by default; Settings › Calendar › Week starts on: Sunday, Monday or Saturday). Previous/next, Today, and a Month / Week / Agenda switch; days outside the month dimmed, today circled
- [x] Week start stored per account: backend migration `1796342407_week_start.js` (select on `user_settings`), Drift schema version 5, upgrade from 4
- [x] Each day shows up to three items (category dot and short label, as many as fit the cell) then "+N more"; compact shows dots only with the selected day's list below the grid
- [x] Tapping a day opens its agenda (side panel when the page is wide enough, bottom sheet otherwise) with events and tasks, overlap warnings, and Add event / Add task prefilled with that day
- [x] Drag and drop to another day on medium/expanded (long-press on touch): tasks move their due date, events keep their times and length, repeating events ask this event / this and following / all; holidays don't move
- [x] Filter chips: All, Family, Work, School, Sports, Appointments, Personal, Holidays, Tasks
- [x] Unit, widget and golden tests: grid at three sizes, overflow, week start, filters, agenda, drag and drop, rescheduling
- [x] The dashboard's calendar card reuses `MonthGrid` (Step 1.10)

### Step 1.5 — The Weekly page

- [x] Backend migration `1796342408_weekly_plans.js` via `createOwnedCollection()`: week_start (plain date), top_priorities (JSON list of three with done flags), focus, notes, reflection. Drift schema version 6, upgrade from 5. One plan per week, id derived from the owner and week start so two devices make one record; nothing is saved until something is written
- [x] Expanded: seven day columns with events and tasks and the planning area beside them (when the page is wide enough for 120dp columns); medium: the days in two rows with the planning area below; compact: a day-by-day list with sticky day headings
- [x] Planning area: Top 3 priorities with a focus statement, deadlines this week (open high-priority tasks), errands (tasks in an "Errands" category, with a button to create it), notes, and meal plan and workout plan placeholders for later phases
- [x] Move tasks between days by drag (medium/expanded, long-press on touch) or the "Move to…" menu on every task (all sizes, including "Another day…"); tick tasks done in place
- [x] "Carry forward N unfinished" moves the previous week's open tasks to today (or the shown week's first day) by changing their due date, never copying; rolled_from_date keeps the first day a task was put off; completed tasks stay where they were
- [x] Planned vs completed for priorities and the week's tasks; "Write this week's reflection" opens a writer that saves to the plan
- [x] Unit, widget, backend access and real-server tests: carry-forward (no duplicates, history kept, idempotent), moving, layout at compact/medium/1600/1920, plan saving and syncing
- [ ] Duplicate a previous weekly template (SPEC section 5), not part of this step

### Step 1.6 — The Daily page

- [x] Backend migration `1796342409_daily_notes.js` via `createOwnedCollection()`: daily_notes with date (plain date), intention, notes and tomorrow_reminders (JSON list of text); user_settings gains day_start and day_end ("HH:00", empty means 6 AM to 10 PM). Drift schema version 7, upgrade from 6. One note per day, id derived from the owner and date; tomorrow's page reads the reminders from today's record (never copied)
- [x] Header: date and weekday, previous/next, date picker, "Today", the intention for the day, and "x of y tasks done" with a progress bar
- [x] Time-block schedule (6 AM to 10 PM, changed in Settings › Calendar › Daily schedule): events and timed tasks side by side when they overlap, all-day items above, anything outside the hours named; a line for now. Drag a task onto a half hour on medium and expanded (long-press on touch); "Schedule…" and "Clear time" in every task's menu
- [x] Sections: Top priorities (Today's Focus), tasks, calls and messages and errands (tasks in a "Calls" or "Errands" category, with a button to create it), meals and water and wellness placeholders, notes, tomorrow reminders
- [x] Complete, defer to tomorrow (keeps it on the focus), move to a date (takes it off the old day's focus); "From yesterday" lists yesterday's open tasks with "Move to today" and "Move all to today", moving them, never copying
- [x] Expanded: schedule beside two columns of cards; medium: schedule beside one column; compact: one list with the schedule among the cards. Shared pieces moved to `lib/app/widgets` (saved text field, coming-later card, card columns)
- [x] Unit, widget, backend access and real-server tests: completion snapshot, sections, time-block layout and snapping, deferring, moving, from yesterday, layouts at compact/medium/1600/1920, drag into the schedule, the schedule hours setting, database upgrade
- [ ] The optional daily quote or affirmation (SPEC section 6), not part of this step

### Step 1.7 — Notes

- [x] Backend migration `1796342410_notes_page.js`: notes gain links (JSON list of {type, id} for tasks, events, projects and recipes; the linked record is never copied). New collection note_attachments via `createOwnedCollection()`: one record per photo or file, with a protected file (up to 20 MB) that only its owner can download with a file token. Hook `note_attachments.pb.js` removes the file when the attachment is deleted. Drift schema version 8, upgrade from 7, plus a local-only file cache so attachments show offline
- [x] List with search (every word, title or text, any case), pinned notes first, sort by last updated or category, and an archive view; friendly empty states
- [x] Expanded: the list beside the open note; compact and medium: the list, and a note opens as its own screen (`/notes/<id>`, back returns to the list)
- [x] Editor: autosave about 0.6 s after typing pauses and when the note closes, to the device first (works offline); formatting toolbar (bold, italic, heading, bullets, checklist) writing markdown; pin, archive, delete; category and tags
- [x] Attach a photo or a file (file_picker 13.4.1): kept on the device at once, uploaded on sync, downloaded once on other devices; link to a task or event (projects and recipes are listed for later phases)
- [x] Quick capture: the + button starts on Note on the Notes page; after saving, "Open" goes to the note; "More details" saves and opens it
- [x] Unit, widget, backend access and real-server tests: autosave timing and flushing, formatting, search, pin, sort, archive, links, attachments (kept, uploaded, downloaded once, too large refused), layouts at 320/400/700/1280/1920, and protected files (another account can't fetch one, even with its URL)
- [ ] Opening non-image attachments (PDFs and other files) in another app, and a formatted preview of the markdown, not part of this step

### Step 1.8 — Lists

- [x] Backend migration `1796342411_lists_page.js`: lists gain is_template and is_active_grocery, with a unique index so an account has at most one active grocery list; list_items gain unit, category, priority, due_date (plain date), assigned_person_id, and source_type/source_id (recipe or project; the recipe or project is never copied). Drift schema version 9, upgrade from 8
- [x] Lists home grouped by type, with Lists / Templates / Archived shelves and item counts; friendly empty states
- [x] Expanded: the lists beside the open list; compact and medium: the lists, and a list opens as its own screen (`/lists/<id>`)
- [x] List detail: fast add (Enter adds and keeps the keyboard open; "2 lb chicken" reads quantity and unit; grocery items go to their aisle when the name gives it away), check off (checked items gather at the bottom), drag to reorder (only the moved item changes, so it syncs cleanly), group by category (grocery aisles in store order: Produce, Dairy, Meat, Pantry, Frozen, Household, Other), clear checked, and an item editor (quantity, unit, aisle or category, priority, due date, notes, delete)
- [x] Duplicate a list, save as template, start from a template (in the new-list dialog or from the template itself), archive and unarchive, rename, delete
- [x] Exactly one active grocery list per account, made on first visit to Lists with an id worked out from the account, so two devices make the same list; it can't be archived, deleted or changed to another type
- [x] Unit, widget, backend and real-server tests: reorder (including renumbering when there is no room), grouping, fast-add parsing, aisle guesses, templates, the single-active-grocery rule (app and server), two-device check-off, and layouts at 320/400/700/1280/1920
- [ ] Assigning an item to a person and showing which recipe or project added it wait for People, Recipes and Projects (the fields are stored now)

### Step 1.9 — Settings and reminders

- [x] Backend migration `1796342412_settings.js`: user_settings gains display_name, avatar (protected image, 5 MB), date_format, default_calendar_view, default_reminder_minutes, theme_mode, font_size, weather_city with weather_lat/weather_lon, notifications (per kind), dashboard_layout (filled in Step 1.10) and privacy_mode. Drift schema version 10, upgrade from 9
- [x] Settings page: Profile (name, photo, date format, weather city found with Open-Meteo's free city search), Appearance (theme and text size apply at once; dashboard layout placeholder), Calendar (time zone, week start, day hours, the view the Calendar tab opens, default reminders for new tasks and events, US holidays), Notifications (permission status and a toggle per kind), Data and privacy (privacy mode; export and delete placeholders), About (version, server, sign out)
- [x] Date format used by the editors; removing the profile photo now also removes it on the server (an empty file field is sent)
- [x] Android reminders (flutter_local_notifications 23.0.4): planned for the next 14 days (at most 64 at once) from tasks and events with reminders, kept in step after every change, sync and hourly; completed, deleted or turned-off items are cancelled. All-day items count from 9 AM. Optional daily and weekly planning prompts. Privacy mode hides what a reminder is about on the lock screen
- [x] Permission: an explanation first ("Turn on reminders?"), then Android's notification and exact-alarm questions; "Not now" and "Don't allow" are remembered, and reminders are delivered a little late rather than not at all when exact alarms are refused
- [x] Reminder center (bell in every page header, badge for overdue tasks) on every platform, including the web: overdue tasks and the coming week; tapping opens the item
- [x] Unit, widget, backend and real-server tests: the planner (kinds, repeats, all-day, prompts, time zones, overdue), the scheduler service with a fake phone (schedule, reschedule, cancel, privacy, inexact, permission denied), the permission dialog (approve, deny, not now, web), the Settings sections at 400/700/1280/1920, the city search, and two-device settings and photo sync
- [ ] Not checked on a real phone or emulator yet: notification delivery and the Android permission dialogs
- [ ] Export and delete-all come in later steps (the dashboard layout editor came in Step 1.10); the date format is used in editors and the reminder center so far

### Step 1.10 — Dashboard

- [x] Backend migration `1796342413_dashboard.js`: user_settings gains dashboard_quote (up to 300 characters); dashboard_layout holds `{"cards":[{"id","visible"}],"quick_links":[{"id","label","icon","target"}]}`. Drift schema version 11, upgrade from 10
- [x] Header: time-of-day greeting with the display name, a date picker that moves the whole Dashboard (with "Today" to come back), the tagline, the mountain sunset artwork (bundled `assets/images/mountain_sunset.png`, drawn by `tool/render_mountain_sunset_test.dart`; slim on compact), and the weather from Open-Meteo for the saved city (°F, condition icon, "Updated h:mm"; hidden with no city, "Weather unavailable" with Try again, fetched again every 30 minutes; only coordinates are sent)
- [x] Summary cards: Tasks Today (open tasks due that day; opens the Daily page) and Upcoming Events (events in the next 7 days; opens the Monthly agenda). Family Activities and Workout cards wait for those phases
- [x] Cards: Calendar (compact month, tap a day for its agenda), Today's Focus (add, tick off, encouraging line or "All done!"), This Week (7 rows with a category color bar; opens the Weekly page at that week), Grocery List (active list: add, check off, View list), Top Priorities (this week's three and focus statement, ticked off here), Quick Links (add, rename, reorder, remove, pick an icon and any section or list)
- [x] Layout: 3 columns on expanded (Calendar two wide with Focus beside it), 2 on medium, 1 on compact, at most 1400dp wide. Customize: show/hide and drag cards into order, Reset; saved in user_settings so every device matches
- [x] Footer quote, editable in Settings > Appearance (blank means "Plan it. Do it. Love this life.")
- [x] Privacy mode toggle in the header blurs the counts and screen readers hear "Hidden" instead
- [x] Page header moves its buttons under the title when there is no room (an expanded rail on a medium window)
- [x] Unit, widget, golden and backend tests: layout model, weather service (request, failures), settings repository (layout, quote, sync), database upgrade from 10, every card's tap target and empty state, customize, privacy, weather, date picker, layout at 400/700/1280/1920, and goldens of the whole page at three sizes empty and with fixture data
- [ ] Not checked on a real phone yet; weather was checked against the fake service only in tests

### Step 1.11 — First real deployment (prepared)

- [x] `backend/docker`: Dockerfile on Alpine with the pinned PocketBase 0.40.6 (checksum verified), migrations, hooks and the web app copied in, runs as 568:568, settings encrypted with `PB_ENCRYPTION_KEY`; compose.yaml for Dockge with pb_data on `/mnt/olympus/stacks/lifehub/pb_data`, `restart: unless-stopped`, health check, capped logs; `.env.example`; `.dockerignore` keeps pb_data and .env out of the image
- [x] `scripts/build-release.ps1 -Domain <domain>`: web build with `SERVER_URL=https://lifehub.<domain>` (no CDN), assembles `build/stack/lifehub` with a per-version image tag, release APK to `build/release` with its SHA-256; refuses to build an APK without `android/key.properties` or with the keystore inside the repo
- [x] Android release signing from `android/key.properties` (gitignored; `key.properties.example` shows the format), debug key only as a fallback when it is missing
- [x] Emailed links open the app's own pages, `/reset-password/<token>` and `/confirm-email/<token>` (migration `1796342414_email_links.js`), so blocking `/_/` at the proxy doesn't break them; expired links say how to get a new one
- [x] `scripts/smoke-test.ps1`: site and web app files load (wasm type), `/api/health`, anonymous lists return nothing, anonymous sign-up refused, realtime connects, HTTPS redirect and HSTS, and with `-ExpectAdminBlocked` the Dashboard is refused from outside
- [x] `docs/DEPLOYMENT.md`: a step-by-step walkthrough (where, what to do, what you should see, troubleshooting) for signing, building, TrueNAS, Dockge, Nginx Proxy Manager (SSL, HSTS, HTTP/2, websockets plus SSE buffering off for realtime, `/_/` LAN only), PocketBase settings (superuser with MFA, sign-up locked, rate limits, app URL, IP header, daily backups, SMTP via Gmail app password or Brevo/Resend), creating an account with a "choose your password" email, installing the APK, updating
- [x] Unit, widget and backend tests: email-link screens at 400/700/1280/1920, routing, link server address, expired-link message, email templates, deployment files
- [ ] Docker image not built locally (Docker Desktop failed to start); the stack was checked by running PocketBase natively on the assembled folder, and the smoke test passed against it
- [ ] The deployment itself (Parts 0–9 of docs/DEPLOYMENT.md) is done by hand on the NAS

## Phase 2 — Family and household

### Step 2.1 — Family member profiles

- [x] Backend migration `1796342415_family_members.js` (owned collection: name, nickname, protected photo up to 5 MB, birthday as a plain date, show_age, grade, school, color, activities, interests, contacts, notes, sort_order, dashboard_fields) and hook `family_members.pb.js` that removes the photo when a profile is deleted. Drift schema version 12, upgrade from 11
- [x] Age is worked out from the birthday on the device, never stored; a Feb 29 birthday turns a year older on Mar 1 in other years
- [x] Family page: grid of profile cards (photo or initials ringed in their color, name, nickname, age if shown, grade, school, activities), empty state with Add family member; a profile opens at `/family/<id>`
- [x] Profile tabs: Overview (birthday countdown, age, grade, school, interests, coming up, "Show on the Dashboard" switches), Calendar (their events and tasks for 60 days plus undated tasks, Add event/task for them), Activities (add, remove; interests), Contacts (name, role, phone; copy phone, remove), Notes, Milestones (fills in once Memories exists)
- [x] Editor: photo (add, change, remove), name (required), nickname, birthday, show age, grade, school or work, color; Delete with confirmation (tasks and events for them stay, for no one)
- [x] "For" picker in the task and event editors (hidden until someone is on the Family page); opening an editor from a profile starts with that person
- [x] Dashboard Family card: each person with only the details chosen on their profile (default name, photo and activities; contacts and notes never show); tapping opens the profile. Existing saved layouts get it at the end
- [x] Unit, widget, golden and backend tests: age around birthdays, dashboard field choices and the card, photo keep/upload/download/refuse and server-side protection (token needed, other accounts refused, non-images and over 5 MB refused, removed on delete), owner isolation, sync round trip, Family page at 400/700/1280/1920, add/edit/delete, tabs, person pickers
- [ ] Not checked on a real phone yet; photo picking was tested with a fake picker only

### Step 2.2 — Family calendar and activity schedules

- [x] Backend migration `1796342416_family_calendar.js`: events gain event_type and the "activity" link; family_members gain birthday_reminder; new owned `activities` collection (season, weekly schedule, location, coach, notes, category, reminders, packing list). Drift schema version 13, upgrade from 12
- [x] Activity seasons: each weekly time becomes one repeating event (weekly on its days, until the season ends) linked back with linked_type "activity". The event's id is worked out from the season and the time, so saving again or on another device updates the same events. Editing the season rewrites them (keeping single days skipped or changed); removing a time or the season deletes its events. "This and following" splits are replaced by the season when it is saved again
- [x] Birthdays: worked out from family_members.birthday each year (never stored), on the Monthly page and the Family Calendar; "Corbin turns 10" when the age is shown; February 29 falls on March 1 in other years; tapping one opens the profile. Optional reminder (on the day, 1 day or 1 week before, at 9 AM), with its own switch in Settings > Notifications
- [x] Family Calendar (`/family/calendar`, People | Calendar on the Family page): the Monthly page's month, week and agenda views with its own month and filters; family items only (anything for a family member, birthdays, the Family category); a chip per person and per type (School, Practices & games, Performances & competitions, Appointments, Birthdays, Trips). Types come from the event's new Type field, or failing that its category
- [x] Profile: Activities tab lists seasons (dates, weekly times, place, coach with copy phone, packing list link, "In season"); Calendar tab shows their events and birthdays plus "Tasks for …" with who it is for, due date (overdue in red), status and reminder, tick to finish, done ones hidden behind "Show done"
- [x] Event editor: Type field; events made from a season say so
- [x] Unit, widget and backend tests: season event generation and editing without duplicates (rename, shorter season, new days and time, removed and added times, skipped and changed days kept, splits replaced, two devices), birthdays (yearly, ages, Feb 29, New Year, before birth), birthday reminders, family filters (people, types, both), Family Calendar at 400/700/1280/1920, season editor, family tasks, event type, upgrade from 12
- [ ] Not checked on a real phone yet

### Step 2.3 — Family Hub

- [x] Backend migration `1796342417_family_hub.js`: lists gain list_type "outing_ideas"; family_members gain school_info (JSON teacher, room, phone, hours, notes). Drift schema version 14, upgrade from 13
- [x] Family page header: This week (the family's events and birthdays, Open week opens the Family Calendar's week), Birthdays in the next 60 days (opens the profile), Important dates in the next 60 days (all-day events in a School category or with the School type; Add date starts a School event). One to three columns by width, then the people grid
- [x] Family tools: Birthdays & gifts and Family outing ideas open a list (the first one of that type, or one made by rule with an id worked out from the owner, so devices don't make two); packing lists show as chips (tooltip names the seasons that use them) with New packing list. The full gift tracker comes in Phase 3
- [x] School card: per child grade, school, teacher, room, hours, notes and a copyable school phone, edited in a small dialog; Add picks someone without school details. Teacher and school hours also show on the profile. School details never reach the Dashboard
- [x] Dashboard: Family Hub card like the mockup (blush, photo, "Corbin (Boob)", "9 yrs • 4th Grade", current activities including seasons under way, chevron to the profile, View Family Calendar); Family Activities count (family events and birthdays in the next 7 days, opens the Family Calendar agenda) beside Tasks Today and Upcoming Events
- [x] Choosing what shows: Customize has a Family Hub section with a switch per person and detail chips (dashboard_fields) for each one shown; the profile has a matching "Show … on the Family Hub card" switch. Who is left off is stored in dashboard_layout (hidden_members), so someone added later shows until hidden
- [x] Tests: golden of the Family Hub card at compact, medium and expanded widths; widget tests for the detail chips, member switches (Customize and profile), everyone hidden, header cards at 400/700/1280/1920, tools, school editor, Family Activities count; unit tests for upcoming birthdays (60-day edge, Feb 29), important dates, current activities, hub details, Family Hub lists, layout JSON; backend tests for school_info and outing ideas; upgrade from 13
- [ ] Not checked on a real phone yet

### Step 2.4 — Home projects

- [x] Backend migration `1796342418_home_projects.js`: owned `home_projects` (name, room or area, description, priority, budget in cents, start and target dates, status idea/planned/in progress/on hold/done, notes, materials list, sort order) and `project_photos` (Before/After/Photo label, caption, protected file up to 20 MB, removed on delete by `project_photos.pb.js`); tasks gain parent_task_id. Drift schema version 15, upgrade from 14
- [x] Project tasks are ordinary tasks with project_id and section "home", so dated ones show on the Daily and Weekly pages; subtasks use parent_task_id
- [x] Home page (`/household`): List (grouped by Room or Status) and Board (a column per status; drag a card between columns on wide screens, "Move to" menu everywhere). A move puts the card last in its new column; dropping on its own column changes nothing
- [x] Project detail (`/household/projects/<id>`): progress from task completion (subtasks count instead of their task; finishing a task finishes its subtasks), tasks with subtasks (add, edit, delete), status menu, photo gallery with labels and a before/after compare slider, materials checklist kept as one list in Lists (type home projects, id worked out from the project so devices don't make two; it stays when the project is deleted), spending placeholder showing the budget (connected in Phase 3)
- [x] Tests: progress math (subtasks, nesting, archived, orphans, loops, rounding down), grouping and board order, money parsing, repository (moves, tasks, materials, photos, delete), page at 400/700/1280/1920, drag and Move to, project tasks on the Daily page, photos and compare, materials, backend validation and owner isolation, upgrade from 14
- [ ] Not checked on a real phone yet; photo picking was tested with a fake picker only

### Step 2.5 — Home maintenance

- [x] Backend migration `1796342419_home_maintenance.js`: owned `maintenance_items` (name, every N days/weeks/months/years, last completed, next due, service provider name and phone, notes, starter key), `maintenance_logs` (item, date, cost in cents, notes) and `maintenance_receipts` (protected files up to 20 MB, for an item and optionally a history entry; removed on delete by `maintenance_receipts.pb.js`). Drift schema version 16, upgrade from 15
- [x] Next due is worked out from the completion day: months and years keep the day of the month or use the month's last day (Jan 31 + 1 month = Feb 28/29). Marking done adds a history entry (date, cost, notes, optional receipt) and moves next due forward; an older completion only adds history; deleting the latest entry puts the dates back
- [x] Home page has Projects | Maintenance (`/household/maintenance`, items at `/household/maintenance/<id>`): items grouped Overdue, Due soon (30 days), Later, No due date, with Mark done on each; item page with schedule, history and total spent, service provider (copy phone), receipts (images preview) and notes
- [x] Starter checklist of common Colorado home jobs (furnace filter, smoke and CO test, detector batteries, sprinkler blowout and startup, outdoor faucets, gutters, water heater flush, furnace and AC/swamp cooler service, radon, roof/hail check, dryer vent). Nothing is added until picked; seasonal ones start in their usual month, the rest are due today; ones already added are marked
- [x] Calendar: due days are worked out (the next due day and the schedule after it), never stored as events; they show on the Monthly, Weekly and Daily pages under Home and open the item. Reminder center: overdue items under Overdue (counted on the bell) and a reminder at 9 AM on the due day, with a "Home maintenance reminders" switch in Settings > Notifications
- [x] Tests: next-due math (month ends, leap years, intervals), overdue and due-soon detection, labels, grouping, calendar due days (projection, overdue items, far ranges), history (mark done, older entries, newest first, delete restoring dates, receipts), starter checklist, reminders (9 AM, off switch, overdue), sync, page at 400/700/1280/1920, editor, mark done, Daily page and reminder center, backend validation and owner isolation, upgrade from 15
- [ ] Not checked on a real phone yet; receipt picking was tested with a fake picker only; PDF receipts show as a file and can't be opened in the app yet

### Step 2.6 — Household routines and home inventory

- [x] Backend migration `1796342420_routines_inventory.js`: owned `routines` (name, room or area, daily / weekly on chosen days / monthly on a day / seasonal, optional family member, notes), `routine_completions` (routine, plain date; one per day, id worked out so devices don't make two) and `inventory_items` (item, location, quantity, purchase date, price in cents, warranty end, protected receipt up to 20 MB removed on delete by `inventory_items.pb.js`, notes); user_settings gains show_inventory. Drift schema version 17, upgrade from 16
- [x] Due logic: daily every day; weekly on its days; monthly from its day (or the month's last day) to the month's end until done; seasonal once in each chosen season (spring Mar–May, summer Jun–Aug, fall Sep–Nov, winter Dec–Feb across the new year)
- [x] Daily page: a Household group (only once there are routines) lists the routines due that day, ticked with one tap; ones done that day stay so the tick can be undone
- [x] Home page has Projects | Maintenance | Routines (`/household/routines`) | Inventory: routines on a board with a column per frequency (side by side on wide screens, scrolling sideways on narrow ones), each card with its last 30 days as dots, its streak and a tick for today
- [x] Inventory (`/household/inventory`) is hidden until turned on in Settings > Optional sections > Home inventory: items grouped by location with quantity, price, purchase date and warranty (in red within 30 days of ending); editor with receipt attach or replace (images preview)
- [x] Warranties: reminder at 9 AM 30 days before a warranty ends ("Warranty reminders" switch in Settings > Notifications), and a "Warranties ending" list in the reminder center; both only while the inventory is on
- [x] Tests: due logic per frequency (weekdays, month-end clamp, seasons across the year end), routines for a day, dots and streaks, labels, warranties ending soon and their reminders (off when the inventory or the switch is off), repository (validation, one completion per day, delete with history, inventory receipts), sync, board at 400/700/1280/1920, Daily Household tick and untick, inventory hidden until enabled, inventory editor and receipt, reminder center, backend validation and owner isolation, upgrade from 16
- [ ] Not checked on a real phone yet; receipt picking was tested with a fake picker only; a receipt can be replaced but not removed without deleting the item

### Step 2.7 — Home & Household overview

- [x] Overview is now the first tab and the landing page of Home & Household (`/household`); Projects moved to `/household/projects` (projects still open at `/household/projects/<id>`). No backend or database changes
- [x] Six cards, each with a friendly empty state and a link to its full page: Active projects (in progress, then planned, nearest target first, with progress bars), Tasks due this week (open Home tasks due by the end of the week from Settings, overdue first, ticked off with one tap), Upcoming maintenance (next 30 days, overdue first), Household shopping (unchecked items on Shopping and Home projects lists, by list, ticked off with one tap), Cleaning schedule (today's routines with one-tap complete, and weekly and monthly routines due later this week) and Seasonal reminders (this season's seasonal routines and maintenance due later in the season)
- [x] Layout: one column on compact windows, two on medium, three on expanded, up to 1400px wide; long cards show five rows then "N more"
- [x] Tests: overview logic (week end by week start, active project order, tasks due, maintenance window, shopping lists and items, routines later this week, seasonal reminders, day labels), page at 400/700/1280/1920 empty and filled, ticking tasks, shopping items and routines, links to projects, maintenance and tabs, golden snapshots (compact, medium, expanded; empty and filled)
- [ ] Not checked on a real phone yet

## Phase 3 — Personal management

## Phase 4 — Health and fitness

## Phase 5 — Refinement and automation
