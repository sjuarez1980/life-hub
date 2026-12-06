import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// Reads and changes family member profiles. Reads come only from the local
/// database; changes go through [LocalWriter], so they sync.
class FamilyRepository {
  FamilyRepository(this._db, this._writer, {FileStore? files})
    : _files = files ?? FileStore(_db, (_, _, _) async => null);

  final AppDatabase _db;
  final LocalWriter _writer;
  final FileStore _files;

  static const collection = 'family_members';
  static const maxPhotoBytes = 5 * 1024 * 1024;

  /// Everyone, in their order, then by name.
  Stream<List<FamilyMemberRecord>> watchMembers() =>
      (_db.select(_db.familyMembers)
            ..where((m) => m.deleted.equals(false))
            ..orderBy([
              (m) => OrderingTerm.asc(m.sortOrder),
              (m) => OrderingTerm.asc(m.name),
              (m) => OrderingTerm.asc(m.id),
            ]))
          .watch();

  Stream<FamilyMemberRecord?> watchMember(String id) =>
      (_db.select(_db.familyMembers)
            ..where((m) => m.id.equals(id) & m.deleted.equals(false)))
          .watchSingleOrNull();

  Future<FamilyMemberRecord?> find(String id) => (_db.select(
    _db.familyMembers,
  )..where((m) => m.id.equals(id) & m.deleted.equals(false))).getSingleOrNull();

  /// Adds a person at the end of the family. A new profile shows the
  /// default details on the Dashboard (null dashboard fields).
  Future<String> add(FamilyMembersCompanion values) =>
      _writer.transaction(() async {
        final name = values.name.present ? values.name.value.trim() : '';
        if (name.isEmpty) throw ArgumentError('A family member needs a name.');
        final last =
            await (_db.selectOnly(_db.familyMembers)
                  ..addColumns([_db.familyMembers.sortOrder.max()])
                  ..where(_db.familyMembers.deleted.equals(false)))
                .map((row) => row.read(_db.familyMembers.sortOrder.max()))
                .getSingle();
        return _writer.insert(
          _db.familyMembers,
          values.copyWith(name: Value(name), sortOrder: Value((last ?? 0) + 1)),
        );
      });

  Future<void> edit(String id, FamilyMembersCompanion values) {
    if (values.name.present && values.name.value.trim().isEmpty) {
      throw ArgumentError('A family member needs a name.');
    }
    return _writer.update(_db.familyMembers, id, values);
  }

  /// Saves which details the Dashboard shows for [id].
  Future<void> setDashboardFields(String id, Set<DashboardField> fields) =>
      edit(id, FamilyMembersCompanion(dashboardFields: Value(fields)));

  /// Saves [id]'s grade, school and school details. Empty text clears a
  /// value; empty details are stored as none.
  Future<void> setSchool(
    String id, {
    required String grade,
    required String school,
    required SchoolInfo info,
  }) {
    String? text(String v) => v.trim().isEmpty ? null : v.trim();
    return edit(
      id,
      FamilyMembersCompanion(
        grade: Value(text(grade)),
        school: Value(text(school)),
        schoolInfo: Value(info.isEmpty ? null : info),
      ),
    );
  }

  /// Saves a new photo. It is queued to upload on the next sync; the bytes
  /// are kept on this device meanwhile. Up to 5 MB.
  Future<void> setPhoto(
    String id, {
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (bytes.isEmpty) throw ArgumentError('The photo is empty.');
    if (bytes.length > maxPhotoBytes) {
      throw ArgumentError('Photos can be up to 5 MB.');
    }
    await _writer.attachFile(
      _db.familyMembers,
      id,
      field: 'photo',
      fileName: fileName,
      bytes: bytes,
    );
    await _files.keep(collection, id, 'photo', bytes);
  }

  Future<void> clearPhoto(String id) =>
      edit(id, const FamilyMembersCompanion(photo: Value('')));

  /// The photo's bytes (kept here, or downloaded once); null when there is
  /// none or it can't be fetched right now.
  Future<Uint8List?> photoBytes(FamilyMemberRecord member) =>
      member.photo.isEmpty
      ? Future.value()
      : _files.read(collection, member.id, 'photo', member.photo);

  /// Removes a person. Tasks and events that were for them keep their
  /// link, which now shows as no one.
  Future<void> delete(String id) async {
    await _writer.delete(_db.familyMembers, id);
    await _files.forget(collection, id);
  }
}
