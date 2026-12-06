import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/calendar/data/event_tables.dart';
import 'package:life_hub/features/family/data/family_tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// What a weekly time in an activity's schedule is.
enum SlotKind {
  practice('practice', 'Practice', EventType.practice),
  game('game', 'Game', EventType.game),
  performance('performance', 'Performance', EventType.performance),
  competition('competition', 'Competition', EventType.competition),
  other('other', 'Other', null);

  const SlotKind(this.wire, this.label, this.eventType);

  final String wire;
  final String label;

  /// The type its events get.
  final EventType? eventType;

  static SlotKind fromWire(Object? wire) =>
      values.firstWhere((k) => k.wire == wire, orElse: () => other);
}

/// RRULE day codes, Monday first (index + 1 is DateTime.weekday).
const weekdayCodes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

/// One weekly time in an activity season: "Practice, Tue and Thu,
/// 5:30–7:00 PM at Field 3". It becomes one repeating event; [eventId]
/// points at it once made.
@immutable
class ScheduleSlot {
  const ScheduleSlot({
    required this.id,
    required this.kind,
    required this.days,
    this.startTime,
    this.endTime,
    this.location = '',
    this.eventId,
  });

  /// Reads one entry of the stored JSON list; null when unusable.
  static ScheduleSlot? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final days = json['days'];
    if (id is! String || id.isEmpty || days is! List) return null;
    final weekdays = <int>{
      for (final d in days)
        if (weekdayCodes.contains(d)) weekdayCodes.indexOf(d as String) + 1,
    };
    if (weekdays.isEmpty) return null;
    String? time(Object? v) =>
        v is String && RegExp(r'^\d{2}:\d{2}$').hasMatch(v) ? v : null;
    final event = json['event_id'];
    final location = json['location'];
    return ScheduleSlot(
      id: id,
      kind: SlotKind.fromWire(json['kind']),
      days: (weekdays.toList()..sort()),
      startTime: time(json['start_time']),
      endTime: time(json['end_time']),
      location: location is String ? location : '',
      eventId: event is String && event.isNotEmpty ? event : null,
    );
  }

  final String id;
  final SlotKind kind;

  /// DateTime.weekday numbers (1 = Monday), sorted.
  final List<int> days;

  /// "HH:MM"; no start time means all day.
  final String? startTime;
  final String? endTime;

  /// Where, when it differs from the activity's location.
  final String location;
  final String? eventId;

  ScheduleSlot copyWith({
    SlotKind? kind,
    List<int>? days,
    ValueGetter<String?>? startTime,
    ValueGetter<String?>? endTime,
    String? location,
    ValueGetter<String?>? eventId,
  }) => ScheduleSlot(
    id: id,
    kind: kind ?? this.kind,
    days: days ?? this.days,
    startTime: startTime == null ? this.startTime : startTime(),
    endTime: endTime == null ? this.endTime : endTime(),
    location: location ?? this.location,
    eventId: eventId == null ? this.eventId : eventId(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.wire,
    'days': [for (final d in days) weekdayCodes[d - 1]],
    'start_time': startTime,
    'end_time': endTime,
    'location': location,
    'event_id': eventId,
  };

  @override
  bool operator ==(Object other) =>
      other is ScheduleSlot &&
      other.id == id &&
      other.kind == kind &&
      listEquals(other.days, days) &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.location == location &&
      other.eventId == eventId;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    Object.hashAll(days),
    startTime,
    endTime,
    location,
    eventId,
  );

  @override
  String toString() => 'ScheduleSlot($id ${kind.wire} $days $startTime)';
}

/// The schedule as a JSON array of slots.
class ScheduleConverter extends TypeConverter<List<ScheduleSlot>, String> {
  const ScheduleConverter();

  @override
  List<ScheduleSlot> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    if (decoded is! List) return const [];
    return [for (final s in decoded) ?ScheduleSlot.fromJson(s)];
  }

  @override
  String toSql(List<ScheduleSlot> value) =>
      jsonEncode([for (final s in value) s.toJson()]);
}

/// A coach as a JSON object {name, role, phone}; no name reads as none.
class CoachConverter extends TypeConverter<FamilyContact, String> {
  const CoachConverter();

  @override
  FamilyContact fromSql(String fromDb) {
    final decoded = fromDb.isEmpty ? null : jsonDecode(fromDb);
    return FamilyContact.fromJson(decoded) ?? const FamilyContact(name: '');
  }

  @override
  String toSql(FamilyContact value) => jsonEncode(value.toJson());
}

/// Activity seasons (the server's `activities` collection): Baseball for
/// Corbin, March to May. Its schedule's events are ordinary events linked
/// back with linked_type "activity".
@DataClassName('ActivityRecord')
class Activities extends Table with OwnedRecord {
  /// The family member.
  TextColumn get personId => text().nullable()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get seasonStart => text().map(const LocalDateConverter())();
  TextColumn get seasonEnd => text().map(const LocalDateConverter())();
  TextColumn get schedule =>
      text().map(const ScheduleConverter()).withDefault(const Constant('[]'))();
  TextColumn get location => text().nullable()();
  TextColumn get coach => text().map(const CoachConverter()).nullable()();
  TextColumn get notes => text().nullable()();

  /// A category id for its events.
  TextColumn get category => text().nullable()();

  /// Reminders for its events, minutes before.
  TextColumn get reminderMinutes =>
      text().map(const IntListConverter()).withDefault(const Constant('[]'))();

  /// A list to take along (usually a packing list).
  TextColumn get packingListId => text().nullable()();
}
