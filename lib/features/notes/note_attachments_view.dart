import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/notes_list.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:material_ui/material_ui.dart';

/// A note's photos and files, with buttons to attach more. Photos show as
/// thumbnails (tap for the full picture); other files show their name and
/// size.
class NoteAttachmentsView extends ConsumerWidget {
  const NoteAttachmentsView({required this.noteId, super.key});

  static const title = 'Attachments';
  static const attachPhoto = 'Attach photo';
  static const attachFile = 'Attach file';
  static const none = 'No photos or files yet.';
  static const tooLarge = 'That file is too large. Files can be up to 20 MB.';
  static const notHere =
      'Not on this device yet. It downloads when you are online.';
  static const removeTitle = 'Remove this attachment?';

  /// "Attached receipt.jpg."
  static String attached(String name) => 'Attached $name.';

  /// "Remove receipt.jpg".
  static String remove(String name) => 'Remove $name';

  final String noteId;

  Future<void> _attach(
    BuildContext context,
    WidgetRef ref, {
    required bool image,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    void say(String text) => messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    final picked = await ref.read(noteFilePickerProvider)(image: image);
    if (picked == null) return;
    if (picked.bytes.length > NoteRepository.maxAttachmentBytes) {
      say(tooLarge);
      return;
    }
    await ref
        .read(noteRepositoryProvider)
        .attach(
          noteId,
          name: picked.name,
          bytes: picked.bytes,
          mimeType: picked.mimeType,
        );
    say(attached(picked.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final attachments =
        ref.watch(noteAttachmentsProvider(noteId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            IconButton(
              tooltip: attachPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: () => _attach(context, ref, image: true),
            ),
            IconButton(
              tooltip: attachFile,
              icon: const Icon(Icons.attach_file),
              onPressed: () => _attach(context, ref, image: false),
            ),
          ],
        ),
        if (attachments.isEmpty)
          Text(
            none,
            style: theme.textTheme.bodySmall?.copyWith(
              color: planner.mutedText,
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final a in attachments) _AttachmentTile(attachment: a),
            ],
          ),
      ],
    );
  }
}

class _AttachmentTile extends ConsumerWidget {
  const _AttachmentTile({required this.attachment});

  final NoteAttachmentRecord attachment;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final yes =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(NoteAttachmentsView.removeTitle),
            content: Text(attachment.name),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Remove'),
              ),
            ],
          ),
        ) ??
        false;
    if (yes) {
      await ref.read(noteRepositoryProvider).removeAttachment(attachment.id);
    }
  }

  void _showPhoto(BuildContext context, Uint8List bytes) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: InteractiveViewer(
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(attachment.name, overflow: TextOverflow.ellipsis),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final image = NoteRepository.isImage(attachment);
    final bytes = image ? ref.watch(attachmentBytesProvider(attachment)) : null;
    final data = bytes?.value;
    final Widget preview;
    if (image && data != null) {
      preview = Image.memory(
        data,
        fit: BoxFit.cover,
        semanticLabel: attachment.name,
        // A damaged file shows as a plain file instead.
        errorBuilder: (_, _, _) => Icon(
          Icons.broken_image_outlined,
          size: AppSizes.iconLg,
          color: planner.mutedText,
        ),
      );
    } else if (image && bytes!.isLoading) {
      preview = const Center(child: CircularProgressIndicator());
    } else {
      preview = Icon(
        image
            ? Icons.cloud_download_outlined
            : Icons.insert_drive_file_outlined,
        size: AppSizes.iconLg,
        color: planner.mutedText,
      );
    }
    return SizedBox(
      width: AppSizes.attachmentTile,
      child: Card(
        key: ValueKey('attachment-${attachment.id}'),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: data != null
              ? () => _showPhoto(context, data)
              : image
              ? () => ScaffoldMessenger.maybeOf(context)
                  ?..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text(NoteAttachmentsView.notHere)),
                  )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: AppSizes.attachmentPreview, child: preview),
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attachment.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium,
                          ),
                          Text(
                            formatBytes(attachment.size),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: planner.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: NoteAttachmentsView.remove(attachment.name),
                      icon: const Icon(Icons.close, size: AppSizes.iconSm),
                      onPressed: () => _remove(context, ref),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
