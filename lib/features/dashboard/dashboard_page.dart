import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/features/dashboard/customize_dashboard.dart';
import 'package:life_hub/features/dashboard/dashboard_cards.dart';
import 'package:life_hub/features/dashboard/dashboard_header.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/dashboard/quick_links_card.dart';
import 'package:life_hub/features/family/widgets/family_hub_card.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The Dashboard: greeting, date and weather, summary counts, the cards
/// in the person's order (three columns on expanded windows, two on
/// medium, one on compact) and the footer quote.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  /// How many card columns each window size gets.
  static int columnsFor(WindowSize size) => switch (size) {
    WindowSize.compact => 1,
    WindowSize.medium => 2,
    WindowSize.expanded => 3,
  };

  static Widget cardFor(DashboardCard card) => switch (card) {
    DashboardCard.calendar => const CalendarCard(),
    DashboardCard.focus => const FocusCard(),
    DashboardCard.thisWeek => const ThisWeekCard(),
    DashboardCard.family => const FamilyHubCard(),
    DashboardCard.grocery => const GroceryCard(),
    DashboardCard.priorities => const PrioritiesCard(),
    DashboardCard.quickLinks => const QuickLinksCard(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(dashboardSettingsProvider);
    final size = Breakpoints.of(MediaQuery.sizeOf(context).width);
    final padding = size == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          section: AppSection.dashboard,
          title: DashboardGreeting(),
          actions: [PrivacyToggle(), CustomizeButton()],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.dashboardMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DashboardHeaderBand(),
                    const SizedBox(height: AppSpacing.md),
                    const SummaryCards(),
                    const SizedBox(height: AppSpacing.md),
                    DashboardGrid(
                      cards: settings.dashboardLayout.visible,
                      columns: columnsFor(size),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    DashboardQuote(text: settings.quote),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The cards in [columns] columns, filled in turn. With three columns the
/// Calendar is two columns wide, with the card after it beside it.
class DashboardGrid extends StatelessWidget {
  const DashboardGrid({super.key, required this.cards, required this.columns});

  final List<DashboardCard> cards;
  final int columns;

  static const nothingShown = 'Every card is hidden. Use Customize to show some again.';

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return Text(
        nothingShown,
        textAlign: TextAlign.center,
        style: TextStyle(color: PlannerColors.of(context).mutedText),
      );
    }
    final calendar = cards.indexOf(DashboardCard.calendar);
    if (columns < 3 || calendar == -1) return _columns(cards);
    final before = cards.sublist(0, calendar);
    final after = cards.sublist(calendar + 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (before.isNotEmpty) ...[_columns(before), const SizedBox(height: AppSpacing.md)],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: DashboardPage.cardFor(DashboardCard.calendar)),
            if (after.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.md),
              Expanded(child: DashboardPage.cardFor(after.first)),
            ],
          ],
        ),
        if (after.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          _columns(after.sublist(1)),
        ],
      ],
    );
  }

  Widget _columns(List<DashboardCard> list) {
    Widget stack(Iterable<DashboardCard> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in items.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          DashboardPage.cardFor(c),
        ],
      ],
    );
    if (columns == 1) return stack(list);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var col = 0; col < columns; col++) ...[
          if (col > 0) const SizedBox(width: AppSpacing.md),
          Expanded(
            child: stack([
              for (var i = col; i < list.length; i += columns) list[i],
            ]),
          ),
        ],
      ],
    );
  }
}

/// The line at the foot of the Dashboard (chosen in Settings).
class DashboardQuote extends StatelessWidget {
  const DashboardQuote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: ScriptTitle(
      text,
      textAlign: TextAlign.center,
      color: PlannerColors.of(context).mutedText,
    ),
  );
}
