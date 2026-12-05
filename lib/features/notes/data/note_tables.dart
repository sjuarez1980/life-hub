import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// What a note can be linked to.
enum NoteLinkType {
  task,
  event,
  project,
  recipe;

  /// The type for a server value, or null when unknown.
  static NoteLinkType? fromName(Object? name) {
    for (final t in values) {
      if (t.name == name) return t;
    }
    return null;
  }
}

/// A link from a note to a record stored in its own collection (the note
/// holds only the id; the record is never copied).
class NoteLink {
  const NoteLink(this.type, this.id);

  /// Reads one entry of the server's JSON list; null when it isn't a link.
  static NoteLink? fromJson(Object? json) {
    if (json is! Map) return null;
    final type = NoteLinkType.fromName(json['type']);
    final id = json['id'];
    if (type == null || id is! String || id.isEmpty) return null;
    return NoteLink(type, id);
  }

  final NoteLinkType type;
  final String id;

  Map<String, Object?> toJson() => {'type': type.name, 'id': id};

  @override
  bool operator ==(Object other) =>
      other is NoteLink && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);

  @override
  String toString() => 'NoteLink(${type.name}, $id)';
}

/// A note's links as a JSON array of {"type", "id"} objects.
class NoteLinkListConverter extends TypeConverter<List<NoteLink>, String> {
  const NoteLinkListConverter();

  @override
  List<NoteLink> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb.isEmpty ? '[]' : fromDb);
    if (decoded is! List) return const [];
    return [for (final l in decoded) ?NoteLink.fromJson(l)];
  }

  @override
  String toSql(List<NoteLink> value) =>
      jsonEncode([for (final l in value) l.toJson()]);
}

/// Notes (the server's `notes` collection). [content] is markdown text.
@DataClassName('NoteRecord')
class Notes extends Table with OwnedRecord {
  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get content => text().nullable()();

  /// A category id.
  TextColumn get category => text().nullable()();

  /// Tag ids, as a JSON array.
  TextColumn get tags =>
      text().map(const IdListConverter()).withDefault(const Constant('[]'))();

  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Linked tasks, events, projects and recipes, as a JSON array.
  TextColumn get links => text()
      .map(const NoteLinkListConverter())
      .withDefault(const Constant('[]'))();
}

/// A photo or file attached to a note (the server's `note_attachments`
/// collection). The file itself is protected on the server; on this device
/// its bytes live in [FileCache].
@DataClassName('NoteAttachmentRecord')
class NoteAttachments extends Table with OwnedRecord {
  /// The note's id.
  TextColumn get noteId => text()();

  /// The file's name as picked, such as "receipt.jpg".
  TextColumn get name => text()();
  TextColumn get mimeType => text().nullable()();

  /// Bytes.
  IntColumn get size => integer().nullable()();

  /// The server's file name ('' until uploaded, then set by the server).
  TextColumn get file => text().withDefault(const Constant(''))();
}

/// Bytes of files this device has seen (attached here or downloaded once),
/// so attachments show offline. Local only: never synced, cleared with
/// the rest of the data on sign-out.
@DataClassName('CachedFile')
class FileCache extends Table {
  TextColumn get collection => text()();
  TextColumn get recordId => text()();
  TextColumn get field => text()();
  BlobColumn get bytes => blob()();

  @override
  Set<Column<Object>> get primaryKey => {collection, recordId, field};
}
