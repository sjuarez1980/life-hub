import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/dashboard/domain/dashboard_layout.dart';
import 'package:life_hub/features/settings/domain/settings_options.dart';

export 'package:life_hub/features/dashboard/domain/dashboard_layout.dart';
export 'package:life_hub/features/settings/domain/settings_options.dart';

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
    this.dayStartHour = defaultDayStart,
    this.dayEndHour = defaultDayEnd,
    this.displayName,
    this.avatar,
    this.dateOrder = DateOrder.mdy,
    this.calendarView = DefaultCalendarView.monthly,
    this.defaultReminderMinutes = const [],
    this.theme = ThemePreference.system,
    this.fontSize = FontSize.normal,
    this.weatherCity,
    this.notifications = const NotificationPrefs(),
    this.privacyMode = false,
    this.showInventory = false,
    this.dashboardLayout = const DashboardLayout(),
    this.dashboardQuote,
  });

  /// The Dashboard footer when no quote is chosen.
  static const defaultQuote = 'Plan it. Do it. Love this life.';

  /// The Daily schedule's hours when none are chosen: 6 AM to 10 PM.
  static const defaultDayStart = 6;
  static const defaultDayEnd = 22;

  /// "06:00" for 6; the form the server stores.
  static String hourWire(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  /// The hour in "HH:00", or null for anything else.
  static int? hourFromWire(String? wire) {
    final match = RegExp(r'^(\d{2}):00$').firstMatch(wire ?? '');
    final hour = match == null ? null : int.parse(match.group(1)!);
    return hour != null && hour <= 24 ? hour : null;
  }

  /// The IANA zone the calendar shows times in.
  final String timeZone;
  final bool showUsHolidays;

  /// The first day of the week on calendars.
  final WeekStart weekStart;

  /// The hours the Daily schedule shows: from [dayStartHour] (0 to 23) to
  /// [dayEndHour] (1 to 24), start before end.
  final int dayStartHour;
  final int dayEndHour;

  /// What the planner calls its person; null when not set.
  final String? displayName;

  /// The profile photo's stored file name; null for none.
  final String? avatar;

  final DateOrder dateOrder;

  /// The page the Calendar button opens.
  final DefaultCalendarView calendarView;

  /// The reminders (minutes before) new tasks and events start with.
  final List<int> defaultReminderMinutes;

  final ThemePreference theme;
  final FontSize fontSize;
  final WeatherCity? weatherCity;
  final NotificationPrefs notifications;

  /// Lock-screen reminders say only "Reminder", not what for, and the
  /// Dashboard blurs its numbers.
  final bool privacyMode;

  /// Whether the home inventory shows on the Home page (and its warranty
  /// reminders); hidden until turned on.
  final bool showInventory;

  /// The Dashboard's cards and Quick Links.
  final DashboardLayout dashboardLayout;

  /// The Dashboard footer the person chose; null for [defaultQuote].
  final String? dashboardQuote;

  /// The Dashboard footer to show.
  String get quote => dashboardQuote ?? defaultQuote;

  List<Object?> get _fields => [
    timeZone,
    showUsHolidays,
    weekStart,
    dayStartHour,
    dayEndHour,
    displayName,
    avatar,
    dateOrder,
    calendarView,
    defaultReminderMinutes.join(','),
    theme,
    fontSize,
    weatherCity,
    notifications,
    privacyMode,
    showInventory,
    dashboardLayout,
    dashboardQuote,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! PlannerSettings) return false;
    final a = _fields;
    final b = other._fields;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_fields);

  @override
  String toString() =>
      'PlannerSettings($timeZone, holidays: $showUsHolidays, week starts ${weekStart.label}, '
      'day $dayStartHour–$dayEndHour, name: $displayName, ${dateOrder.wire}, '
      '${calendarView.wire}, reminders $defaultReminderMinutes, ${theme.wire}, '
      '${fontSize.wire}, $weatherCity, privacy: $privacyMode)';
}

/// Reads and saves the planner's settings: one record per account, synced
/// like everything else, so every device shows the same settings.
///
/// The record's id is worked out from the owner, so two devices saving
/// settings for one account write the same record (the newer edit wins).
class UserSettingsRepository {
  UserSettingsRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// The biggest profile photo the server takes.
  static const maxAvatarBytes = 5 * 1024 * 1024;

  /// The id of [owner]'s settings record.
  static String idFor(String owner) => derivedId('user-settings:$owner');

  /// The settings record's id for whoever is signed in.
  String get recordId => idFor(_writer.ownerId);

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

  /// Changes the hours the Daily schedule shows. Throws ArgumentError
  /// unless 0 <= [start] < [end] <= 24.
  Future<void> setDayHours(int start, int end) {
    if (start < 0 || end > 24 || start >= end) {
      throw ArgumentError('The day must start before it ends, within 0 to 24 hours.');
    }
    return _save(
      UserSettingsCompanion(
        dayStart: Value(PlannerSettings.hourWire(start)),
        dayEnd: Value(PlannerSettings.hourWire(end)),
      ),
    );
  }

  /// Changes the display name; blank clears it.
  Future<void> setDisplayName(String? name) =>
      _save(UserSettingsCompanion(displayName: Value(_blankToNull(name))));

  Future<void> setDateOrder(DateOrder order) =>
      _save(UserSettingsCompanion(dateFormat: Value(order.wire)));

  Future<void> setCalendarView(DefaultCalendarView view) =>
      _save(UserSettingsCompanion(defaultCalendarView: Value(view.wire)));

  /// The reminders new tasks and events start with: minutes before (0 = at
  /// the time), kept once each, smallest first. Negative minutes are
  /// refused.
  Future<void> setDefaultReminders(List<int> minutes) {
    if (minutes.any((m) => m < 0)) throw ArgumentError('Reminders come before, not after.');
    return _save(
      UserSettingsCompanion(defaultReminderMinutes: Value(minutes.toSet().toList()..sort())),
    );
  }

  Future<void> setTheme(ThemePreference theme) =>
      _save(UserSettingsCompanion(themeMode: Value(theme.wire)));

  Future<void> setFontSize(FontSize size) =>
      _save(UserSettingsCompanion(fontSize: Value(size.wire)));

  /// The weather city, or null for none.
  Future<void> setWeatherCity(WeatherCity? city) => _save(
    UserSettingsCompanion(
      weatherCity: Value(city?.name),
      weatherLat: Value(city?.latitude),
      weatherLon: Value(city?.longitude),
    ),
  );

  /// Turns one kind of reminder on or off.
  Future<void> setNotification(ReminderKind kind, bool on) => _writer.transaction(() async {
    final current = await read();
    await _save(
      UserSettingsCompanion(
        notifications: Value(jsonEncode(current.notifications.withKind(kind, on).toJson())),
      ),
    );
  });

  Future<void> setPrivacyMode(bool on) => _save(UserSettingsCompanion(privacyMode: Value(on)));

  /// Shows or hides the home inventory.
  Future<void> setShowInventory(bool on) =>
      _save(UserSettingsCompanion(showInventory: Value(on)));

  /// Saves the Dashboard's cards and Quick Links.
  Future<void> setDashboardLayout(DashboardLayout layout) =>
      _save(UserSettingsCompanion(dashboardLayout: Value(jsonEncode(layout.toJson()))));

  /// Changes the Dashboard's layout from what is saved now (so two quick
  /// changes don't undo each other).
  Future<void> updateDashboardLayout(DashboardLayout Function(DashboardLayout) change) =>
      _writer.transaction(() async {
        final current = await read();
        await setDashboardLayout(change(current.dashboardLayout));
      });

  /// Saves the Dashboard footer; empty or null goes back to the default.
  Future<void> setDashboardQuote(String? quote) {
    final text = quote?.trim() ?? '';
    if (text.length > maxQuoteLength) throw ArgumentError('Quotes can be up to 300 characters.');
    return _save(UserSettingsCompanion(dashboardQuote: Value(text)));
  }

  static const maxQuoteLength = 300;

  /// Saves a new profile photo. It is queued to upload on the next sync;
  /// [keep] keeps the bytes on this device meanwhile. Up to 5 MB.
  Future<void> setAvatar({
    required String fileName,
    required Uint8List bytes,
    Future<void> Function(String collection, String id, String field, Uint8List bytes)? keep,
  }) async {
    if (bytes.isEmpty) throw ArgumentError('The photo is empty.');
    if (bytes.length > maxAvatarBytes) throw ArgumentError('Photos can be up to 5 MB.');
    final id = recordId;
    await _writer.transaction(() async {
      await _ensureRecord();
      await _writer.attachFile(
        _db.userSettings,
        id,
        field: 'avatar',
        fileName: fileName,
        bytes: bytes,
      );
    });
    await keep?.call('user_settings', id, 'avatar', bytes);
  }

  /// Removes the profile photo.
  Future<void> clearAvatar() => _save(const UserSettingsCompanion(avatar: Value('')));

  Future<void> _save(UserSettingsCompanion changes) => _writer.transaction(() async {
    await _ensureRecord();
    await _writer.update(_db.userSettings, recordId, changes);
  });

  /// Makes the record (with the values shown until now) if there isn't one.
  Future<void> _ensureRecord() async {
    final id = recordId;
    final existing = await (_db.select(
      _db.userSettings,
    )..where((s) => s.id.equals(id) & s.deleted.equals(false))).getSingleOrNull();
    if (existing != null) return;
    final current = await read();
    await _writer.put(
      _db.userSettings,
      id,
      UserSettingsCompanion(
        timeZone: Value(current.timeZone),
        showUsHolidays: Value(current.showUsHolidays),
        weekStart: Value(current.weekStart.wire),
        dayStart: Value(PlannerSettings.hourWire(current.dayStartHour)),
        dayEnd: Value(PlannerSettings.hourWire(current.dayEndHour)),
        displayName: Value(current.displayName),
        dateFormat: Value(current.dateOrder.wire),
        defaultCalendarView: Value(current.calendarView.wire),
        defaultReminderMinutes: Value(current.defaultReminderMinutes),
        themeMode: Value(current.theme.wire),
        fontSize: Value(current.fontSize.wire),
        weatherCity: Value(current.weatherCity?.name),
        weatherLat: Value(current.weatherCity?.latitude),
        weatherLon: Value(current.weatherCity?.longitude),
        notifications: Value(jsonEncode(current.notifications.toJson())),
        privacyMode: Value(current.privacyMode),
        showInventory: Value(current.showInventory),
        dashboardLayout: Value(jsonEncode(current.dashboardLayout.toJson())),
        dashboardQuote: Value(current.dashboardQuote ?? ''),
      ),
    );
  }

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
          dayStartHour: _hours(row).$1,
          dayEndHour: _hours(row).$2,
          displayName: _blankToNull(row.displayName),
          avatar: row.avatar.isEmpty ? null : row.avatar,
          dateOrder: DateOrder.fromWire(row.dateFormat),
          calendarView: DefaultCalendarView.fromWire(row.defaultCalendarView),
          defaultReminderMinutes: row.defaultReminderMinutes,
          theme: ThemePreference.fromWire(row.themeMode),
          fontSize: FontSize.fromWire(row.fontSize),
          weatherCity: _city(row),
          notifications: NotificationPrefs.fromJson(_json(row.notifications)),
          privacyMode: row.privacyMode,
          showInventory: row.showInventory,
          dashboardLayout: DashboardLayout.fromJson(_json(row.dashboardLayout)),
          dashboardQuote: _blankToNull(row.dashboardQuote),
        );

  /// The saved hours, or the defaults when they are missing or don't make
  /// a day (start before end).
  static (int, int) _hours(UserSettingsRecord row) {
    final start = PlannerSettings.hourFromWire(row.dayStart);
    final end = PlannerSettings.hourFromWire(row.dayEnd);
    if (start == null || end == null || start >= end) {
      return (PlannerSettings.defaultDayStart, PlannerSettings.defaultDayEnd);
    }
    return (start, end);
  }

  static WeatherCity? _city(UserSettingsRecord row) {
    final name = _blankToNull(row.weatherCity);
    final lat = row.weatherLat;
    final lon = row.weatherLon;
    return name == null || lat == null || lon == null ? null : WeatherCity(name, lat, lon);
  }

  static Object? _json(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  static String? _blankToNull(String? text) =>
      text == null || text.trim().isEmpty ? null : text.trim();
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
