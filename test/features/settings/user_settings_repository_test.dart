import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/planner_setups.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';

import '../../helpers/fake_sync_backend.dart';

void main() {
  late AppDatabase db;
  late TestWriteContext context;
  late UserSettingsRepository repo;

  setUp(() {
    db = memoryDatabase();
    context = TestWriteContext();
    repo = UserSettingsRepository(db, LocalWriter(db, context, clock: TestClock().call));
  });

  tearDown(() => db.close());

  test('defaults until something is saved: Denver, no holidays', () async {
    expect(await repo.read(), const PlannerSettings());
    expect(const PlannerSettings().timeZone, 'America/Denver');
    expect(await db.userSettings.count().getSingle(), 0);
  });

  test('saving makes one record with the owner\'s id, then edits it', () async {
    await repo.setShowUsHolidays(true);
    await repo.setTimeZone('Europe/London');
    expect(
      await repo.read(),
      const PlannerSettings(timeZone: 'Europe/London', showUsHolidays: true),
    );
    final rows = await db.select(db.userSettings).get();
    expect(rows.map((r) => r.id), [UserSettingsRepository.idFor('user00000000001')]);
    expect(await db.outbox.count().getSingle(), 1);
  });

  test('an unknown zone is refused', () async {
    expect(() => repo.setTimeZone('Mars/Base'), throwsArgumentError);
    expect(await db.userSettings.count().getSingle(), 0);
  });

  test('watch follows changes', () async {
    final seen = <PlannerSettings>[];
    final sub = repo.watch().listen(seen.add);
    addTearDown(sub.cancel);
    await pumpEventQueue();
    await repo.setTimeZone('Asia/Tokyo');
    await pumpEventQueue();
    expect(seen.first, const PlannerSettings());
    expect(seen.last.timeZone, 'Asia/Tokyo');
  });

  test('an unknown zone from the server reads as Denver', () async {
    await repo.setTimeZone('Asia/Tokyo');
    await db.customStatement("UPDATE user_settings SET time_zone = 'Atlantis/Lost'");
    expect((await repo.read()).timeZone, 'America/Denver');
  });

  test('the week starts on Sunday until another day is chosen', () async {
    expect((await repo.read()).weekStart, WeekStart.sunday);
    await repo.setWeekStart(WeekStart.monday);
    await repo.setShowUsHolidays(true);
    expect(
      await repo.read(),
      const PlannerSettings(showUsHolidays: true, weekStart: WeekStart.monday),
    );
    expect((await db.select(db.userSettings).getSingle()).weekStart, 'monday');
    await db.customStatement("UPDATE user_settings SET week_start = 'tuesday'");
    expect((await repo.read()).weekStart, WeekStart.sunday, reason: 'unknown reads as Sunday');
  });

  test('the daily schedule runs 6 AM to 10 PM until other hours are chosen', () async {
    final first = await repo.read();
    expect((first.dayStartHour, first.dayEndHour), (6, 22));
    await repo.setDayHours(0, 24);
    var row = await db.select(db.userSettings).getSingle();
    expect((row.dayStart, row.dayEnd), ('00:00', '24:00'));
    await repo.setDayHours(8, 18);
    final saved = await repo.read();
    expect((saved.dayStartHour, saved.dayEndHour), (8, 18));
    row = await db.select(db.userSettings).getSingle();
    expect((row.dayStart, row.dayEnd), ('08:00', '18:00'));
  });

  test('hours that do not make a day are refused, or read as the default', () async {
    expect(() => repo.setDayHours(10, 10), throwsArgumentError);
    expect(() => repo.setDayHours(-1, 10), throwsArgumentError);
    expect(() => repo.setDayHours(6, 25), throwsArgumentError);
    expect(await db.userSettings.count().getSingle(), 0);
    await repo.setDayHours(8, 18);
    await db.customStatement("UPDATE user_settings SET day_start = '20:00'");
    var hours = await repo.read();
    expect((hours.dayStartHour, hours.dayEndHour), (6, 22), reason: 'start after end');
    await db.customStatement("UPDATE user_settings SET day_start = '7:30'");
    hours = await repo.read();
    expect((hours.dayStartHour, hours.dayEndHour), (6, 22), reason: 'not a whole hour');
    expect(PlannerSettings.hourWire(7), '07:00');
    expect(PlannerSettings.hourFromWire('24:00'), 24);
    expect(PlannerSettings.hourFromWire('25:00'), isNull);
    expect(PlannerSettings.hourFromWire(null), isNull);
  });

  test('two devices of one account share one settings record', () async {
    final server = FakeSyncServer();
    final other = memoryDatabase();
    addTearDown(other.close);
    final otherRepo = UserSettingsRepository(
      other,
      LocalWriter(
        other,
        TestWriteContext(),
        clock: (TestClock()..advance(const Duration(hours: 1))).call,
      ),
    );
    await repo.setShowUsHolidays(true);
    await otherRepo.setTimeZone('Europe/Paris');
    final here = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
    final there = SyncService(db: other, backend: FakeSyncBackend(server), log: (_) {});
    await here.sync();
    await there.sync();
    await here.sync();
    expect(server.live('user_settings'), hasLength(1));
    // The newer save (the other device, an hour later) wins as a whole.
    expect(await repo.read(), await otherRepo.read());
    expect((await otherRepo.read()).timeZone, 'Europe/Paris');
  });

  test('moving a device-only planner to an account re-keys the record', () async {
    final local = TestWriteContext(ownerId: 'local0000000001', tracksChanges: false);
    final deviceRepo = UserSettingsRepository(db, LocalWriter(db, local, clock: TestClock().call));
    await deviceRepo.setTimeZone('America/Chicago');
    await db.customStatement("UPDATE user_settings SET owner = 'user00000000001'");
    await const UserSettingsSetup().ownerChanged(
      db,
      from: 'local0000000001',
      to: 'user00000000001',
    );
    final row = await db.select(db.userSettings).getSingle();
    expect(row.id, UserSettingsRepository.idFor('user00000000001'));
    expect((await repo.read()).timeZone, 'America/Chicago');
    expect(plannerSetups.whereType<UserSettingsSetup>(), hasLength(1));
  });

  group('Step 1.9 settings', () {
    test('defaults: system theme, normal text, month view, task and event reminders on', () {
      const s = PlannerSettings();
      expect(
        (s.theme, s.fontSize, s.calendarView, s.dateOrder),
        (ThemePreference.system, FontSize.normal, DefaultCalendarView.monthly, DateOrder.mdy),
      );
      expect((s.displayName, s.avatar, s.weatherCity, s.privacyMode), (null, null, null, false));
      expect(s.defaultReminderMinutes, isEmpty);
      expect(
        {for (final k in ReminderKind.values) k: s.notifications.isOn(k)},
        {
          ReminderKind.task: true,
          ReminderKind.event: true,
          ReminderKind.appointment: true,
          ReminderKind.bill: true,
          ReminderKind.habit: true,
          ReminderKind.birthday: true,
          ReminderKind.maintenance: true,
          ReminderKind.warranty: true,
          ReminderKind.dailyPlanning: false,
          ReminderKind.weeklyPlanning: false,
        },
      );
    });

    test('every setting saves and reads back', () async {
      await repo.setDisplayName('  Sam ');
      await repo.setDateOrder(DateOrder.dmy);
      await repo.setCalendarView(DefaultCalendarView.weekly);
      await repo.setDefaultReminders([60, 15, 15]);
      await repo.setTheme(ThemePreference.dark);
      await repo.setFontSize(FontSize.large);
      await repo.setWeatherCity(const WeatherCity('Denver, Colorado', 39.74, -104.98));
      await repo.setNotification(ReminderKind.event, false);
      await repo.setNotification(ReminderKind.dailyPlanning, true);
      await repo.setPrivacyMode(true);
      final s = await repo.read();
      expect(
        (s.displayName, s.dateOrder, s.calendarView, s.theme, s.fontSize),
        ('Sam', DateOrder.dmy, DefaultCalendarView.weekly, ThemePreference.dark, FontSize.large),
      );
      expect(s.defaultReminderMinutes, [15, 60]);
      expect(s.weatherCity, const WeatherCity('Denver, Colorado', 39.74, -104.98));
      expect(s.notifications.isOn(ReminderKind.event), isFalse);
      expect(s.notifications.isOn(ReminderKind.dailyPlanning), isTrue);
      expect(s.notifications.isOn(ReminderKind.task), isTrue);
      expect(s.privacyMode, isTrue);
      expect(await db.select(db.userSettings).get(), hasLength(1));
      await repo.setDisplayName('');
      await repo.setWeatherCity(null);
      final cleared = await repo.read();
      expect((cleared.displayName, cleared.weatherCity), (null, null));
      expect(() => repo.setDefaultReminders([-5]), throwsArgumentError);
    });

    test('the date order writes dates its way', () {
      final d = LocalDate(2026, 12, 4);
      expect(
        [for (final o in DateOrder.values) o.format(d)],
        ['Dec 4, 2026', '4 Dec 2026', '2026-12-04'],
      );
      expect(DateOrder.fromWire('nonsense'), DateOrder.mdy);
    });

    test('bad stored notification settings fall back to the defaults', () async {
      await repo.setPrivacyMode(true);
      await db.customStatement("UPDATE user_settings SET notifications = 'not json'");
      expect((await repo.read()).notifications, const NotificationPrefs());
      await db.customStatement(
        '''UPDATE user_settings SET notifications = '{"task":"yes","event":false}' ''',
      );
      final n = (await repo.read()).notifications;
      expect((n.isOn(ReminderKind.task), n.isOn(ReminderKind.event)), (true, false));
    });

    test('the profile photo is queued to upload and kept here', () async {
      final kept = <String>[];
      final photo = Uint8List.fromList(List.generate(100, (i) => i));
      await repo.setAvatar(
        fileName: 'me.png',
        bytes: photo,
        keep: (collection, id, field, bytes) async => kept.add('$collection/$id/$field'),
      );
      expect((await repo.read()).avatar, 'me.png');
      expect(kept, ['user_settings/${UserSettingsRepository.idFor('user00000000001')}/avatar']);
      expect(await db.pendingFiles.count().getSingle(), 1);
      expect(
        () => repo.setAvatar(
          fileName: 'big.png',
          bytes: Uint8List(UserSettingsRepository.maxAvatarBytes + 1),
        ),
        throwsArgumentError,
      );
      await repo.clearAvatar();
      expect((await repo.read()).avatar, isNull);
    });

    test('settings changed on two devices meet on both through sync', () async {
      final server = FakeSyncServer();
      final other = memoryDatabase();
      addTearDown(other.close);
      final otherRepo = UserSettingsRepository(
        other,
        LocalWriter(
          other,
          TestWriteContext(),
          clock: (TestClock()..advance(const Duration(hours: 1))).call,
        ),
      );
      final here = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
      final there = SyncService(db: other, backend: FakeSyncBackend(server), log: (_) {});
      await repo.setTheme(ThemePreference.dark);
      await repo.setDefaultReminders([10]);
      await here.sync();
      await there.sync();
      expect((await otherRepo.read()).theme, ThemePreference.dark);
      await otherRepo.setNotification(ReminderKind.task, false);
      await otherRepo.setWeatherCity(const WeatherCity('Paris, France', 48.85, 2.35));
      await there.sync();
      await here.sync();
      final s = await repo.read();
      expect((s.theme, s.weatherCity?.name), (ThemePreference.dark, 'Paris, France'));
      expect(s.defaultReminderMinutes, [10]);
      expect(s.notifications.isOn(ReminderKind.task), isFalse);
      final stored = server.live('user_settings').single;
      expect(stored['notifications'], isA<Map<String, Object?>>());
      expect(stored['default_reminder_minutes'], [10]);
    });
  });

  group('dashboard', () {
    const link = QuickLink(id: 'l1', label: 'Notes', icon: 'note', target: '/notes');

    test('the layout is saved, changed in place and read back', () async {
      expect((await repo.read()).dashboardLayout, const DashboardLayout());
      await repo.setDashboardLayout(const DashboardLayout().withQuickLinks([link]));
      await repo.updateDashboardLayout((l) => l.withVisible(DashboardCard.grocery, false));
      final layout = (await repo.read()).dashboardLayout;
      expect(layout.quickLinks, [link]);
      expect(layout.isVisible(DashboardCard.grocery), isFalse);
    });

    test('the quote: trimmed, blank means the default, too long is refused', () async {
      expect((await repo.read()).quote, PlannerSettings.defaultQuote);
      await repo.setDashboardQuote('  One day at a time.  ');
      expect((await repo.read()).dashboardQuote, 'One day at a time.');
      expect((await repo.read()).quote, 'One day at a time.');
      await repo.setDashboardQuote('   ');
      expect((await repo.read()).dashboardQuote, isNull);
      expect((await repo.read()).quote, PlannerSettings.defaultQuote);
      expect(
        () => repo.setDashboardQuote('x' * (UserSettingsRepository.maxQuoteLength + 1)),
        throwsArgumentError,
      );
    });

    test('layout and quote reach the server', () async {
      final server = FakeSyncServer();
      final here = SyncService(db: db, backend: FakeSyncBackend(server), log: (_) {});
      await repo.setDashboardLayout(const DashboardLayout().withQuickLinks([link]));
      await repo.setDashboardQuote('Breathe.');
      await here.sync();
      final stored = server.live('user_settings').single;
      expect(stored['dashboard_quote'], 'Breathe.');
      expect((stored['dashboard_layout'] as Map)['quick_links'], [link.toJson()]);
    });
  });
}
