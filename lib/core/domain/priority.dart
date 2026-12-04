/// Priority of a task or checklist item.
enum Priority {
  high('High priority'),
  medium('Medium priority'),
  low('Low priority');

  const Priority(this.semanticLabel);

  /// Text read by screen readers in place of the colored dot.
  final String semanticLabel;
}
