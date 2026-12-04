/// Color-coded categories used across calendars, lists and cards.
enum PlannerCategory {
  work('Work'),
  family('Family'),
  appointments('Appointments'),
  sports('Sports'),
  personal('Personal'),
  school('School'),
  holidays('Holidays'),
  health('Health'),
  finance('Finance'),
  home('Home');

  const PlannerCategory(this.label);

  /// Human-readable name, also used for screen-reader labels.
  final String label;
}
