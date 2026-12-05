import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/planner_setups.dart';
import 'package:life_hub/core/database/app_database.dart';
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
}
