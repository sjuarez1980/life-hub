import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/utils/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/dashboard/data/weather_service.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

/// "Good morning, Sam!" (or "Good morning!" with no name). The name is the
/// one saved in Settings > Profile; without one, the first name on the
/// signed-in account.
class DashboardGreeting extends ConsumerWidget {
  const DashboardGreeting({super.key});

  static String text(DateTime now, String? name) => name == null
      ? '${Dates.greeting(now)}!'
      : '${Dates.greeting(now)}, $name!';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final saved = ref.watch(dashboardSettingsProvider).displayName;
    final name =
        saved ??
        switch (AppScope.of(context).state) {
          SignedIn(:final account) => account.firstName,
          _ => null,
        };
    return ScriptTitle(text(now, name), level: ScriptTitleLevel.page);
  }
}

/// The header button that turns privacy mode on and off.
class PrivacyToggle extends ConsumerWidget {
  const PrivacyToggle({super.key});

  static const hideTooltip = 'Hide numbers';
  static const showTooltip = 'Show numbers';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(dashboardSettingsProvider).privacyMode;
    return IconButton(
      tooltip: on ? showTooltip : hideTooltip,
      isSelected: on,
      onPressed: () =>
          ref.read(userSettingsRepositoryProvider).setPrivacyMode(!on),
      icon: Icon(
        on ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
    );
  }
}

/// The Dashboard's date, with a picker; "Today" brings it back.
class DashboardDateButton extends ConsumerWidget {
  const DashboardDateButton({super.key});

  static const todayLabel = 'Today';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(dashboardDateProvider);
    final today = ref.watch(todayProvider);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime(day.year, day.month, day.day),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              ref
                  .read(dashboardDateProvider.notifier)
                  .show(LocalDate(picked.year, picked.month, picked.day));
            }
          },
          icon: const Icon(Icons.event_outlined),
          label: Text(EditorFormat.date(day)),
        ),
        if (day != today)
          TextButton(
            onPressed: () =>
                ref.read(dashboardDateProvider.notifier).goToToday(),
            child: const Text(todayLabel),
          ),
      ],
    );
  }
}

/// The weather for the city in Settings: temperature, condition and when
/// it was fetched. Nothing at all when no city is chosen.
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  static const unavailable = 'Weather unavailable';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(dashboardSettingsProvider).weatherCity;
    if (city == null) return const SizedBox.shrink();
    final planner = PlannerColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final onCard = planner.onHighlight;
    final small = textTheme.bodySmall?.copyWith(color: onCard);
    final zone = ref.watch(dashboardSettingsProvider).timeZone;
    // A failed fetch is retried on its own; keep showing the last report
    // (or the error) while it is, rather than flickering to "loading".
    final weather = ref.watch(weatherProvider(city));
    final report = weather.value;
    final Widget content = switch (report) {
      final WeatherReport value => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(value.condition.icon, color: onCard, size: AppSizes.iconLg),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${value.temperatureF}°F',
                style: textTheme.titleLarge?.copyWith(color: onCard),
              ),
              Text(value.condition.label, style: small),
              Text(
                'Updated ${ReminderPlanner.clock(tz.TZDateTime.from(value.updated, _location(zone)))}'
                ' · Open-Meteo',
                style: small,
              ),
            ],
          ),
        ],
      ),
      null when weather.hasError => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, color: onCard),
          const SizedBox(width: AppSpacing.sm),
          Text(unavailable, style: small),
          IconButton(
            tooltip: 'Try again',
            onPressed: () => ref.invalidate(weatherProvider(city)),
            icon: Icon(Icons.refresh, color: onCard),
          ),
        ],
      ),
      _ => Text('Weather…', style: small),
    };
    return Semantics(
      container: true,
      label: 'Weather in ${city.name}',
      child: Card(
        color: planner.sand,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: content,
        ),
      ),
    );
  }

  static tz.Location _location(String zone) {
    try {
      return tz.getLocation(zone);
    } on Object {
      return tz.UTC;
    }
  }
}

/// PLAN • ORGANIZE • PRIORITIZE • THRIVE.
class DashboardTagline extends StatelessWidget {
  const DashboardTagline({super.key});

  static const text = 'PLAN • ORGANIZE • PRIORITIZE • THRIVE';

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      letterSpacing: 2,
      color: PlannerColors.of(context).mutedText,
    ),
  );
}

/// The mountain sunset picture: slim on compact windows.
class MountainArtwork extends StatelessWidget {
  const MountainArtwork({super.key});

  static const asset = 'assets/images/mountain_sunset.png';
  static const compactHeight = 56.0;
  static const height = 120.0;

  @override
  Widget build(BuildContext context) {
    final compact =
        Breakpoints.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Image.asset(
          asset,
          height: compact ? compactHeight : height,
          width: double.infinity,
          fit: BoxFit.cover,
          // Keep the peaks and the sun in view when it is cropped.
          alignment: const Alignment(0.3, 0.4),
        ),
      ),
    );
  }
}

/// Under the page header: the date and tagline with the weather beside
/// them (below on compact), then the artwork.
class DashboardHeaderBand extends StatelessWidget {
  const DashboardHeaderBand({super.key});

  @override
  Widget build(BuildContext context) {
    final compact =
        Breakpoints.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
    const left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardDateButton(),
        SizedBox(height: AppSpacing.xs),
        DashboardTagline(),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact) ...[
          left,
          const SizedBox(height: AppSpacing.sm),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: WeatherCard(),
          ),
        ] else
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              SizedBox(width: AppSpacing.md),
              WeatherCard(),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        const MountainArtwork(),
      ],
    );
  }
}
