import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// The details the Dashboard's Family card can show for a person, besides
/// their name (which always shows). Contacts and notes are never offered:
/// sensitive details stay off shared cards.
enum DashboardField {
  photo('photo', 'Photo'),
  nickname('nickname', 'Nickname'),
  age('age', 'Age'),
  grade('grade', 'Grade'),
  school('school', 'School'),
  activities('activities', 'Activities'),
  interests('interests', 'Interests');

  const DashboardField(this.wire, this.label);

  final String wire;
  final String label;

  /// What a new profile shows: the photo and activities.
  static const defaults = {photo, activities};

  static DashboardField? fromWire(Object? wire) {
    for (final f in values) {
      if (f.wire == wire) return f;
    }
    return null;
  }
}

/// The Dashboard details as a JSON array of wire names. A missing value
/// (null column) means [DashboardField.defaults].
class DashboardFieldsConverter
    extends TypeConverter<Set<DashboardField>, String> {
  const DashboardFieldsConverter();

  @override
  Set<DashboardField> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    if (decoded is! List) return const {};
    return {for (final w in decoded) ?DashboardField.fromWire(w)};
  }

  @override
  String toSql(Set<DashboardField> value) => jsonEncode([
    // In the enum's order, so the stored text doesn't depend on tap order.
    for (final f in DashboardField.values)
      if (value.contains(f)) f.wire,
  ]);
}

/// An important contact for a family member: a coach, a teacher, a doctor.
class FamilyContact {
  const FamilyContact({required this.name, this.role = '', this.phone = ''});

  /// Reads one entry of the server's JSON list; null when it has no name.
  static FamilyContact? fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['name'];
    if (name is! String || name.trim().isEmpty) return null;
    String text(Object? v) => v is String ? v : '';
    return FamilyContact(
      name: name,
      role: text(json['role']),
      phone: text(json['phone']),
    );
  }

  final String name;

  /// "Soccer coach", "Teacher".
  final String role;
  final String phone;

  Map<String, Object?> toJson() => {'name': name, 'role': role, 'phone': phone};

  @override
  bool operator ==(Object other) =>
      other is FamilyContact &&
      other.name == name &&
      other.role == role &&
      other.phone == phone;

  @override
  int get hashCode => Object.hash(name, role, phone);

  @override
  String toString() => 'FamilyContact($name, $role, $phone)';
}

/// A member's contacts as a JSON array of {"name", "role", "phone"}.
class FamilyContactListConverter
    extends TypeConverter<List<FamilyContact>, String> {
  const FamilyContactListConverter();

  @override
  List<FamilyContact> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    if (decoded is! List) return const [];
    return [for (final c in decoded) ?FamilyContact.fromJson(c)];
  }

  @override
  String toSql(List<FamilyContact> value) =>
      jsonEncode([for (final c in value) c.toJson()]);
}

/// Family member profiles (the server's `family_members` collection).
/// Tasks and events link to a member with their `personId`.
@DataClassName('FamilyMemberRecord')
class FamilyMembers extends Table with OwnedRecord {
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// "Boob", "Aves".
  TextColumn get nickname => text().nullable()();

  /// The photo's stored file name (a protected file field; empty for none).
  TextColumn get photo => text().withDefault(const Constant(''))();

  /// A plain date. Age is worked out from it, never stored.
  TextColumn get birthday =>
      text().map(const LocalDateConverter()).nullable()();
  BoolColumn get showAge => boolean().withDefault(const Constant(false))();
  TextColumn get grade => text().nullable()();
  TextColumn get school => text().nullable()();

  /// A theme color name (PlannerCategory.name), never a color value.
  TextColumn get color => text().nullable()();

  /// "Soccer", "Piano", as a JSON array.
  TextColumn get activities =>
      text().map(const IdListConverter()).withDefault(const Constant('[]'))();
  TextColumn get interests => text().nullable()();
  TextColumn get contacts => text()
      .map(const FamilyContactListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get notes => text().nullable()();
  RealColumn get sortOrder => real().withDefault(const Constant(0))();

  /// What the Dashboard's Family card shows besides the name; null means
  /// [DashboardField.defaults].
  TextColumn get dashboardFields =>
      text().map(const DashboardFieldsConverter()).nullable()();

  /// Minutes before the birthday (from 9 AM on the day) to remind; null
  /// for no reminder (Step 2.2).
  IntColumn get birthdayReminder => integer().nullable()();
}
