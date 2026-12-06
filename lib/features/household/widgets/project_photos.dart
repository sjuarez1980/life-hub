import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The before and after photos to compare: the first Before and the last
/// After, or null when either is missing.
(ProjectPhotoRecord, ProjectPhotoRecord)? comparePair(List<ProjectPhotoRecord> photos) {
  final before = photos.where((p) => p.label == PhotoLabel.before).firstOrNull;
  final after = photos.where((p) => p.label == PhotoLabel.after).lastOrNull;
  return before == null || after == null ? null : (before, after);
}

/// A project's photos with their labels; Add photo asks Before, After or
/// Photo; Compare shows a before and after with a slider.
class ProjectPhotosCard extends ConsumerWidget {
  const ProjectPhotosCard({required this.projectId, super.key});

  final String projectId;

  static const title = 'Photos';
  static const addLabel = 'Add photo';
  static const compareLabel = 'Compare before and after';
  static const empty = 'Add before and after photos to see how far the project has come.';
  static const tooBig = 'Photos can be up to 20 MB.';

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final picked = await ref.read(noteFilePickerProvider)(image: true);
    if (picked == null || !context.mounted) return;
    if (picked.bytes.length > 20 * 1024 * 1024) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text(tooBig)));
      return;
    }
    final label = await askPhotoLabel(context);
    if (label == null) return;
    await ref
        .read(homeProjectRepositoryProvider)
        .addPhoto(
          projectId,
          name: picked.name,
          bytes: picked.bytes,
          label: label,
          mimeType: picked.mimeType ?? NoteRepository.mimeTypeFor(picked.name),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos =
        ref.watch(projectPhotosProvider(projectId)).value ?? const <ProjectPhotoRecord>[];
    final pair = comparePair(photos);
    return PlannerCard(
      title: title,
      icon: Icons.photo_library_outlined,
      action: PlannerCardAction(label: addLabel, onPressed: () => unawaited(_add(context, ref))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photos.isEmpty) const Text(empty),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [for (final p in photos) PhotoTile(photo: p)],
          ),
          if (pair != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(
                  showDialog<void>(
                    context: context,
                    builder: (_) => CompareDialog(before: pair.$1, after: pair.$2),
                  ),
                ),
                icon: const Icon(Icons.compare),
                label: const Text(compareLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Asks what a new photo shows.
Future<PhotoLabel?> askPhotoLabel(BuildContext context) => showDialog<PhotoLabel>(
  context: context,
  builder: (context) => SimpleDialog(
    title: const Text('What does it show?'),
    children: [
      for (final l in PhotoLabel.values)
        SimpleDialogOption(onPressed: () => Navigator.of(context).pop(l), child: Text(l.label)),
    ],
  ),
);

/// A photo's image from its bytes, or a placeholder while it loads or
/// can't be fetched.
class ProjectPhotoImage extends ConsumerWidget {
  const ProjectPhotoImage({required this.photo, this.fit = BoxFit.cover, super.key});

  final ProjectPhotoRecord photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(projectPhotoBytesProvider(photo.id));
    return switch (bytes) {
      AsyncData(value: final Uint8List b) => Image.memory(
        b,
        fit: fit,
        gaplessPlayback: true,
        semanticLabel: '${photo.label.label} photo',
        errorBuilder: (_, _, _) => const _Missing(),
      ),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      _ => const _Missing(),
    };
  }
}

class _Missing extends StatelessWidget {
  const _Missing();

  @override
  Widget build(BuildContext context) => Center(
    child: Icon(
      Icons.image_not_supported_outlined,
      color: PlannerColors.of(context).mutedText,
      semanticLabel: 'Photo not available offline',
    ),
  );
}

/// One photo with its label; tap to view, relabel or delete.
class PhotoTile extends StatelessWidget {
  const PhotoTile({required this.photo, super.key});

  final ProjectPhotoRecord photo;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSizes.projectPhotoTile,
    child: Material(
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: InkWell(
        onTap: () => unawaited(
          showDialog<void>(
            context: context,
            builder: (_) => PhotoDialog(photo: photo),
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ProjectPhotoImage(photo: photo),
            Positioned(
              left: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: Chip(
                label: Text(photo.label.label),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One photo large, with its label to change and Delete.
class PhotoDialog extends ConsumerWidget {
  const PhotoDialog({required this.photo, super.key});

  final ProjectPhotoRecord photo;

  static const deleteTitle = 'Delete this photo?';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(homeProjectRepositoryProvider);
    return AlertDialog(
      content: SizedBox(
        width: AppSizes.dialogMaxWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: AppSizes.compareHeight,
              child: ProjectPhotoImage(photo: photo, fit: BoxFit.contain),
            ),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<PhotoLabel>(
              showSelectedIcon: false,
              segments: [
                for (final l in PhotoLabel.values) ButtonSegment(value: l, label: Text(l.label)),
              ],
              selected: {photo.label},
              onSelectionChanged: (s) async {
                await repo.setPhotoLabel(photo.id, s.first);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final yes = await confirmDelete(
              context,
              title: deleteTitle,
              message: 'It is removed on every device.',
            );
            if (!yes) return;
            await repo.removePhoto(photo.id);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text(EditorFrame.deleteLabel),
        ),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

/// A before and after photo in one frame with a slider between them.
class CompareDialog extends StatelessWidget {
  const CompareDialog({required this.before, required this.after, super.key});

  final ProjectPhotoRecord before;
  final ProjectPhotoRecord after;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(ProjectPhotosCard.compareLabel),
    content: SizedBox(
      width: AppSizes.dialogMaxWidth,
      child: BeforeAfterSlider(
        before: ProjectPhotoImage(photo: before),
        after: ProjectPhotoImage(photo: after),
      ),
    ),
    actions: [
      FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
    ],
  );
}

/// [before] on the left of a dividing line and [after] on the right, in
/// the same frame. Drag across the frame, or use the slider below, to move
/// the line.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    required this.before,
    required this.after,
    this.initial = 0.5,
    super.key,
  });

  final Widget before;
  final Widget after;

  /// Where the line starts, from 0 (all after) to 1 (all before).
  final double initial;

  static const sliderLabel = 'Before and after divider';

  @override
  State<BeforeAfterSlider> createState() => BeforeAfterSliderState();
}

class BeforeAfterSliderState extends State<BeforeAfterSlider> {
  late double _split = widget.initial.clamp(0, 1);

  /// How much of the frame shows [BeforeAfterSlider.before].
  double get split => _split;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    Widget tag(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: planner.card,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(text, style: textTheme.labelMedium),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSizes.compareHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              void moveTo(double x) => setState(() => _split = (x / width).clamp(0.0, 1.0));
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (d) => moveTo(d.localPosition.dx),
                onTapDown: (d) => moveTo(d.localPosition.dx),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      widget.after,
                      ClipRect(clipper: _LeftPart(_split), child: widget.before),
                      Positioned(
                        left: (width * _split - AppSpacing.xs / 2).clamp(0.0, width),
                        top: 0,
                        bottom: 0,
                        child: Container(width: AppSpacing.xs, color: planner.card),
                      ),
                      Positioned(left: AppSpacing.sm, top: AppSpacing.sm, child: tag('Before')),
                      Positioned(right: AppSpacing.sm, top: AppSpacing.sm, child: tag('After')),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Slider(
          value: _split,
          semanticFormatterCallback: (v) => '${(v * 100).round()}% before',
          label: BeforeAfterSlider.sliderLabel,
          onChanged: (v) => setState(() => _split = v),
        ),
      ],
    );
  }
}

/// The left [fraction] of a box.
class _LeftPart extends CustomClipper<Rect> {
  const _LeftPart(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftPart old) => old.fraction != fraction;
}
