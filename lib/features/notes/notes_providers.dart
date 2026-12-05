import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// What the notes list shows: a search, an order, and archived notes or
/// the others.
@immutable
class NotesView {
  const NotesView({
    this.search = '',
    this.sort = NoteSort.updated,
    this.archived = false,
  });

  final String search;
  final NoteSort sort;
  final bool archived;

  NotesView copyWith({String? search, NoteSort? sort, bool? archived}) =>
      NotesView(
        search: search ?? this.search,
        sort: sort ?? this.sort,
        archived: archived ?? this.archived,
      );

  @override
  bool operator ==(Object other) =>
      other is NotesView &&
      other.search == search &&
      other.sort == sort &&
      other.archived == archived;

  @override
  int get hashCode => Object.hash(search, sort, archived);
}

class NotesViewController extends Notifier<NotesView> {
  @override
  NotesView build() => const NotesView();

  void search(String text) => state = state.copyWith(search: text);
  void sortBy(NoteSort sort) => state = state.copyWith(sort: sort);
  void showArchived(bool archived) =>
      state = state.copyWith(archived: archived);
}

final notesViewProvider = NotifierProvider<NotesViewController, NotesView>(
  NotesViewController.new,
);

/// The notes list for the current [NotesView].
final notesListProvider = StreamProvider.autoDispose<List<NoteRecord>>((ref) {
  final view = ref.watch(notesViewProvider);
  return ref
      .watch(noteRepositoryProvider)
      .watchNotes(
        search: view.search,
        sort: view.sort,
        archived: view.archived,
      );
});

/// One note (null once deleted).
final noteProvider = StreamProvider.autoDispose.family<NoteRecord?, String>(
  (ref, id) => ref.watch(noteRepositoryProvider).watchNote(id),
);

final noteAttachmentsProvider = StreamProvider.autoDispose
    .family<List<NoteAttachmentRecord>, String>(
      (ref, noteId) =>
          ref.watch(noteRepositoryProvider).watchAttachments(noteId),
    );

/// An attachment's bytes (kept here or downloaded once); null when they
/// can't be fetched right now.
final attachmentBytesProvider = FutureProvider.autoDispose
    .family<Uint8List?, NoteAttachmentRecord>(
      (ref, a) => ref.watch(noteRepositoryProvider).attachmentBytes(a),
    );

/// What a link points at, for its chip: the record's title, or null when
/// the record is gone (or its section isn't built yet).
final noteLinkTitleProvider = FutureProvider.autoDispose
    .family<String?, NoteLink>((ref, link) async {
      switch (link.type) {
        case NoteLinkType.task:
          // Watched, so a renamed task shows its new title.
          ref.watch(allTasksProvider);
          return (await ref.watch(taskRepositoryProvider).find(link.id))?.title;
        case NoteLinkType.event:
          return (await ref.watch(eventRepositoryProvider).find(link.id))
              ?.title;
        case NoteLinkType.project:
        case NoteLinkType.recipe:
          return null;
      }
    });

/// A picked photo or file.
typedef PickedFile = ({String name, Uint8List bytes, String? mimeType});

/// Opens the system picker for a photo ([image]) or any file. Null when
/// nothing was picked. Tests replace it.
typedef NoteFilePicker = Future<PickedFile?> Function({required bool image});

final noteFilePickerProvider = Provider<NoteFilePicker>(
  (ref) => _pickWithSystem,
);

Future<PickedFile?> _pickWithSystem({required bool image}) async {
  final file = await FilePicker.pickFile(
    type: image ? FileType.image : FileType.any,
  );
  if (file == null) return null;
  return (
    name: file.name,
    bytes: await file.readAsBytes(),
    mimeType: file.xFile.mimeType ?? NoteRepository.mimeTypeFor(file.name),
  );
}
