import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
    files: ref.watch(fileStoreProvider),
  ),
);

final listRepositoryProvider = Provider<ListRepository>(
  (ref) => ListRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
  ),
);

/// Lists that aren't archived (for choosing where a list item goes).
final listsProvider = StreamProvider.autoDispose<List<ListRecord>>(
  (ref) => ref.watch(listRepositoryProvider).watchLists(),
);
