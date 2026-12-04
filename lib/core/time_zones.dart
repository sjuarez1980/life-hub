import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// IANA time zones (America/Denver, ...), with daylight-saving rules,
/// worked out on the device from the bundled database (no network).
abstract final class TimeZones {
  /// The calendar's zone until the person picks another.
  static const defaultZone = 'America/Denver';

  static bool _ready = false;

  /// Loads the zone database once. Safe to call often.
  static void ensureInitialized() {
    if (_ready) return;
    tzdata.initializeTimeZones();
    _ready = true;
  }

  /// The zone called [name], or [defaultZone] when it is null or unknown.
  static tz.Location location(String? name) {
    ensureInitialized();
    if (name != null && tz.timeZoneDatabase.locations.containsKey(name)) {
      return tz.getLocation(name);
    }
    return tz.getLocation(defaultZone);
  }

  /// Whether [name] is a zone in the database.
  static bool isValid(String name) {
    ensureInitialized();
    return tz.timeZoneDatabase.locations.containsKey(name);
  }

  /// Every zone name, sorted.
  static List<String> get names {
    ensureInitialized();
    return tz.timeZoneDatabase.locations.keys.toList()..sort();
  }
}
