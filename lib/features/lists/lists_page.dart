import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/lists/list_detail.dart';
import 'package:life_hub/features/lists/list_dialogs.dart';
import 'package:life_hub/features/lists/lists_home.dart';
import 'package:life_hub/features/lists/lists_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Lists page. Expanded windows show the lists and the open list side
/// by side; compact and medium windows show the lists, and a list opens as
/// its own screen (`/lists/<id>`, so the back button returns to the lists).
class ListsPage extends ConsumerWidget {
  const ListsPage({this.listId, super.key});

  static const pickOne = 'Pick a list to see what is on it.';

  /// The route of one list.
  static String pathOf(String id) => '${AppSection.lists.path}/$id';

  /// The list open, from the route.
  final String? listId;

  /// Whether the lists and the open list sit side by side at [windowWidth].
  static bool sideBySide(double windowWidth) => Breakpoints.of(windowWidth) == WindowSize.expanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = Breakpoints.of(width) == WindowSize.compact;
    final pad = compact ? AppSpacing.md : AppSpacing.lg;
    final id = listId;

    void open(String id) => context.go(pathOf(id));
    void backToLists() => context.go(AppSection.lists.path);
    Future<void> newList() async {
      final lists = ref.read(listRepositoryProvider);
      final template = ref.read(listShelfProvider) == ListShelf.templates;
      final templates = template
          ? const <ListSummary>[]
          : await lists.watchSummaries(ListShelf.templates).first;
      if (!context.mounted) return;
      final choice = await showDialog<NewListChoice>(
        context: context,
        builder: (_) =>
            NewListDialog(template: template, templates: [for (final t in templates) t.list]),
      );
      if (choice == null) return;
      final created = await createFromChoice(lists, choice, template: template);
      // A list started from a template is an everyday list: show it there.
      if (!template) ref.read(listShelfProvider.notifier).show(ListShelf.lists);
      if (context.mounted) open(created);
    }

    final home = ListsHome(selectedId: id, onOpen: open, onNew: () => unawaited(newList()));

    if (!sideBySide(width)) {
      if (id != null) {
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, AppSpacing.sm, pad, 0),
          child: _Readable(
            child: ListDetail(
              key: ValueKey(id),
              listId: id,
              onOpen: open,
              onBack: backToLists,
              onGone: backToLists,
            ),
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(section: AppSection.lists),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: home,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(section: AppSection.lists),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: AppSizes.listsHomeWidth, child: home),
                const VerticalDivider(width: AppSpacing.xl),
                Expanded(
                  child: id == null
                      ? const Center(
                          child: EmptyState(icon: Icons.checklist, message: pickOne),
                        )
                      : _Readable(
                          child: ListDetail(
                            key: ValueKey(id),
                            listId: id,
                            onOpen: open,
                            onGone: backToLists,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Keeps a list a comfortable width on wide windows.
class _Readable extends StatelessWidget {
  const _Readable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.listDetailMaxWidth),
      child: child,
    ),
  );
}
