import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Settings → Calendar: the time zone, the first day of the week and
/// whether US holidays show.
class CalendarSettingsCard extends ConsumerWidget {
  const CalendarSettingsCard({super.key});

  static const holidaysLabel = 'Show US holidays';
  static const timeZoneLabel = 'Time zone';
  static const weekStartLabel = 'Week starts on';
  static const dayHoursLabel = 'Daily schedule';
  static const dayStartLabel = 'Day starts at';
  static const dayEndLabel = 'Day ends at';

  /// "6 AM", "12 PM", "Midnight" (0 and 24).
  static String hourLabel(int hour) => switch (hour) {
    0 || 24 => 'Midnight',
    12 => 'Noon',
    < 12 => '$hour AM',
    _ => '${hour - 12} PM',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(plannerSettingsProvider).value ?? const PlannerSettings();
    final repository = ref.watch(userSettingsRepositoryProvider);
    return PlannerCard(
      title: 'Calendar',
      icon: Icons.calendar_month_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.public),
            title: const Text(timeZoneLabel),
            subtitle: Text(settings.timeZone.replaceAll('_', ' ')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final zone = await showDialog<String>(
                context: context,
                builder: (_) => TimeZonePickerDialog(current: settings.timeZone),
              );
              if (zone != null && zone != settings.timeZone) {
                await repository.setTimeZone(zone);
              }
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.view_week_outlined),
            title: const Text(weekStartLabel),
            trailing: DropdownButton<WeekStart>(
              value: settings.weekStart,
              underline: const SizedBox.shrink(),
              onChanged: (start) {
                if (start != null && start != settings.weekStart) {
                  repository.setWeekStart(start);
                }
              },
              items: [
                for (final start in WeekStart.values)
                  DropdownMenuItem(value: start, child: Text(start.label)),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: const Text(dayHoursLabel),
            subtitle: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                DropdownButton<int>(
                  value: settings.dayStartHour,
                  hint: const Text(dayStartLabel),
                  underline: const SizedBox.shrink(),
                  onChanged: (start) {
                    if (start != null && start < settings.dayEndHour) {
                      repository.setDayHours(start, settings.dayEndHour);
                    }
                  },
                  items: [
                    for (var h = 0; h < settings.dayEndHour; h++)
                      DropdownMenuItem(value: h, child: Text(hourLabel(h))),
                  ],
                ),
                const Text('to'),
                DropdownButton<int>(
                  value: settings.dayEndHour,
                  hint: const Text(dayEndLabel),
                  underline: const SizedBox.shrink(),
                  onChanged: (end) {
                    if (end != null && end > settings.dayStartHour) {
                      repository.setDayHours(settings.dayStartHour, end);
                    }
                  },
                  items: [
                    for (var h = settings.dayStartHour + 1; h <= 24; h++)
                      DropdownMenuItem(value: h, child: Text(hourLabel(h))),
                  ],
                ),
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.celebration_outlined),
            title: const Text(holidaysLabel),
            subtitle: const Text('Worked out on this device; no internet needed.'),
            value: settings.showUsHolidays,
            onChanged: repository.setShowUsHolidays,
          ),
        ],
      ),
    );
  }
}

/// Picks an IANA time zone, with a search box. Returns the zone's name.
class TimeZonePickerDialog extends StatefulWidget {
  const TimeZonePickerDialog({required this.current, super.key});

  final String current;

  @override
  State<TimeZonePickerDialog> createState() => _TimeZonePickerDialogState();
}

class _TimeZonePickerDialogState extends State<TimeZonePickerDialog> {
  static final _all = TimeZones.names;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final words = _query.toLowerCase().replaceAll(' ', '_');
    final matches = [
      for (final name in _all)
        if (words.isEmpty || name.toLowerCase().contains(words)) name,
    ];
    return AlertDialog(
      title: const Text('Time zone'),
      contentPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
      content: SizedBox(
        width: 420,
        height: 480,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search, such as Denver or London',
              ),
              onChanged: (text) => setState(() => _query = text.trim()),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: matches.isEmpty
                  ? const Center(child: Text('No time zone matches.'))
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, i) {
                        final name = matches[i];
                        return ListTile(
                          dense: true,
                          title: Text(name.replaceAll('_', ' ')),
                          selected: name == widget.current,
                          trailing: name == widget.current ? const Icon(Icons.check) : null,
                          onTap: () => Navigator.of(context).pop(name),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    );
  }
}
