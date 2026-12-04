import 'dart:math' as math;

import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A circular progress meter with a center label and a caption below,
/// e.g. "72%" / "Workouts (3/4)".
///
/// When [value] is null (nothing recorded yet) only the empty track and a
/// dash are shown — never invented progress.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.caption,
    this.centerLabel,
    this.detail,
    this.color,
    this.size = AppSizes.progressRing,
  });

  /// Progress from 0 to 1, or null when there is no data.
  final double? value;

  /// Text inside the ring. Defaults to the percentage.
  final String? centerLabel;

  /// Name of the metric, shown under the ring.
  final String caption;

  /// Optional second line, e.g. "(3/4)".
  final String? detail;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    final value = this.value?.clamp(0.0, 1.0);
    final percent = value == null ? null : '${(value * 100).round()}%';
    final center = value == null ? '—' : (centerLabel ?? percent!);
    final detail = this.detail;

    return Semantics(
      label: caption,
      value: value == null ? 'No data yet' : (centerLabel ?? percent),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _RingPainter(
                value: value ?? 0,
                track: scheme.outlineVariant,
                fill: color ?? scheme.primary,
                stroke: AppSizes.progressStroke,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.progressStroke),
                  child: FittedBox(
                    child: Text(
                      center,
                      style: textTheme.titleMedium?.withWeight(FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(caption, style: textTheme.labelLarge),
          if (detail != null)
            Text(
              detail,
              style: textTheme.labelSmall?.copyWith(color: planner.mutedText),
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.track,
    required this.fill,
    required this.stroke,
  });

  final double value;
  final Color track;
  final Color fill;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * value,
        false,
        base..color = fill,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.track != track ||
      old.fill != fill ||
      old.stroke != stroke;
}
