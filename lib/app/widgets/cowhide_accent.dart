import 'dart:math' as math;

import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Decorative cowhide-print patch, painted in code. The pattern is fixed by
/// [seed], so it looks the same on every build. Hidden from screen readers.
class CowhideAccent extends StatelessWidget {
  const CowhideAccent({
    super.key,
    this.width = 120,
    this.height = 80,
    this.seed = 7,
    this.borderRadius = AppRadii.card,
  });

  final double width;
  final double height;
  final int seed;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: CowhidePainter(
              base: planner.cowhideBase,
              spot: planner.cowhideSpot,
              seed: seed,
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints irregular dark spots on a light base.
class CowhidePainter extends CustomPainter {
  CowhidePainter({required this.base, required this.spot, required this.seed});

  final Color base;
  final Color spot;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final random = math.Random(seed);
    final paint = Paint()..color = spot;
    final unit = math.min(size.width, size.height);
    final spots = 3 + (size.width * size.height / (unit * unit)).round();

    for (var i = 0; i < spots; i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final radius = unit * (0.15 + random.nextDouble() * 0.2);
      canvas.drawPath(_blob(center, radius, random), paint);
    }
  }

  /// A closed organic shape made of smooth curves around [center].
  Path _blob(Offset center, double radius, math.Random random) {
    const points = 7;
    final vertices = List.generate(points, (i) {
      final angle = 2 * math.pi * i / points;
      final r = radius * (0.6 + random.nextDouble() * 0.6);
      return center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    });
    Offset mid(Offset a, Offset b) => Offset.lerp(a, b, 0.5)!;
    final path = Path();
    final start = mid(vertices.last, vertices.first);
    path.moveTo(start.dx, start.dy);
    for (var i = 0; i < points; i++) {
      final control = vertices[i];
      final end = mid(control, vertices[(i + 1) % points]);
      path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(CowhidePainter old) =>
      old.base != base || old.spot != spot || old.seed != seed;
}
