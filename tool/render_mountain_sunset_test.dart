// Paints the Dashboard header artwork and saves it as a bundled image:
//   flutter test tool/render_mountain_sunset_test.dart
// Writes assets/images/mountain_sunset.png (and @2x). Run it again only to
// change the picture; the app uses the saved files.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _width = 1200.0;
const _height = 300.0;

// The picture's own colors (an image, like a photo; not app theme colors).
const _skyTop = Color(0xFF4A2C4F);
const _skyMid = Color(0xFFC86B8B);
const _skyLow = Color(0xFFF2A48F);
const _horizon = Color(0xFFFBD3A6);
const _sun = Color(0xFFFFE6B8);
const _far = Color(0xFFB98AA6);
const _mid = Color(0xFF7D5277);
const _snow = Color(0xFFF6E3EA);
const _near = Color(0xFF3F2740);
const _trees = Color(0xFF2A1A2C);

void main() {
  test('render the mountain sunset', () async {
    for (final scale in [1.0, 2.0]) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(scale);
      _paint(canvas, const Size(_width, _height));
      final image = await recorder.endRecording().toImage(
        (_width * scale).round(),
        (_height * scale).round(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final path = scale == 1
          ? 'assets/images/mountain_sunset.png'
          : 'assets/images/2.0x/mountain_sunset.png';
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    }
  });
}

void _paint(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_skyTop, _skyMid, _skyLow, _horizon],
        stops: [0, 0.38, 0.62, 0.8],
      ).createShader(Offset.zero & size),
  );
  // Sun low behind the mountains, with a soft glow.
  final sunAt = Offset(w * 0.7, h * 0.6);
  canvas.drawCircle(
    sunAt,
    h * 0.45,
    Paint()
      ..shader = RadialGradient(
        colors: [_sun.withValues(alpha: 0.55), _sun.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: sunAt, radius: h * 0.45)),
  );
  canvas.drawCircle(sunAt, h * 0.09, Paint()..color = _sun);

  final random = Random(7);
  _ridge(canvas, size, _far, base: 0.62, peaks: 9, height: 0.22, random: random);
  _ridge(canvas, size, _mid, base: 0.74, peaks: 7, height: 0.3, random: random, snow: true);
  _ridge(canvas, size, _near, base: 0.88, peaks: 11, height: 0.14, random: random);
  _pines(canvas, size, random);
}

/// A mountain ridge: peaks along the width, filled down to the bottom.
void _ridge(
  Canvas canvas,
  Size size,
  Color color, {
  required double base,
  required int peaks,
  required double height,
  required Random random,
  bool snow = false,
}) {
  final w = size.width;
  final h = size.height;
  final points = <Offset>[Offset(0, h * base)];
  for (var i = 0; i < peaks; i++) {
    final x = w * (i + 0.5) / peaks + (random.nextDouble() - 0.5) * w / peaks * 0.5;
    final peak = h * (base - height * (0.55 + random.nextDouble() * 0.45));
    final valley = h * (base - height * random.nextDouble() * 0.3);
    points
      ..add(Offset(x, peak))
      ..add(Offset(x + w / peaks * 0.5, valley));
  }
  points.add(Offset(w, h * base));
  final path = Path()..moveTo(0, h);
  for (final p in points) {
    path.lineTo(p.dx, p.dy);
  }
  path
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
  if (!snow) return;
  // Snow caps: a small triangle at each peak.
  for (var i = 1; i + 1 < points.length; i += 2) {
    final top = points[i];
    final before = points[i - 1];
    final after = points[i + 1];
    const t = 0.28;
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(top.dx + (before.dx - top.dx) * t, top.dy + (before.dy - top.dy) * t)
        ..lineTo(top.dx, top.dy + (before.dy - top.dy) * t * 0.6)
        ..lineTo(top.dx + (after.dx - top.dx) * t, top.dy + (after.dy - top.dy) * t)
        ..close(),
      Paint()..color = _snow,
    );
  }
}

/// Pine trees along the bottom.
void _pines(Canvas canvas, Size size, Random random) {
  final paint = Paint()..color = _trees;
  final w = size.width;
  final h = size.height;
  canvas.drawRect(Rect.fromLTWH(0, h * 0.95, w, h * 0.05), paint);
  for (var x = 0.0; x < w; x += 9 + random.nextDouble() * 22) {
    final tall = h * (0.08 + random.nextDouble() * 0.16);
    final half = tall * 0.22;
    canvas.drawPath(
      Path()
        ..moveTo(x, h * 0.96 - tall)
        ..lineTo(x - half, h * 0.97)
        ..lineTo(x + half, h * 0.97)
        ..close(),
      paint,
    );
  }
}
