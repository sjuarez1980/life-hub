import 'dart:convert';

import 'package:go_router/go_router.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/shell/sync_status_indicator.dart';
import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/debug/sync_probe_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Debug only: list, add, rename and delete `sync_probe` records, to watch
/// sync work end to end (open it on two devices signed in to one account).
class SyncProbeScreen extends StatefulWidget {
  const SyncProbeScreen({super.key});

  static const title = 'Sync probe';
  static const empty = 'No probe records yet. Add one, then look on another device.';

  @override
  State<SyncProbeScreen> createState() => _SyncProbeScreenState();
}

class _SyncProbeScreenState extends State<SyncProbeScreen> {
  final _newTitle = TextEditingController();
  late SyncProbeRepository _repository;
  late Stream<List<SyncProbeRecord>> _records;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sync = SyncScope.read(context);
    _repository = SyncProbeRepository(sync.database, sync.writer);
    _records = _repository.watchAll();
  }

  @override
  void dispose() {
    _newTitle.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final title = _newTitle.text.trim();
    if (title.isEmpty) return;
    await _repository.add(title);
    _newTitle.clear();
  }

  Future<void> _rename(SyncProbeRecord record) async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(initial: record.title),
    );
    if (title != null && title.trim().isNotEmpty) {
      await _repository.rename(record.id, title);
    }
  }

  Future<void> _attach(SyncProbeRecord record) => _repository.attach(
    record.id,
    'probe.txt',
    utf8.encode('Sync probe file for ${record.title} at ${DateTime.now().toUtc()}'),
  );

  @override
  Widget build(BuildContext context) {
    final sync = SyncScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Material(
      child: SubPage(
        title: SyncProbeScreen.title,
        onBack: () => context.canPop() ? context.pop() : context.go('/settings'),
        children: [
          Row(
            children: [
              const SyncStatusIndicator(),
              const Spacer(),
              TextButton.icon(
                onPressed: () => sync.syncNow(retryFailed: true),
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newTitle,
                  decoration: const InputDecoration(labelText: 'New record title'),
                  maxLength: 200,
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(onPressed: _add, child: const Text('Add')),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          StreamBuilder<List<SyncProbeRecord>>(
            stream: _records,
            builder: (context, snapshot) {
              final records = snapshot.data ?? const [];
              if (records.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text(
                    SyncProbeScreen.empty,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                );
              }
              return Column(
                children: [
                  for (final record in records)
                    _ProbeTile(
                      record: record,
                      onRename: () => _rename(record),
                      onAttach: () => _attach(record),
                      onDelete: () => _repository.delete(record.id),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProbeTile extends StatelessWidget {
  const _ProbeTile({
    required this.record,
    required this.onRename,
    required this.onAttach,
    required this.onDelete,
  });

  final SyncProbeRecord record;
  final VoidCallback onRename;
  final VoidCallback onAttach;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = PlannerColors.of(context).mutedText;
    final error = Theme.of(context).colorScheme.error;
    final state = switch (record.syncState) {
      SyncState.synced => 'synced',
      SyncState.pending => 'waiting to sync',
      SyncState.error => 'refused by the server',
    };
    final file = record.attachment.isEmpty ? '' : ' · file: ${record.attachment}';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(record.title),
      subtitle: Text(
        '${record.id} · $state$file',
        style: TextStyle(color: record.syncState == SyncState.error ? error : muted),
      ),
      onTap: onRename,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Attach a test file',
            onPressed: onAttach,
            icon: const Icon(Icons.attach_file),
          ),
          IconButton(
            tooltip: 'Delete ${record.title}',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Rename'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 200,
      decoration: const InputDecoration(labelText: 'Title'),
      onSubmitted: (value) => Navigator.pop(context, value),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Save'),
      ),
    ],
  );
}
