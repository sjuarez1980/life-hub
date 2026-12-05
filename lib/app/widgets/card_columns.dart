import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Cards in two columns when there is room for two of [minColumnWidth],
/// otherwise one. Cards alternate between the columns in order.
class CardColumns extends StatelessWidget {
  const CardColumns({
    required this.children,
    this.minColumnWidth = AppSizes.agendaPanelWidth,
    super.key,
  });

  final List<Widget> children;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      Widget stack(List<Widget> cards) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in cards) ...[c, const SizedBox(height: AppSpacing.sm)],
        ],
      );
      if (constraints.maxWidth < minColumnWidth * 2) return stack(children);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: stack([
              for (var i = 0; i < children.length; i += 2) children[i],
            ]),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: stack([
              for (var i = 1; i < children.length; i += 2) children[i],
            ]),
          ),
        ],
      );
    },
  );
}
