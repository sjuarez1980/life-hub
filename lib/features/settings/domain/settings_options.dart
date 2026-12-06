import 'package:life_hub/core/dates.dart';

/// Picks the value whose wire is [wire], or [fallback].
T _fromWire<T extends Enum>(List<T> values, String Function(T) wireOf, String? wire, T fallback) =>
    values.where((v) => wireOf(v) == wire).firstOrNull ?? fallback;

/// How dates are written.
enum DateOrder {
  mdy('mdy', 'Dec 4, 2026'),
  dmy('dmy', '4 Dec 2026'),
  ymd('ymd', '2026-12-04');

  const DateOrder(this.wire, this.example);

  final String wire;

  /// What December 4, 2026 looks like.
  final String example;

  static DateOrder fromWire(String? wire) => _fromWire(values, (v) => v.wire, wire, mdy);

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// [d] written this way: "Dec 4, 2026", "4 Dec 2026" or "2026-12-04".
  String format(LocalDate d) => switch (this) {
    mdy => '${_months[d.month - 1]} ${d.day}, ${d.year}',
    dmy => '${d.day} ${_months[d.month - 1]} ${d.year}',
    ymd => d.toString(),
  };
}

/// The calendar page the Calendar button opens.
enum DefaultCalendarView {
  monthly('monthly', 'Month'),
  weekly('weekly', 'Week'),
  daily('daily', 'Day');

  const DefaultCalendarView(this.wire, this.label);

  final String wire;
  final String label;

  static DefaultCalendarView fromWire(String? wire) =>
      _fromWire(values, (v) => v.wire, wire, monthly);
}

/// Light, dark, or the device's choice.
enum ThemePreference {
  system('system', 'Match device'),
  light('light', 'Light'),
  dark('dark', 'Dark');

  const ThemePreference(this.wire, this.label);

  final String wire;
  final String label;

  static ThemePreference fromWire(String? wire) => _fromWire(values, (v) => v.wire, wire, system);
}

/// Text size, on top of the device's own setting.
enum FontSize {
  small('small', 'Small', 0.9),
  normal('normal', 'Normal', 1.0),
  large('large', 'Large', 1.15),
  larger('larger', 'Larger', 1.3);

  const FontSize(this.wire, this.label, this.scale);

  final String wire;
  final String label;

  /// Multiplies the device's text scale.
  final double scale;

  static FontSize fromWire(String? wire) => _fromWire(values, (v) => v.wire, wire, normal);
}

/// The kinds of reminder that can be turned on or off.
enum ReminderKind {
  task('task', 'Task reminders', on: true),
  event('event', 'Event reminders', on: true),
  appointment('appointment', 'Appointment reminders', on: true),
  bill('bill', 'Bill reminders', on: true),
  habit('habit', 'Habit reminders', on: true),
  birthday('birthday', 'Birthday reminders', on: true),
  maintenance('maintenance', 'Home maintenance reminders', on: true),
  warranty('warranty', 'Warranty reminders', on: true),
  dailyPlanning('daily_planning', 'Daily planning prompt', on: false),
  weeklyPlanning('weekly_planning', 'Weekly planning prompt', on: false);

  const ReminderKind(this.wire, this.label, {required this.on});

  final String wire;
  final String label;

  /// Whether it is on until changed.
  final bool on;
}

/// Which reminder kinds are on. Kinds not saved yet use their default.
class NotificationPrefs {
  const NotificationPrefs([this._saved = const {}]);

  /// From the stored JSON object; anything that isn't a bool is ignored.
  factory NotificationPrefs.fromJson(Object? json) => NotificationPrefs({
    if (json is Map)
      for (final MapEntry(:key, :value) in json.entries)
        if (key is String && value is bool) key: value,
  });

  final Map<String, bool> _saved;

  bool isOn(ReminderKind kind) => _saved[kind.wire] ?? kind.on;

  NotificationPrefs withKind(ReminderKind kind, bool on) =>
      NotificationPrefs({..._saved, kind.wire: on});

  Map<String, bool> toJson() => {for (final k in ReminderKind.values) k.wire: isOn(k)};

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs && ReminderKind.values.every((k) => other.isOn(k) == isOn(k));

  @override
  int get hashCode => Object.hashAll([for (final k in ReminderKind.values) isOn(k)]);
}

/// A place the dashboard shows weather for.
class WeatherCity {
  const WeatherCity(this.name, this.latitude, this.longitude);

  /// "Denver, Colorado, United States".
  final String name;
  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is WeatherCity &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, latitude, longitude);

  @override
  String toString() => 'WeatherCity($name, $latitude, $longitude)';
}
