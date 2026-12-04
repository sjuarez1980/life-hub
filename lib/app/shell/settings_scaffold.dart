import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

/// A page inside the shell with a back button, a script title and a
/// readable-width body (used for Settings sub-pages).
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    required this.title,
    required this.onBack,
    required this.children,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final compact =
        Breakpoints.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
    final side = compact ? AppSpacing.md : AppSpacing.lg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(side - AppSpacing.sm, AppSpacing.md, side, AppSpacing.sm),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: ScriptTitle(title, level: ScriptTitleLevel.page)),
            ],
          ),
        ),
        Expanded(child: ReadableColumn(children: children)),
      ],
    );
  }
}

/// A scrolling column, centered at a readable width.
class ReadableColumn extends StatelessWidget {
  const ReadableColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readableWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}
