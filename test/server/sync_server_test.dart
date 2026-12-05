@Tags(['server'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/connect_controller.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/core/sync/pocketbase_sync_backend.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/daily/data/daily_note_repository.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/data/default_categories.dart';
import 'package:life_hub/features/tasks/data/task_repository.dart';
import 'package:life_hub/features/tasks/domain/recurrence.dart';
import 'package:life_hub/features/weekly/data/weekly_plan_repository.dart';
import 'package:pocketbase/pocketbase.dart';

import '../helpers/fake_sync_backend.dart';

/// Sync against a real local PocketBase (backend/scripts/run-local.ps1),
/// with each "device" its own in-memory database. Skipped unless asked for:
///
///   flutter test --dart-define=SERVER_TESTS=true test/server
///
/// Reads PB_URL and the superuser from the environment or the gitignored
/// backend/.env.local (as the backend tests do). The superuser only creates
/// and removes throwaway test users.
const _enabled = bool.fromEnvironment('SERVER_TESTS');

void main() {
  group(
    'sync with a real server',
    _serverTests,
    skip: _enabled ? false : 'needs a local server; see the comment at the top',
  );
}

void _serverTests() {
  late _Config config;
  late PocketBase admin;
  late _User user;
  final devices = <_Device>[];

  setUpAll(() async {
    // Each device has its own in-memory database, on purpose.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    // flutter_test answers every HTTP request with 400; these need the network.
    HttpOverrides.global = null;
    config = _Config.load();
    admin = PocketBase(config.url);
    await admin.collection('_superusers').authWithPassword(config.email, config.password);
  });

  setUp(() async {
    user = await _User.create(admin, config.url);
  });

  tearDown(() async {
    for (final d in devices) {
      await d.close();
    }
    devices.clear();
    await admin.collection('users').delete(user.id);
  });

  Future<_Device> device({DateTime Function()? clock, int pageSize = 200}) async {
    final d = _Device(await user.signIn(), user.id, clock: clock, pageSize: pageSize);
    devices.add(d);
    return d;
  }

  Future<int> onServer() async =>
      (await admin
              .collection('sync_probe')
              .getList(perPage: 1, filter: admin.filter('owner = {:o}', {'o': user.id})))
          .totalItems;

  test('create, edit and delete while the other device is offline', () async {
    final one = await device();
    final two = await device();
    final keep = await one.add('Keep me');
    final edit = await one.add('Edit me');
    final remove = await one.add('Delete me');
    await one.sync();
    await two.sync();
    expect(await two.titles(), await one.titles());

    // Device two is offline from here on: only device one syncs.
    final added = await one.add('Added later');
    await one.rename(edit, 'Edited');
    await one.remove(remove);
    await one.sync();
    expect(await two.titles(), {keep: 'Keep me', edit: 'Edit me', remove: 'Delete me'});

    // Back online: device two matches device one exactly.
    await two.sync();
    expect(await two.titles(), {keep: 'Keep me', edit: 'Edited', added: 'Added later'});
    expect(await two.snapshot(), await one.snapshot());
    expect(await two.outboxSize(), 0);
    expect((await two.rows()).every((r) => r.syncState == SyncState.synced), isTrue);
    expect((await two.rows()).map((r) => r.id), isNot(contains(remove)));
    final gone = await admin.collection('sync_probe').getOne(remove);
    expect(gone.getBoolValue('deleted'), isTrue, reason: 'soft-deleted on the server');
  });

  for (final newerSendsFirst in [true, false]) {
    test('offline edits on both devices: the newer edit wins '
        '(${newerSendsFirst ? 'newer' : 'older'} one reaches the server first)', () async {
      var now = DateTime.now().toUtc();
      DateTime clock() => now;
      final one = await device(clock: clock);
      final two = await device(clock: clock);
      final id = await one.add('Original');
      await one.sync();
      await two.sync();

      // Both offline. One edits first, two edits a minute later.
      now = now.add(const Duration(minutes: 1));
      await one.rename(id, 'Older edit on one');
      now = now.add(const Duration(minutes: 1));
      await two.rename(id, 'Newer edit on two');

      if (newerSendsFirst) {
        await two.sync();
        await one.sync();
      } else {
        await one.sync();
        await two.sync();
      }
      await one.sync();
      await two.sync();

      expect((await one.titles())[id], 'Newer edit on two');
      expect((await two.titles())[id], 'Newer edit on two');
      final stored = await admin.collection('sync_probe').getOne(id);
      expect(stored.getStringValue('title'), 'Newer edit on two');
      expect(await one.snapshot(), await two.snapshot());
      expect(await one.outboxSize(), 0);
    });
  }

  test('paging: 450 records reach a second device in pages of 100', () async {
    final one = await device();
    for (var i = 0; i < 450; i++) {
      await one.add('Record $i');
    }
    await one.sync();
    final two = await device(pageSize: 100);
    await two.sync();
    expect((await two.titles()).length, 450);
    expect(await two.snapshot(), await one.snapshot());
  });

  test('a file goes up with its record and comes down on the other device', () async {
    final one = await device();
    final two = await device();
    final id = await one.add('With a file');
    final bytes = Uint8List.fromList(List.generate(3000, (i) => i % 251));
    await one.writer.attachFile(
      one.db.syncProbe,
      id,
      field: 'attachment',
      fileName: 'probe.bin',
      bytes: bytes,
    );
    await one.sync();
    expect(await one.db.pendingFiles.count().getSingle(), 0);

    await two.sync();
    final row = (await two.rows()).single;
    expect(row.attachment, startsWith('probe'));
    expect(await two.backend.downloadFile('sync_probe', id, row.attachment), bytes);
  });

  test('live updates: the other device hears about a change', () async {
    final one = await device();
    final two = await device();
    final heard = Completer<String>();
    final sub = two.backend.changes(['sync_probe']).listen((c) {
      if (!heard.isCompleted) heard.complete(c);
    });
    addTearDown(sub.cancel);
    await Future<void>.delayed(const Duration(seconds: 1)); // let it connect

    await one.add('Ping');
    await one.sync();
    expect(await heard.future.timeout(const Duration(seconds: 10)), 'sync_probe');
  });

  test('a device-only planner with 200 records connects, survives a dropped '
      'connection, uploads each record once, then syncs to a second device', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final prefs = InMemoryAuthPrefs();
    final sessions = InMemorySessionStorage();
    const env = AppEnvironment(isWeb: false, isDebug: true);
    var auth = AuthController(prefs: prefs, sessions: sessions, environment: env, localData: db);
    await auth.init();
    await auth.chooseDeviceOnly();
    final profile = auth.state.ownerId!;
    final local = LocalWriter(db, TestWriteContext(ownerId: profile, tracksChanges: false));
    for (var i = 0; i < 200; i++) {
      await local.insert(db.syncProbe, SyncProbeCompanion(title: Value('Planner item $i')));
    }

    final pushes = <String, int>{};
    var made = 0;
    ConnectController connectFor(AuthController auth, {int? dropAfter}) => ConnectController(
      db: db,
      auth: auth,
      backendFor: (client) {
        made++;
        // The second backend (the first upload) drops after [dropAfter].
        return _CountingBackend(
          PocketBaseSyncBackend(client),
          pushes,
          dropAfter: made == 2 ? dropAfter : null,
        );
      },
      log: (_) {},
    );

    var connect = connectFor(auth, dropAfter: 87);
    await connect.init();
    await connect.signIn(serverUrl: config.url, email: user.email, password: user.password);
    if (connect.step == ConnectStep.newPassword) {
      // Users made by a superuser start with a temporary password.
      user.password = _User.newPassword();
      await connect.setNewPassword(user.password);
    }
    expect(connect.step, ConnectStep.paused);
    expect(connect.done, 87);
    expect(await onServer(), 87);
    expect(auth.state, isA<DeviceOnly>(), reason: 'still on this device until done');

    // The app is closed and opened again: new controllers, same storage.
    connect.dispose();
    auth.dispose();
    auth = AuthController(prefs: prefs, sessions: sessions, environment: env, localData: db);
    await auth.init();
    connect = connectFor(auth);
    await connect.init();
    expect(connect.step, ConnectStep.paused);

    await connect.resume();
    expect(connect.step, ConnectStep.done);
    expect(auth.state, isA<SignedIn>());
    expect(await onServer(), 200);
    expect(pushes, hasLength(200));
    expect(pushes.values.every((n) => n == 1), isTrue, reason: 'each record sent once');
    final rows = await db.select(db.syncProbe).get();
    expect(rows.every((r) => r.owner == user.id && r.syncState == SyncState.synced), isTrue);
    connect.dispose();
    auth.dispose();

    final second = await device(pageSize: 64);
    await second.sync();
    expect((await second.titles()).values.toSet(), {
      for (var i = 0; i < 200; i++) 'Planner item $i',
    });
  });

  group('tasks (Step 1.1)', () {
    test('a task with every field, and one with almost none, match on the other device',
        () async {
      final phone = await device();
      final tablet = await device();
      final repo = TaskRepository(phone.db, phone.writer);
      final full = await repo.add(
        TasksCompanion(
          title: const Value('Dentist'),
          notes: const Value('Ask about whitening'),
          dueDate: Value(LocalDate(2026, 12, 10)),
          dueTime: const Value('09:30'),
          priority: const Value(TaskPriority.high),
          status: const Value(TaskStatus.inProgress),
          category: const Value('categoryaaaaaa1'),
          tags: const Value(['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2']),
          recurrence: Value(Recurrence.monthlyByWeekday(2, DateTime.thursday)),
          focusDate: Value(LocalDate(2026, 12, 4)),
          section: const Value('personal'),
          projectId: const Value('projectaaaaaaa1'),
          personId: const Value('personaaaaaaaa1'),
          estimatedMinutes: const Value(60),
          completedAt: Value(DateTime.utc(2026, 12, 4, 10, 15)),
          sortOrder: const Value(2.5),
          rolledFromDate: Value(LocalDate(2026, 12, 3)),
        ),
      );
      final bare = await repo.add(const TasksCompanion(title: Value('Quick one')));
      await phone.sync();
      await tablet.sync();
      expect(await phone.outboxSize(), 0, reason: 'the server accepted both');

      String describe(TaskRecord t) => [
        t.id, t.owner, t.clientUpdated.toIso8601String(), t.title, t.notes,
        t.dueDate, t.dueTime, t.priority, t.status, t.category, t.tags,
        t.recurrence, t.focusDate, t.section, t.projectId, t.personId,
        t.estimatedMinutes, t.completedAt?.toIso8601String(), t.sortOrder,
        t.rolledFromDate,
      ].join('|');
      Future<List<String>> tasks(_Device d) async =>
          [for (final t in await d.db.select(d.db.tasks).get()) describe(t)]..sort();

      expect(await tasks(tablet), await tasks(phone));
      final onTablet = (await TaskRepository(tablet.db, tablet.writer).find(bare))!;
      expect(onTablet.notes, isNull);
      expect(onTablet.dueDate, isNull);
      expect(onTablet.tags, isEmpty);
      final stored = await admin.collection('tasks').getOne(full);
      expect(stored.data['tags'], ['tagaaaaaaaaaaa1', 'tagbbbbbbbbbbb2']);
      expect(stored.data['due_date'], '2026-12-10');
    });

    test('two devices completing a repeating task offline make one next task', () async {
      final phone = await device();
      final repo = TaskRepository(phone.db, phone.writer, clock: () => DateTime(2026, 12, 4, 12));
      final id = await repo.add(
        TasksCompanion(
          title: const Value('Bins out'),
          dueDate: Value(LocalDate(2026, 12, 4)),
          recurrence: Value(Recurrence.weekly({DateTime.friday})),
        ),
      );
      await phone.sync();
      final tablet = await device(clock: TestClock(DateTime.utc(2026, 12, 4, 11)).call);
      await tablet.sync();

      await repo.complete(id);
      await TaskRepository(tablet.db, tablet.writer, clock: () => DateTime(2026, 12, 4, 13))
          .complete(id);
      await phone.sync();
      await tablet.sync();
      await phone.sync();

      final onServer = await admin.collection('tasks').getFullList(
        filter: admin.filter('owner = {:o}', {'o': user.id}),
      );
      expect(onServer, hasLength(2));
      final next = onServer.firstWhere((r) => r.id == TaskRepository.nextOccurrenceId(id));
      expect(next.data['due_date'], '2026-12-11');
      expect(next.data['status'], 'not_started');
      expect(onServer.firstWhere((r) => r.id == id).data['status'], 'completed');
      expect(await phone.outboxSize(), 0);
      expect(await tablet.outboxSize(), 0);
    });

    test('two devices setting up one new account make one set of categories', () async {
      final phone = await device();
      final tablet = await device();
      Future<void> open(_Device d) async {
        await d.sync();
        await const DefaultCategories().plannerReady(
          PlannerReady(db: d.db, writer: d.writer, ownerId: user.id, server: true),
        );
      }

      await open(phone);
      await open(tablet); // before the phone has sent its set
      await phone.sync();
      await tablet.sync();
      await phone.sync();

      final onServer = await admin.collection('categories').getFullList(
        filter: admin.filter('owner = {:o}', {'o': user.id}),
      );
      expect(onServer.map((r) => r.data['name']), unorderedEquals([
        'Work', 'Family', 'Appointments', 'Sports', 'Personal',
        'School', 'Holidays', 'Health', 'Finance', 'Home',
      ]));
      expect(await tablet.db.categories.count().getSingle(), 10);

      // A third device later: the account has categories, so none are added.
      final laptop = await device();
      await open(laptop);
      await laptop.sync();
      expect(
        await admin.collection('categories').getList(
          perPage: 1,
          filter: admin.filter('owner = {:o}', {'o': user.id}),
        ).then((l) => l.totalItems),
        10,
      );
    });
  });

  group('events and settings (Step 1.2)', () {
    Future<List<String>> calendar(_Device d) async => [
      for (final o in OccurrenceService().expand(
        from: LocalDate(2026, 12, 1),
        to: LocalDate(2026, 12, 31),
        events: await d.db.select(d.db.calendarEvents).get(),
      ))
        '${o.firstDay} ${o.title} ${o.start?.toIso8601String() ?? 'all day'}',
    ];

    test('an event with every field, and the settings, match on the other device', () async {
      final phone = await device();
      final tablet = await device();
      final events = EventRepository(phone.db, phone.writer);
      final id = await events.add(
        CalendarEventsCompanion(
          title: const Value('Recital'),
          startDate: Value(LocalDate(2026, 12, 12)),
          endDate: Value(LocalDate(2026, 12, 12)),
          startTime: const Value('18:30'),
          endTime: const Value('20:00'),
          category: const Value('categoryaaaaaa1'),
          personId: const Value('personaaaaaaaa1'),
          location: const Value('School hall'),
          notes: const Value('Bring flowers'),
          reminderMinutes: const Value([30, 1440]),
          recurrence: const Value('RRULE:FREQ=YEARLY'),
          exceptionDates: Value([LocalDate(2027, 12, 12)]),
          linkedType: const Value(LinkedType.memory),
          linkedId: const Value('memoryaaaaaaaa1'),
          timeZone: const Value('America/Denver'),
        ),
      );
      final settings = UserSettingsRepository(phone.db, phone.writer);
      await settings.setTimeZone('America/Chicago');
      await settings.setShowUsHolidays(true);
      await phone.sync();
      await tablet.sync();
      expect(await phone.outboxSize(), 0, reason: 'the server accepted both');

      final onTablet = (await EventRepository(tablet.db, tablet.writer).find(id))!;
      final onPhone = (await events.find(id))!;
      // Every field, the lists included (records compare lists by identity).
      expect(onTablet.toString(), onPhone.toString());
      expect(onTablet.reminderMinutes, [30, 1440]);
      expect(onTablet.exceptionDates, [LocalDate(2027, 12, 12)]);
      expect(
        await UserSettingsRepository(tablet.db, tablet.writer).read(),
        const PlannerSettings(timeZone: 'America/Chicago', showUsHolidays: true),
      );
      final stored = await admin.collection('events').getOne(id);
      expect(stored.data['reminder_minutes'], [30, 1440]);
      expect(stored.data['exception_dates'], ['2027-12-12']);
      expect(stored.data['start_time'], '18:30');
    });

    test('one-day and "this and following" changes show the same on both devices', () async {
      final phone = await device();
      final events = EventRepository(phone.db, phone.writer);
      final id = await events.add(
        CalendarEventsCompanion(
          title: const Value('Practice'),
          startDate: Value(LocalDate(2026, 12, 1)),
          startTime: const Value('16:00'),
          endTime: const Value('17:30'),
          recurrence: const Value('RRULE:FREQ=WEEKLY;BYDAY=TU,TH'),
        ),
      );
      await events.editOccurrence(
        (await events.find(id))!,
        LocalDate(2026, 12, 3),
        const CalendarEventsCompanion(title: Value('Practice (gym)')),
        EditScope.thisOne,
      );
      await events.editOccurrence(
        (await events.find(id))!,
        LocalDate(2026, 12, 15),
        const CalendarEventsCompanion(startTime: Value('17:00'), endTime: Value('18:30')),
        EditScope.thisAndFollowing,
      );
      await events.deleteOccurrence(
        (await events.find(EventRepository.splitId(id, LocalDate(2026, 12, 15))))!,
        LocalDate(2026, 12, 24),
        EditScope.thisOne,
      );
      await phone.sync();
      final tablet = await device();
      await tablet.sync();
      expect(await calendar(tablet), await calendar(phone));
      expect((await calendar(phone)).where((l) => l.contains('2026-12-24')), isEmpty);
      expect((await calendar(phone)).firstWhere((l) => l.startsWith('2026-12-17')), contains('17:00'));
      expect(await phone.outboxSize(), 0);
    });

    test('a changed day deleted and then changed again comes back on the server', () async {
      final phone = await device();
      final events = EventRepository(phone.db, phone.writer);
      final id = await events.add(
        CalendarEventsCompanion(
          title: const Value('Lesson'),
          startDate: Value(LocalDate(2026, 12, 1)),
          allDay: const Value(true),
          recurrence: const Value('RRULE:FREQ=DAILY;COUNT=3'),
        ),
      );
      final day = LocalDate(2026, 12, 2);
      await events.editOccurrence((await events.find(id))!, day, const CalendarEventsCompanion(title: Value('Moved')), EditScope.thisOne);
      await phone.sync();
      await events.deleteOccurrence((await events.find(id))!, day, EditScope.thisOne);
      await phone.sync();
      await events.editOccurrence((await events.find(id))!, day, const CalendarEventsCompanion(title: Value('Back')), EditScope.thisOne);
      await phone.sync();
      final stored = await admin.collection('events').getOne(EventRepository.overrideId(id, day));
      expect((stored.data['title'], stored.data['deleted']), ('Back', false));
      final tablet = await device();
      await tablet.sync();
      expect(await calendar(tablet), await calendar(phone));
    });
  });

  group('notes, lists and reminders (Step 1.3)', () {
    test('a note, a quick-add list item and a reminder match on the other device', () async {
      final phone = await device();
      final tablet = await device();
      final notes = NoteRepository(phone.db, phone.writer);
      final noteId = await notes.add(
        const NotesCompanion(
          title: Value('Gate code'),
          content: Value('4321'),
          tags: Value(['tagaaaaaaaaaaa1']),
          pinned: Value(true),
        ),
      );
      final lists = ListRepository(phone.db, phone.writer);
      await lists.addItem('Milk', quantity: '2');
      final tabletLists = ListRepository(tablet.db, tablet.writer);
      await tabletLists.addItem('Eggs');
      final reminderId = await TaskRepository(phone.db, phone.writer).add(
        TasksCompanion(
          title: const Value('Take out the bins'),
          dueDate: Value(LocalDate(2026, 12, 4)),
          reminderMinutes: const Value([0]),
        ),
      );
      await phone.sync();
      await tablet.sync();
      await phone.sync();
      expect(await phone.outboxSize(), 0, reason: 'the server accepted everything');
      expect(await tablet.outboxSize(), 0);

      final onTablet = (await NoteRepository(tablet.db, tablet.writer).find(noteId))!;
      expect(onTablet.toString(), (await notes.find(noteId))!.toString());
      expect(onTablet.tags, ['tagaaaaaaaaaaa1']);

      final quickId = ListRepository.quickListId(user.id);
      for (final d in [phone, tablet]) {
        expect((await d.db.select(d.db.plannerLists).get()).map((l) => l.id), [quickId]);
        final items = await ListRepository(d.db, d.writer).watchItems(quickId).first;
        expect(items.map((i) => (i.name, i.quantity)).toSet(), {('Milk', '2'), ('Eggs', null)});
      }
      final reminder = (await TaskRepository(tablet.db, tablet.writer).find(reminderId))!;
      expect(reminder.reminderMinutes, [0]);
      final stored = await admin.collection('tasks').getOne(reminderId);
      expect(stored.data['reminder_minutes'], [0]);
      final storedLists = await admin
          .collection('lists')
          .getFullList(filter: admin.filter('owner = {:o}', {'o': user.id}));
      expect(storedLists.map((l) => l.data['list_type']), ['todo']);
    });
  });

  group('the weekly plan (Step 1.5)', () {
    test('two devices planning one week share one plan; carried tasks move', () async {
      final phone = await device();
      final tablet = await device();
      final week = LocalDate(2026, 11, 29);
      final phonePlans = WeeklyPlanRepository(phone.db, phone.writer);
      await phonePlans.setPriority(week, 0, const WeeklyPriority('Q4 report', done: true));
      await phonePlans.setFocus(week, 'Finish strong');
      final tasks = TaskRepository(phone.db, phone.writer);
      final taskId = await tasks.add(
        TasksCompanion(title: const Value('Call the plumber'), dueDate: Value(LocalDate(2026, 11, 25))),
      );
      await phone.sync();
      // The tablet picks the plan up, then adds to the same record.
      await tablet.sync();
      await WeeklyPlanRepository(tablet.db, tablet.writer).setNotes(week, 'Trash on Tuesday');
      await tablet.sync();
      await phone.sync();

      final stored = await admin
          .collection('weekly_plans')
          .getFullList(filter: admin.filter('owner = {:o}', {'o': user.id}));
      expect(stored, hasLength(1), reason: 'one record for the week');
      expect(stored.single.data['week_start'], '2026-11-29');
      expect(stored.single.data['top_priorities'], [
        {'title': 'Q4 report', 'done': true},
        {'title': '', 'done': false},
        {'title': '', 'done': false},
      ]);
      expect(stored.single.data['notes'], 'Trash on Tuesday');
      final onTablet = (await WeeklyPlanRepository(tablet.db, tablet.writer).find(week))!;
      expect(onTablet.toString(), (await phonePlans.find(week))!.toString());
      expect((onTablet.focus, onTablet.notes), ('Finish strong', 'Trash on Tuesday'));

      await tasks.carryForward(
        from: LocalDate(2026, 11, 22),
        to: LocalDate(2026, 11, 28),
        target: week,
      );
      await phone.sync();
      await tablet.sync();
      final storedTasks = await admin
          .collection('tasks')
          .getFullList(filter: admin.filter('owner = {:o}', {'o': user.id}));
      expect(storedTasks, hasLength(1), reason: 'moved, not copied');
      expect(storedTasks.single.data['due_date'], '2026-11-29');
      expect(storedTasks.single.data['rolled_from_date'], '2026-11-25');
      final carried = (await TaskRepository(tablet.db, tablet.writer).find(taskId))!;
      expect((carried.dueDate, carried.rolledFromDate), (week, LocalDate(2026, 11, 25)));
    });
  });

  group('the daily page (Step 1.6)', () {
    test('a day note, the schedule hours and a deferred task match on the other device', () async {
      final phone = await device();
      final tablet = await device();
      final day = LocalDate(2026, 12, 4);
      final notes = DailyNoteRepository(phone.db, phone.writer);
      await notes.setIntention(day, 'Be patient');
      await notes.addReminder(day, 'Bring the permission slip');
      await UserSettingsRepository(phone.db, phone.writer).setDayHours(7, 21);
      final tasks = TaskRepository(phone.db, phone.writer);
      final deferred = await tasks.add(
        TasksCompanion(title: const Value('Clean garage'), dueDate: Value(day)),
      );
      final blocked = await tasks.add(
        TasksCompanion(title: const Value('Write report'), dueDate: Value(day)),
      );
      await tasks.deferToTomorrow(deferred, from: day);
      await tasks.schedule(blocked, day, '09:30');
      await phone.sync();
      await tablet.sync();
      // The tablet adds to the same day's record.
      await DailyNoteRepository(tablet.db, tablet.writer).setNotes(day, 'Dentist moved to 3');
      await tablet.sync();
      await phone.sync();

      final stored = await admin
          .collection('daily_notes')
          .getFullList(filter: admin.filter('owner = {:o}', {'o': user.id}));
      expect(stored, hasLength(1), reason: 'one record for the day');
      expect(stored.single.data['date'], '2026-12-04');
      expect(stored.single.data['tomorrow_reminders'], ['Bring the permission slip']);
      final onPhone = (await notes.find(day))!;
      expect((onPhone.intention, onPhone.notes), ('Be patient', 'Dentist moved to 3'));

      final hours = await UserSettingsRepository(tablet.db, tablet.writer).read();
      expect((hours.dayStartHour, hours.dayEndHour), (7, 21));
      final settings = await admin
          .collection('user_settings')
          .getFullList(filter: admin.filter('owner = {:o}', {'o': user.id}));
      expect((settings.single.data['day_start'], settings.single.data['day_end']), ('07:00', '21:00'));

      final tabletTasks = TaskRepository(tablet.db, tablet.writer);
      final d = (await tabletTasks.find(deferred))!;
      expect((d.dueDate, d.rolledFromDate), (LocalDate(2026, 12, 5), day));
      final b = (await tabletTasks.find(blocked))!;
      expect((b.dueDate, b.dueTime), (day, '09:30'));
    });
  });

  group('notes (Step 1.7)', () {
    test('an attached photo reaches the other device; another account cannot fetch it', () async {
      final phone = await device();
      final tablet = await device();
      final photo = Uint8List.fromList(List.generate(4096, (i) => i % 251));
      final notes = NoteRepository(
        phone.db,
        phone.writer,
        files: FileStore(phone.db, phone.backend.downloadFile),
      );
      final noteId = await notes.add(const NotesCompanion(title: Value('Receipt')));
      await notes.addLink(noteId, const NoteLink(NoteLinkType.task, 'taskaaaaaaaaaa1'));
      final attachmentId = await notes.attach(
        noteId,
        name: 'receipt.png',
        bytes: photo,
        mimeType: 'image/png',
      );
      await phone.sync();
      await tablet.sync();

      final stored = await admin.collection('note_attachments').getOne(attachmentId);
      final fileName = stored.getStringValue('file');
      expect(fileName, isNotEmpty);
      expect(stored.getStringValue('note_id'), noteId);

      // The tablet (same account) downloads it once and keeps it.
      final tabletNotes = NoteRepository(
        tablet.db,
        tablet.writer,
        files: FileStore(tablet.db, tablet.backend.downloadFile),
      );
      final onTablet = (await tabletNotes.watchAttachments(noteId).first).single;
      expect(onTablet.file, fileName);
      expect(await tabletNotes.attachmentBytes(onTablet), photo);
      expect((await tabletNotes.find(noteId))!.links, [
        const NoteLink(NoteLinkType.task, 'taskaaaaaaaaaa1'),
      ]);

      // Someone else, signed in to their own account, gets nothing: not
      // the record, and not the file even with its exact name.
      final stranger = await _User.create(admin, config.url);
      addTearDown(() => admin.collection('users').delete(stranger.id));
      final theirs = PocketBaseSyncBackend(await stranger.signIn());
      await expectLater(
        theirs.downloadFile('note_attachments', attachmentId, fileName),
        throwsA(anything),
      );
      final plain = await http.get(
        Uri.parse('${config.url}/api/files/note_attachments/$attachmentId/$fileName'),
      );
      expect(plain.statusCode, isNot(200), reason: 'protected: no token, no file');
    });
  });

  group('lists (Step 1.8)', () {
    test('both devices make the one grocery list; check-offs on each reach the other', () async {
      final phone = await device();
      final tablet = await device();
      final phoneLists = ListRepository(phone.db, phone.writer);
      final tabletLists = ListRepository(tablet.db, tablet.writer);
      // Both open Lists before either has synced: each makes the grocery list.
      final grocery = await phoneLists.activeGroceryList();
      expect(await tabletLists.activeGroceryList(), grocery);
      final milk = await phoneLists.quickAdd(grocery, '2 gal milk');
      final eggs = await tabletLists.quickAdd(grocery, 'Eggs');
      final packing = await phoneLists.addList('Beach', type: ListType.packing);
      await phoneLists.addItem('Towels', listId: packing, category: 'Bath');
      await phoneLists.saveAsTemplate(packing, name: 'Beach packing');
      await phone.sync();
      await tablet.sync();
      await phone.sync();
      expect(await phone.outboxSize(), 0, reason: 'the server accepted everything');
      expect(await tablet.outboxSize(), 0);

      final active = await admin
          .collection('lists')
          .getFullList(
            filter: admin.filter('owner = {:o} && is_active_grocery = true', {'o': user.id}),
          );
      expect(active.map((l) => l.id), [grocery], reason: 'one active grocery list');

      // Each checks off a different item.
      await phoneLists.setChecked(milk, true);
      await tabletLists.setChecked(eggs, true);
      await phone.sync();
      await tablet.sync();
      await phone.sync();
      for (final lists in [phoneLists, tabletLists]) {
        final items = await lists.watchItems(grocery).first;
        expect(
          {for (final i in items) i.name: (i.checked, i.quantity, i.unit, i.category)},
          {'milk': (true, '2', 'gal', 'Dairy'), 'Eggs': (true, null, null, 'Dairy')},
        );
        final templates = await lists.watchSummaries(ListShelf.templates).first;
        expect(templates.map((t) => (t.list.name, t.itemCount)), [('Beach packing', 1)]);
      }

      // Clearing them on the tablet clears them on the phone too.
      await tabletLists.clearChecked(grocery);
      await tablet.sync();
      await phone.sync();
      expect(await phoneLists.watchItems(grocery).first, isEmpty);
    });
  });

  group('settings (Step 1.9)', () {
    test('every setting and the profile photo reach the other device; removing the photo '
        'removes it on the server', () async {
      final phone = await device();
      // The tablet's later edit must look newer than the phone's.
      final tablet = await device(clock: () => DateTime.now().toUtc().add(const Duration(minutes: 1)));
      final settings = UserSettingsRepository(phone.db, phone.writer);
      final photo = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      );
      await settings.setDisplayName('Sam');
      await settings.setDateOrder(DateOrder.ymd);
      await settings.setCalendarView(DefaultCalendarView.daily);
      await settings.setDefaultReminders([30, 1440]);
      await settings.setTheme(ThemePreference.dark);
      await settings.setFontSize(FontSize.larger);
      await settings.setWeatherCity(const WeatherCity('Denver, Colorado', 39.74, -104.98));
      await settings.setNotification(ReminderKind.bill, false);
      await settings.setNotification(ReminderKind.weeklyPlanning, true);
      await settings.setPrivacyMode(true);
      await settings.setAvatar(
        fileName: 'me.png',
        bytes: photo,
        keep: FileStore(phone.db, phone.backend.downloadFile).keep,
      );
      await phone.sync();
      await tablet.sync();
      expect(await phone.outboxSize(), 0, reason: 'the server accepted everything');

      final onTablet = await UserSettingsRepository(tablet.db, tablet.writer).read();
      expect(
        (onTablet.displayName, onTablet.dateOrder, onTablet.calendarView, onTablet.theme),
        ('Sam', DateOrder.ymd, DefaultCalendarView.daily, ThemePreference.dark),
      );
      expect((onTablet.fontSize, onTablet.privacyMode), (FontSize.larger, true));
      expect(onTablet.defaultReminderMinutes, [30, 1440]);
      expect(onTablet.weatherCity, const WeatherCity('Denver, Colorado', 39.74, -104.98));
      expect(onTablet.notifications.isOn(ReminderKind.bill), isFalse);
      expect(onTablet.notifications.isOn(ReminderKind.weeklyPlanning), isTrue);
      final avatar = onTablet.avatar!;
      expect(avatar, startsWith('me'));
      final tabletFiles = FileStore(tablet.db, tablet.backend.downloadFile);
      final id = UserSettingsRepository(tablet.db, tablet.writer).recordId;
      expect(await tabletFiles.read('user_settings', id, 'avatar', avatar), photo);

      // The tablet removes the photo; the server and the phone lose it too.
      await UserSettingsRepository(tablet.db, tablet.writer).clearAvatar();
      await tablet.sync();
      await phone.sync();
      final stored = await admin.collection('user_settings').getOne(id);
      expect(stored.getStringValue('avatar'), isEmpty);
      expect((await settings.read()).avatar, isNull);
    });
  });
}

/// One device: its own database, writer and sync service.
class _Device {
  _Device(PocketBase client, String owner, {DateTime Function()? clock, int pageSize = 200})
    : db = memoryDatabase() {
    backend = PocketBaseSyncBackend(client);
    writer = LocalWriter(db, TestWriteContext(ownerId: owner), clock: clock);
    service = SyncService(db: db, backend: backend, pageSize: pageSize, log: (_) {});
  }

  final AppDatabase db;
  late final PocketBaseSyncBackend backend;
  late final LocalWriter writer;
  late final SyncService service;

  Future<String> add(String title) =>
      writer.insert(db.syncProbe, SyncProbeCompanion(title: Value(title)));

  Future<void> rename(String id, String title) =>
      writer.update(db.syncProbe, id, SyncProbeCompanion(title: Value(title)));

  Future<void> remove(String id) => writer.delete(db.syncProbe, id);

  /// Syncs and fails the test if the run didn't finish cleanly.
  Future<void> sync() async {
    await service.sync();
    expect(service.status.value.message, isNull);
  }

  Future<List<SyncProbeRecord>> rows() =>
      (db.select(db.syncProbe)..orderBy([(p) => OrderingTerm.asc(p.id)])).get();

  Future<Map<String, String>> titles() async => {
    for (final row in await rows())
      if (!row.deleted) row.id: row.title,
  };

  /// Everything that must match across devices (all but local bookkeeping).
  Future<List<String>> snapshot() async => [
    for (final r in await rows())
      '${r.id}|${r.owner}|${r.deleted}|${r.clientUpdated.toIso8601String()}|'
          '${r.title}|${r.attachment}',
  ];

  Future<int> outboxSize() => db.outbox.count().getSingle();

  Future<void> close() async {
    await backend.close();
    await db.close();
  }
}

/// Wraps a backend: counts pushes per record, and can drop the connection
/// after [dropAfter] pushes (before sending the next).
class _CountingBackend implements SyncBackend {
  _CountingBackend(this._inner, this._pushes, {int? dropAfter}) : _left = dropAfter;

  final SyncBackend _inner;
  final Map<String, int> _pushes;
  int? _left;

  @override
  bool get tracksChanges => _inner.tracksChanges;

  @override
  Future<PushResult> push(String collection, ServerRecord record) async {
    if (_left == 0) throw const SyncOffline('connection dropped (test)');
    if (_left != null) _left = _left! - 1;
    final result = await _inner.push(collection, record);
    final id = record['id']! as String;
    _pushes[id] = (_pushes[id] ?? 0) + 1;
    return result;
  }

  @override
  Future<PullPage> pull(String collection, SyncCursor? after, {int limit = 200}) =>
      _inner.pull(collection, after, limit: limit);

  @override
  Stream<String> changes(List<String> collections) => _inner.changes(collections);

  @override
  Future<ServerRecord> uploadFile(FileUpload file) => _inner.uploadFile(file);

  @override
  Future<Uint8List> downloadFile(String collection, String recordId, String fileName) =>
      _inner.downloadFile(collection, recordId, fileName);

  @override
  Future<bool> hasAnyData(List<String> collections) => _inner.hasAnyData(collections);

  @override
  Future<void> close() => _inner.close();
}

/// A throwaway user, created by the superuser.
class _User {
  _User(this.id, this.email, this.password, this.url);

  final String id;
  final String email;
  String password;
  final String url;

  static final _random = Random.secure();

  static String newPassword() =>
      List.generate(24, (_) => _random.nextInt(36).toRadixString(36)).join();

  static Future<_User> create(PocketBase admin, String url) async {
    final email = 'test-sync-${DateTime.now().microsecondsSinceEpoch}@lifehub.test';
    final password = newPassword();
    final record = await admin.collection('users').create(
      body: {'email': email, 'password': password, 'passwordConfirm': password},
    );
    return _User(record.id, email, password, url);
  }

  /// A client signed in as this user, as a device would be.
  Future<PocketBase> signIn() async {
    final pb = PocketBase(url);
    await pb.collection('users').authWithPassword(email, password);
    return pb;
  }
}

class _Config {
  _Config(this.url, this.email, this.password);

  factory _Config.load() {
    final values = <String, String>{};
    final file = File('backend/.env.local');
    if (file.existsSync()) {
      for (final line in file.readAsLinesSync()) {
        final eq = line.indexOf('=');
        if (eq > 0 && !line.trimLeft().startsWith('#')) {
          values[line.substring(0, eq).trim()] = line.substring(eq + 1).trim();
        }
      }
    }
    String? read(String key) => Platform.environment[key] ?? values[key];
    final email = read('PB_SUPERUSER_EMAIL');
    final password = read('PB_SUPERUSER_PASSWORD');
    if (email == null || email.isEmpty || password == null || password.isEmpty) {
      throw StateError('Set PB_SUPERUSER_EMAIL and PB_SUPERUSER_PASSWORD (see backend/README.md).');
    }
    final url = ServerAddress.normalize(read('PB_URL') ?? 'http://127.0.0.1:8090', requireHttps: false)!;
    return _Config(url, email, password);
  }

  final String url;
  final String email;
  final String password;
}
