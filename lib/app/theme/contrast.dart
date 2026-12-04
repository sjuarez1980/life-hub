import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// WCAG 2.x contrast helpers.
abstract final class Contrast {
  /// Minimum ratio for normal-size text (WCAG AA).
  static const double aaText = 4.5;

  /// Minimum ratio for large text and meaningful graphics (WCAG AA).
  static const double aaLargeOrGraphic = 3;

  /// Contrast ratio between two opaque colors, from 1 to 21.
  static double ratio(Color a, Color b) {
    final la = _luminance(a);
    final lb = _luminance(b);
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  static double _luminance(Color c) {
    double channel(double v) => v <= 0.04045
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(c.r) +
        0.7152 * channel(c.g) +
        0.0722 * channel(c.b);
  }
}
