import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/app/widgets/checklist_row.dart';
import 'package:life_hub/app/widgets/cowhide_accent.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/progress_ring.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/app/widgets/section_header.dart';
import 'package:life_hub/app/widgets/stat_card.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:material_ui/material_ui.dart';

/// Debug-only catalog of every design-system widget, in light and dark mode
/// side by side (stacked on narrow screens).
///
/// The text here is placeholder wording for showing the widgets, not user
/// data. Only reachable when `kDebugMode` is true.
class DesignGalleryScreen extends StatelessWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Design gallery (debug only)')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final light = _ThemedPanel(theme: AppTheme.light(), label: 'Light');
          final dark = _ThemedPanel(theme: AppTheme.dark(), label: 'Dark');
          if (Breakpoints.of(constraints.maxWidth) == WindowSize.expanded) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: SingleChildScrollView(child: light)),
                Expanded(child: SingleChildScrollView(child: dark)),
              ],
            );
          }
          return SingleChildScrollView(child: Column(children: [light, dark]));
        },
      ),
    );
  }
}

class _ThemedPanel extends StatelessWidget {
  const _ThemedPanel({required this.theme, required this.label});

  final ThemeData theme;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodyMedium!,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: _GalleryContent(label: label),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryContent extends StatefulWidget {
  const _GalleryContent({required this.label});

  final String label;

  @override
  State<_GalleryContent> createState() => _GalleryContentState();
}

class _GalleryContentState extends State<_GalleryContent> {
  final _checked = <int>{0};

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    const gap = SizedBox(height: AppSpacing.lg);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScriptTitle('${widget.label} mode', level: ScriptTitleLevel.page),
        gap,
        const SectionHeader('Colors'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _Swatch('Primary', scheme.primary, scheme.onPrimary),
            _Swatch('Background', scheme.surface, scheme.onSurface),
            _Swatch('Card', planner.card, scheme.onSurface),
            _Swatch('Blush', planner.blush, planner.onHighlight),
            _Swatch('Sand', planner.sand, planner.onHighlight),
            _Swatch('Menu', planner.menu, planner.onMenu),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            for (final c in PlannerCategory.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CategoryDot(c, size: 12),
                  const SizedBox(width: AppSpacing.xs),
                  Text(c.label),
                ],
              ),
          ],
        ),
        gap,
        const SectionHeader('Typography'),
        const ScriptTitle('Page title', level: ScriptTitleLevel.page),
        const ScriptTitle('Card heading'),
        Text('Headline small', style: textTheme.headlineSmall),
        Text('Title medium', style: textTheme.titleMedium),
        Text('Body large — easy to read text.', style: textTheme.bodyLarge),
        Text('Body medium — the default size.', style: textTheme.bodyMedium),
        Text(
          'Muted caption',
          style: textTheme.bodySmall?.copyWith(color: planner.mutedText),
        ),
        gap,
        const SectionHeader('Stat cards'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            SizedBox(
              width: 160,
              child: StatCard(
                value: '12',
                label: 'Sample count',
                icon: Icons.check_circle_outline,
                onTap: () {},
              ),
            ),
            SizedBox(
              width: 160,
              child: StatCard(
                value: '3',
                label: 'Sand tone',
                icon: Icons.calendar_month_outlined,
                tone: StatCardTone.sand,
                onTap: () {},
              ),
            ),
          ],
        ),
        gap,
        const SectionHeader('Planner card + checklist'),
        PlannerCard(
          title: 'Sample checklist',
          icon: Icons.star_outline,
          action: PlannerCardAction(label: 'View All', onPressed: () {}),
          child: Column(
            children: [
              for (final (i, p) in [
                Priority.high,
                Priority.medium,
                null,
              ].indexed)
                ChecklistRow(
                  label: 'Sample item ${i + 1}',
                  checked: _checked.contains(i),
                  time: i == 1 ? '5:00 PM' : null,
                  priority: p,
                  onChanged: (v) =>
                      setState(() => v ? _checked.add(i) : _checked.remove(i)),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const PlannerCard(
          title: 'Blush card',
          icon: Icons.people_outline,
          tone: PlannerCardTone.blush,
          child: Text('Highlight tone for special cards.'),
        ),
        gap,
        const SectionHeader('Progress rings'),
        const Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.md,
          children: [
            ProgressRing(value: 0.72, caption: 'Sample', detail: '(72/100)'),
            ProgressRing(value: 1, caption: 'Complete'),
            ProgressRing(value: null, caption: 'No data'),
          ],
        ),
        gap,
        const SectionHeader('Empty state'),
        PlannerCard(
          title: 'Grocery List',
          icon: Icons.shopping_cart_outlined,
          child: EmptyState(
            icon: Icons.shopping_basket_outlined,
            message: 'Your grocery list is empty.',
            actionLabel: 'Add item',
            onAction: () {},
          ),
        ),
        gap,
        SectionHeader(
          'Section header with action',
          trailing: TextButton(onPressed: () {}, child: const Text('Edit')),
        ),
        gap,
        const SectionHeader('Cowhide accent'),
        const Row(
          children: [
            CowhideAccent(),
            SizedBox(width: AppSpacing.md),
            CowhideAccent(width: 64, height: 64, seed: 3),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color, this.onColor);

  final String name;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 56,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Text(
        name,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: onColor),
      ),
    );
  }
}
