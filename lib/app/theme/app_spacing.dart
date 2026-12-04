/// Spacing scale (logical pixels). Use these instead of magic numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii. Cards use [card].
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double card = 16;
  static const double lg = 24;
  static const double pill = 999;
}

/// Material elevation levels.
abstract final class AppElevation {
  static const double flat = 0;
  static const double card = 1;
  static const double raised = 3;
  static const double overlay = 6;
}

/// Standard icon, dot and touch-target sizes.
abstract final class AppSizes {
  static const double iconSm = 16;
  static const double icon = 24;
  static const double iconLg = 32;
  static const double minTouchTarget = 48;
  static const double categoryDot = 8;
  static const double priorityDot = 10;
  static const double progressRing = 72;
  static const double progressStroke = 8;

  /// Max width for centered single-column content such as empty states.
  static const double readableWidth = 480;

  /// Dialog width range, from the Material 3 guidelines.
  static const double dialogMinWidth = 280;
  static const double dialogMaxWidth = 560;
}
