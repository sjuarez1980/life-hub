import 'package:life_hub/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Sunset desert scene (sky, sun, mountains, cacti), painted in code.
/// Decoration only; hidden from screen readers.
class DesertArtwork extends StatelessWidget {
  const DesertArtwork({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: DesertPainter()),
      ),
    );
  }
}

class DesertPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky: dark at the top fading into a warm glow at the horizon.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [DesertPalette.skyTop, DesertPalette.skyGlow],
        ).createShader(Offset.zero & size),
    );

    canvas.drawCircle(
      Offset(w * 0.62, h * 0.62),
      h * 0.16,
      Paint()..color = DesertPalette.sun,
    );

    _mountains(canvas, size, DesertPalette.farMountain, [
      (0, 0.62),
      (0.18, 0.45),
      (0.35, 0.58),
      (0.55, 0.40),
      (0.75, 0.55),
      (0.9, 0.46),
      (1, 0.52),
    ]);
    _mountains(canvas, size, DesertPalette.nearMountain, [
      (0, 0.75),
      (0.2, 0.62),
      (0.4, 0.72),
      (0.6, 0.64),
      (0.82, 0.74),
      (1, 0.66),
    ]);

    // Ground.
    final ground = Paint()..color = DesertPalette.silhouette;
    canvas.drawRect(Rect.fromLTRB(0, h * 0.86, w, h), ground);

    _cactus(canvas, Offset(w * 0.2, h * 0.88), h * 0.42, ground);
    _cactus(canvas, Offset(w * 0.8, h * 0.88), h * 0.28, ground);
  }

  void _mountains(
    Canvas canvas,
    Size size,
    Color color,
    List<(double, double)> peaks,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (final (x, y) in peaks) {
      path.lineTo(x * size.width, y * size.height);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// A saguaro: trunk with two raised arms, rounded ends.
  void _cactus(Canvas canvas, Offset base, double height, Paint paint) {
    final t = height * 0.16; // trunk thickness
    final r = Radius.circular(t / 2);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(base.dx - t / 2, base.dy - height, t, height),
          r,
        ),
        paint,
      )
      // Left arm.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(base.dx - t * 1.8, base.dy - height * 0.55, t * 1.4, t),
          r,
        ),
        paint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            base.dx - t * 1.8,
            base.dy - height * 0.8,
            t * 0.8,
            height * 0.3,
          ),
          r,
        ),
        paint,
      )
      // Right arm.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(base.dx + t * 0.4, base.dy - height * 0.4, t * 1.4, t),
          r,
        ),
        paint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            base.dx + t,
            base.dy - height * 0.65,
            t * 0.8,
            height * 0.3,
          ),
          r,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(DesertPainter oldDelegate) => false;
}
