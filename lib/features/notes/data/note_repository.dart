import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// How the notes list is ordered (pinned notes always come first).
enum NoteSort {
  /// Most recently changed first.
  updated('Last updated'),

  /// By category name (notes without one last), then most recent.
  category('Category');

  const NoteSort(this.label);

  final String label;
}

/// Reads and changes notes and their attachments. Reads come only from
/// the local database; changes go through [LocalWriter], so they sync.
class NoteRepository {
  NoteRepository(this._db, this._writer, {FileStore? files})
    : _files = files ?? FileStore(_db, (_, _, _) async => null);

  final AppDatabase _db;
  final LocalWriter _writer;
  final FileStore _files;

  /// The title a note gets when it is left blank.
  static const untitled = 'Untitled note';

  /// The largest file that can be attached (the server's limit).
  static const maxAttachmentBytes = 20 * 1024 * 1024;

  static const _attachments = 'note_attachments';
  static const _fileField = 'file';

  Future<NoteRecord?> find(String id) => (_db.select(
    _db.notes,
  )..where((n) => n.id.equals(id) & n.deleted.equals(false))).getSingleOrNull();

  Stream<NoteRecord?> watchNote(String id) =>
      (_db.select(_db.notes)
            ..where((n) => n.id.equals(id) & n.deleted.equals(false)))
          .watchSingleOrNull();

  /// Notes that aren't archived: pinned first, then newest.
  Stream<List<NoteRecord>> watchAll() => watchNotes();

  /// The notes list: [archived] notes or the others, matching every word of
  /// [search] in the title or text (any case), pinned first, then by [sort].
  Stream<List<NoteRecord>> watchNotes({
    String search = '',
    NoteSort sort = NoteSort.updated,
    bool archived = false,
  }) {
    final n = _db.notes;
    final c = _db.categories;
    final query = _db.select(n).join([
      leftOuterJoin(c, c.id.equalsExp(n.category) & c.deleted.equals(false)),
    ]);
    Expression<bool> where =
        n.deleted.equals(false) & n.archived.equals(archived);
    for (final word in searchWords(search)) {
      final pattern = '%${_escapeLike(word)}%';
      where =
          where &
          (n.title.like(pattern, escapeChar: r'\') |
              n.content.like(pattern, escapeChar: r'\'));
    }
    query
      ..where(where)
      ..orderBy([
        OrderingTerm.desc(n.pinned),
        if (sort == NoteSort.category) ...[
          OrderingTerm(expression: c.name.isNull()),
          OrderingTerm.asc(c.name.lower()),
        ],
        OrderingTerm.desc(n.clientUpdated),
        OrderingTerm.asc(n.id),
      ]);
    return query.watch().map((rows) => [for (final r in rows) r.readTable(n)]);
  }

  /// The words of a search, lower case, blanks dropped.
  static List<String> searchWords(String search) => [
    for (final w in search.toLowerCase().split(RegExp(r'\s+')))
      if (w.isNotEmpty) w,
  ];

  static String _escapeLike(String word) =>
      word.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');

  /// Adds a note and returns its id. Only the title is required.
  Future<String> add(NotesCompanion note) {
    final title = note.title;
    if (!title.present || title.value.trim().isEmpty) {
      throw ArgumentError('A note needs a title.');
    }
    return _writer.insert(
      _db.notes,
      note.copyWith(title: Value(title.value.trim())),
    );
  }

  /// A new, empty note (titled [untitled]) for the editor to fill in.
  Future<String> create({String? category}) => add(
    NotesCompanion(title: const Value(untitled), category: Value(category)),
  );

  Future<void> edit(String id, NotesCompanion changes) =>
      _writer.update(_db.notes, id, changes);

  /// Saves what the editor holds. A blank title becomes [untitled]; blank
  /// text is stored as none. Nothing is written when nothing changed.
  Future<void> saveText(
    String id, {
    required String title,
    required String content,
  }) async {
    final note = await find(id);
    if (note == null) return;
    final t = title.trim().isEmpty ? untitled : title.trim();
    final body = content.trim().isEmpty ? null : content;
    if (t == note.title && body == note.content) return;
    await edit(id, NotesCompanion(title: Value(t), content: Value(body)));
  }

  Future<void> setPinned(String id, bool pinned) =>
      edit(id, NotesCompanion(pinned: Value(pinned)));

  /// Archives a note (or brings it back). Archived notes leave the main
  /// list and keep everything else.
  Future<void> setArchived(String id, bool archived) =>
      edit(id, NotesCompanion(archived: Value(archived)));

  Future<void> setCategory(String id, String? category) =>
      edit(id, NotesCompanion(category: Value(category)));

  Future<void> setTags(String id, List<String> tags) =>
      edit(id, NotesCompanion(tags: Value(tags)));

  /// Links the note to a record (once).
  Future<void> addLink(String id, NoteLink link) async {
    final note = await find(id);
    if (note == null || note.links.contains(link)) return;
    await edit(id, NotesCompanion(links: Value([...note.links, link])));
  }

  Future<void> removeLink(String id, NoteLink link) async {
    final note = await find(id);
    if (note == null || !note.links.contains(link)) return;
    await edit(
      id,
      NotesCompanion(
        links: Value([
          for (final l in note.links)
            if (l != link) l,
        ]),
      ),
    );
  }

  /// Deletes a note and its attachments.
  Future<void> delete(String id) => _writer.transaction(() async {
    final attachments = await (_db.select(
      _db.noteAttachments,
    )..where((a) => a.noteId.equals(id) & a.deleted.equals(false))).get();
    for (final a in attachments) {
      await removeAttachment(a.id);
    }
    await _writer.delete(_db.notes, id);
  });

  // Attachments

  /// A note's attachments, oldest first.
  Stream<List<NoteAttachmentRecord>> watchAttachments(String noteId) =>
      (_db.select(_db.noteAttachments)
            ..where((a) => a.noteId.equals(noteId) & a.deleted.equals(false))
            ..orderBy([
              (a) => OrderingTerm.asc(a.clientUpdated),
              (a) => OrderingTerm.asc(a.id),
            ]))
          .watch();

  /// Attaches a photo or file to a note. It is kept on this device at once
  /// and uploads (as a protected file) when the device syncs.
  Future<String> attach(
    String noteId, {
    required String name,
    required Uint8List bytes,
    String? mimeType,
  }) async {
    if (bytes.isEmpty) throw ArgumentError('The file is empty.');
    if (bytes.length > maxAttachmentBytes) {
      throw ArgumentError('Files can be up to 20 MB.');
    }
    final clean = name.trim().isEmpty ? 'file' : name.trim();
    return _writer.transaction(() async {
      final id = await _writer.insert(
        _db.noteAttachments,
        NoteAttachmentsCompanion(
          noteId: Value(noteId),
          name: Value(clean.length > 255 ? clean.substring(0, 255) : clean),
          mimeType: Value(mimeType ?? mimeTypeFor(clean)),
          size: Value(bytes.length),
        ),
      );
      await _writer.attachFile(
        _db.noteAttachments,
        id,
        field: _fileField,
        fileName: clean,
        bytes: bytes,
      );
      await _files.keep(_attachments, id, _fileField, bytes);
      return id;
    });
  }

  Future<void> removeAttachment(String id) async {
    await _writer.delete(_db.noteAttachments, id);
    await _files.forget(_attachments, id);
  }

  /// The attachment's bytes (kept here, or downloaded once); null when
  /// they can't be fetched right now.
  Future<Uint8List?> attachmentBytes(NoteAttachmentRecord a) =>
      _files.read(_attachments, a.id, _fileField, a.file);

  /// A MIME type from a file name's extension, for common types.
  static String? mimeTypeFor(String name) {
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      'pdf' => 'application/pdf',
      'txt' => 'text/plain',
      'doc' => 'application/msword',
      'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      _ => null,
    };
  }

  /// Images that can be shown in the app.
  static bool isImage(NoteAttachmentRecord a) => const {
    'image/jpeg',
    'image/png',
    'image/gif',
    'image/webp',
  }.contains(a.mimeType);
}
