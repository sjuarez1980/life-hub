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

  /// Calendar: the smallest month-grid row on compact screens (day number
  /// and dots) and on wider ones (day number and a few labels).
  static const double calendarRowCompact = 52;
  static const double calendarRowMin = 84;

  /// Calendar: the narrowest day column that still fits labels; below
  /// it the grid shows dots.
  static const double calendarCellMinWidth = 80;

  /// Calendar: the circle behind a day number.
  static const double calendarDayNumber = 24;

  /// Calendar: the selected day's agenda panel beside the grid.
  static const double agendaPanelWidth = 340;

  /// Calendar: the preview that follows the pointer while dragging.
  static const double dragPreviewWidth = 160;

  /// Weekly page: the least height of a row of day columns (medium), and
  /// the height of a day's sticky heading in the day-by-day list (compact).
  static const double weekRowMin = 180;

  /// Weekly page: the narrowest a day column may be before the days
  /// wrap into two rows.
  static const double weekColumnMinWidth = 120;
  static const double weekDayHeading = 44;

  /// Daily page: the height of one hour on the schedule, the schedule's
  /// width beside the sections (expanded), and the hour labels' column.
  static const double dailyHourHeight = 64;
  static const double dailyScheduleWidth = 380;
  static const double dailyTimeLabelWidth = 56;

  /// Notes: the list beside the editor on expanded windows, the widest the
  /// editor's text gets, and attachment tiles.
  static const double notesListWidth = 360;
  static const double noteEditorMaxWidth = 760;
  static const double attachmentTile = 140;
  static const double attachmentPreview = 96;

  /// Lists: the lists beside the open list on expanded windows, and the
  /// widest an open list gets.
  static const double listsHomeWidth = 360;
  static const double listDetailMaxWidth = 760;

  // Reminder center
  static const double reminderCenterHeight = 640;

  // Dashboard
  static const double dashboardCalendarRow = 64;
  static const double weekDayLabelWidth = 76;
  static const double quickLinkTile = 88;
  static const double dashboardMaxWidth = 1400;

  // Family
  /// The widest a profile card in the Family grid gets.
  static const double familyCardMaxWidth = 320;
  static const double familyAvatar = 56;
  static const double familyAvatarLarge = 96;
  static const double familyAvatarSmall = 32;
  static const double familyAvatarHub = 40;
  static const double familyDetailMaxWidth = 900;

  // Home projects
  /// A board column's width when the board scrolls sideways.
  static const double boardColumnWidth = 280;
  static const double projectDetailMaxWidth = 1100;
  static const double projectPhotoTile = 140;
  static const double compareHeight = 320;

  /// The Maintenance list's widest; wider windows center it.
  static const double maintenanceListMaxWidth = 900;

  /// The narrowest a Family page header card gets before the cards stack.
  static const double familyOverviewMinWidth = 280;
}
