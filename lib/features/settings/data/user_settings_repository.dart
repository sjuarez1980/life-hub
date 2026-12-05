import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/core/time_zones.dart';

/// The days a calendar week can start on.
enum WeekStart {
  sunday('sunday', 'Sunday', DateTime.sunday),
  monday('monday', 'Monday', DateTime.monday),
  saturday('saturday', 'Saturday', DateTime.saturday);

  const WeekStart(this.wire, this.label, this.weekday);

  /// The value saved on the server.
  final String wire;
  final String label;

  /// 1 (Monday) to 7 (Sunday), as DateTime.weekday.
  final int weekday;

  /// The week start saved as [wire]; Sunday for anything else.
  static WeekStart fromWire(String? wire) =>
      values.where((w) => w.wire == wire).firstOrNull ?? sunday;
}

/// The planner's settings, with defaults for anything not saved yet.
class PlannerSettings {
  const PlannerSettings({
    this.timeZone = TimeZones.defaultZone,
    this.showUsHolidays = false,
    this.weekStart = WeekStart.sunday,
  });

  /// The IANA zone the calendar shows times in.
  final String timeZone;
  final bool showUsHolidays;

  /// The first day of the week on calendars.
  final WeekStart weekStart;

  @override
  bool operator ==(Object other) =>
      other is PlannerSettings &&
      other.timeZone == timeZone &&
      other.showUsHolidays == showUsHolidays &&
      other.weekStart == weekStart;

  @override
  int get hashCode => Object.hash(timeZone, showUsHolidays, weekStart);

  @override
  String toString() =>
      'PlannerSettings($timeZone, holidays: $showUsHolidays, week starts ${weekStart.label})';
}

/// Reads and saves the planner's settings: one record per account, synced
/// like everything else, so every device shows the same time zone.
///
/// The record's id is worked out from the owner, so two devices saving
/// settings for one account write the same record (the newer edit wins).
class UserSettingsRepository {
  UserSettingsRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// The id of [owner]'s settings record.
  static String idFor(String owner) => derivedId('user-settings:$owner');

  Stream<PlannerSettings> watch() => _query().watchSingleOrNull().map(_toSettings);

  Future<PlannerSettings> read() async => _toSettings(await _query().getSingleOrNull());

  /// Changes the time zone. Throws ArgumentError for an unknown zone.
  Future<void> setTimeZone(String zone) {
    if (!TimeZones.isValid(zone)) {
      throw ArgumentError.value(zone, 'zone', 'Not a known time zone');
    }
    return _save(UserSettingsCompanion(timeZone: Value(zone)));
  }

  Future<void> setShowUsHolidays(bool show) =>
      _save(UserSettingsCompanion(showUsHolidays: Value(show)));

  Future<void> setWeekStart(WeekStart start) =>
      _save(UserSettingsCompanion(weekStart: Value(start.wire)));

  Future<void> _save(UserSettingsCompanion changes) => _writer.transaction(() async {
    final id = idFor(_writer.ownerId);
    final existing = await (_db.select(
      _db.userSettings,
    )..where((s) => s.id.equals(id) & s.deleted.equals(false))).getSingleOrNull();
    if (existing != null) {
      await _writer.update(_db.userSettings, id, changes);
    } else {
      final current = await read();
      await _writer.put(
        _db.userSettings,
        id,
        UserSettingsCompanion(
          timeZone: Value(current.timeZone),
          showUsHolidays: Value(current.showUsHolidays),
          weekStart: Value(current.weekStart.wire),
        ).copyWith(
          timeZone: changes.timeZone.present ? changes.timeZone : null,
          showUsHolidays: changes.showUsHolidays.present ? changes.showUsHolidays : null,
          weekStart: changes.weekStart.present ? changes.weekStart : null,
        ),
      );
    }
  });

  // The planner's own record first; any other (from before a re-key) after.
  SimpleSelectStatement<$UserSettingsTable, UserSettingsRecord> _query() {
    String? owner;
    try {
      owner = _writer.ownerId;
    } on StateError {
      owner = null;
    }
    final id = owner == null ? null : idFor(owner);
    return _db.select(_db.userSettings)
      ..where((s) => s.deleted.equals(false))
      ..orderBy([
        if (id != null) (s) => OrderingTerm.desc(s.id.equals(id)),
        (s) => OrderingTerm.desc(s.clientUpdated),
      ])
      ..limit(1);
  }

  static PlannerSettings _toSettings(UserSettingsRecord? row) => row == null
      ? const PlannerSettings()
      : PlannerSettings(
          timeZone: row.timeZone != null && TimeZones.isValid(row.timeZone!)
              ? row.timeZone!
              : TimeZones.defaultZone,
          showUsHolidays: row.showUsHolidays,
          weekStart: WeekStart.fromWire(row.weekStart),
        );
}

/// Keeps the settings record's id in step with its owner when a
/// device-only planner moves to an account (see UserSettingsRepository).
class UserSettingsSetup implements PlannerSetup {
  const UserSettingsSetup();

  @override
  Future<void> plannerReady(PlannerReady ready) async {}

  @override
  Future<void> ownerChanged(AppDatabase db, {required String from, required String to}) =>
      db.customUpdate(
        'UPDATE user_settings SET id = ? WHERE id = ?',
        variables: [
          Variable<String>(UserSettingsRepository.idFor(to)),
          Variable<String>(UserSettingsRepository.idFor(from)),
        ],
        updates: {db.userSettings},
        updateKind: UpdateKind.update,
      );
}
