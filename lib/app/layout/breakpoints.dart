/// Adaptive window-size classes, in logical pixels (dp).
enum WindowSize { compact, medium, expanded }

abstract final class Breakpoints {
  /// Widths below this are [WindowSize.compact].
  static const double medium = 600;

  /// Widths at or above this are [WindowSize.expanded].
  static const double expanded = 840;

  static WindowSize of(double width) {
    if (width < medium) return WindowSize.compact;
    if (width < expanded) return WindowSize.medium;
    return WindowSize.expanded;
  }
}
