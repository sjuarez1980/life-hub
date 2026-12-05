import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';

/// Which shelf the Lists home shows: everyday lists, templates or the
/// archive.
class ListShelfController extends Notifier<ListShelf> {
  @override
  ListShelf build() => ListShelf.lists;

  void show(ListShelf shelf) => state = shelf;
}

final listShelfProvider = NotifierProvider<ListShelfController, ListShelf>(ListShelfController.new);

/// The lists on the shelf being shown, with their item counts.
final listSummariesProvider = StreamProvider.autoDispose<List<ListSummary>>(
  (ref) => ref.watch(listRepositoryProvider).watchSummaries(ref.watch(listShelfProvider)),
);

/// The id of the account's active grocery list, made the first time it is
/// asked for. The dashboard and Recipes add to this list.
final activeGroceryListProvider = FutureProvider<String>(
  (ref) => ref.watch(listRepositoryProvider).activeGroceryList(),
);

final listProvider = StreamProvider.autoDispose.family<ListRecord?, String>(
  (ref, id) => ref.watch(listRepositoryProvider).watchList(id),
);

final listItemsProvider = StreamProvider.autoDispose.family<List<ListItemRecord>, String>(
  (ref, id) => ref.watch(listRepositoryProvider).watchItems(id),
);

/// Lists whose items are shown grouped by category, by id. A list not in
/// here groups when it is a grocery list.
class ListGroupingController extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  void set(String listId, bool grouped) => state = {...state, listId: grouped};
}

final listGroupingProvider = NotifierProvider<ListGroupingController, Map<String, bool>>(
  ListGroupingController.new,
);

/// Whether [list]'s items show grouped by category.
bool isGrouped(Map<String, bool> grouping, ListRecord list) =>
    grouping[list.id] ?? list.listType == ListType.grocery;
