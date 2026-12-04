import 'package:life_hub/app/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

enum ScriptTitleLevel { page, card }

/// A heading in the script display font. Use only for page titles and card
/// headings; everything else uses the Nunito text theme.
///
/// Scales with the system font-size setting like any other text.
class ScriptTitle extends StatelessWidget {
  const ScriptTitle(
    this.text, {
    super.key,
    this.level = ScriptTitleLevel.card,
    this.color,
    this.textAlign,
    this.maxLines = 2,
  });

  final String text;
  final ScriptTitleLevel level;

  /// Overrides the theme text color, e.g. on a highlight surface.
  final Color? color;
  final TextAlign? textAlign;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final styles = ScriptTextStyles.of(context);
    final base = switch (level) {
      ScriptTitleLevel.page => styles.pageTitle,
      ScriptTitleLevel.card => styles.cardTitle,
    };
    return Semantics(
      header: true,
      child: Text(
        text,
        style: color == null ? base : base.copyWith(color: color),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
