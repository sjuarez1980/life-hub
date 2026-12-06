import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/saved_text_field.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/features/auth/sign_out_flow.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:life_hub/features/settings/data/city_geocoder.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The profile photo's bytes (kept here, or downloaded once); null when
/// there is none or it can't be fetched right now.
final avatarBytesProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, avatar) => ref
      .watch(fileStoreProvider)
      .read('user_settings', ref.watch(userSettingsRepositoryProvider).recordId, 'avatar', avatar),
);

/// "1.0.0 (1)", or "Unknown" when the platform can't say.
final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return info.buildNumber.isEmpty ? info.version : '${info.version} (${info.buildNumber})';
  } on Object {
    return 'Unknown';
  }
});

PlannerSettings _settings(WidgetRef ref) =>
    ref.watch(plannerSettingsProvider).value ?? const PlannerSettings();

/// A row with a label on the left and a dropdown on the right.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.choices,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final T value;
  final Map<T, String> choices;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(label),
    trailing: DropdownButton<T>(
      value: value,
      underline: const SizedBox.shrink(),
      onChanged: (v) {
        if (v != null && v != value) onChanged(v);
      },
      items: [
        for (final MapEntry(:key, value: text) in choices.entries)
          DropdownMenuItem(value: key, child: Text(text)),
      ],
    ),
  );
}

/// Settings → Profile: name, photo, date format, weather city.
class ProfileCard extends ConsumerStatefulWidget {
  const ProfileCard({super.key});

  static const nameLabel = 'Your name';
  static const dateFormatLabel = 'Date format';
  static const weatherLabel = 'City for weather';
  static const noCity = 'Not set';
  static const changePhoto = 'Change photo';
  static const addPhoto = 'Add photo';
  static const removePhoto = 'Remove photo';

  @override
  ConsumerState<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends ConsumerState<ProfileCard> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  String? _savedName;

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus) _saveName();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _saveName() {
    final text = _name.text.trim();
    if (text == (_savedName ?? '')) return;
    _savedName = text;
    unawaited(ref.read(userSettingsRepositoryProvider).setDisplayName(text.isEmpty ? null : text));
  }

  Future<void> _pickPhoto() async {
    final picked = await ref.read(noteFilePickerProvider)(image: true);
    if (picked == null) return;
    try {
      await ref
          .read(userSettingsRepositoryProvider)
          .setAvatar(
            fileName: picked.name,
            bytes: picked.bytes,
            keep: ref.read(fileStoreProvider).keep,
          );
      ref.invalidate(avatarBytesProvider);
    } on ArgumentError catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('${e.message}')));
      }
    }
  }

  Future<void> _pickCity(WeatherCity? current) async {
    final city = await showDialog<WeatherCity>(
      context: context,
      builder: (_) => CitySearchDialog(current: current),
    );
    if (city != null) await ref.read(userSettingsRepositoryProvider).setWeatherCity(city);
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings(ref);
    final repository = ref.watch(userSettingsRepositoryProvider);
    // Show the saved name unless it is being typed.
    if (!_nameFocus.hasFocus && settings.displayName != _savedName) {
      _savedName = settings.displayName;
      _name.text = settings.displayName ?? '';
    }
    final avatar = settings.avatar;
    final bytes = avatar == null ? null : ref.watch(avatarBytesProvider(avatar)).value;
    final scheme = Theme.of(context).colorScheme;
    return PlannerCard(
      title: 'Profile',
      icon: Icons.badge_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: AppSizes.iconLg,
                backgroundColor: scheme.secondaryContainer,
                foregroundImage: bytes == null ? null : MemoryImage(bytes),
                child: Icon(Icons.person, color: scheme.onSecondaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(avatar == null ? ProfileCard.addPhoto : ProfileCard.changePhoto),
                    ),
                    if (avatar != null)
                      TextButton(
                        onPressed: repository.clearAvatar,
                        child: const Text(ProfileCard.removePhoto),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            focusNode: _nameFocus,
            maxLength: 100,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: ProfileCard.nameLabel,
              helperText: 'Used in the Dashboard greeting.',
              counterText: '',
            ),
            onSubmitted: (_) => _saveName(),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ChoiceRow<DateOrder>(
            icon: Icons.date_range_outlined,
            label: ProfileCard.dateFormatLabel,
            value: settings.dateOrder,
            choices: {for (final o in DateOrder.values) o: o.example},
            onChanged: repository.setDateOrder,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.wb_sunny_outlined),
            title: const Text(ProfileCard.weatherLabel),
            subtitle: Text(settings.weatherCity?.name ?? ProfileCard.noCity),
            trailing: settings.weatherCity == null
                ? const Icon(Icons.chevron_right)
                : IconButton(
                    tooltip: 'Clear city',
                    onPressed: () => repository.setWeatherCity(null),
                    icon: const Icon(Icons.close),
                  ),
            onTap: () => _pickCity(settings.weatherCity),
          ),
        ],
      ),
    );
  }
}

/// Finds a city by name for the weather, using Open-Meteo. Returns the
/// chosen city.
class CitySearchDialog extends ConsumerStatefulWidget {
  const CitySearchDialog({super.key, this.current});

  final WeatherCity? current;

  static const privacyNote = 'The city search uses Open-Meteo. Only the name you type is sent.';

  @override
  ConsumerState<CitySearchDialog> createState() => _CitySearchDialogState();
}

class _CitySearchDialogState extends ConsumerState<CitySearchDialog> {
  final _query = TextEditingController();
  List<CityMatch>? _results;
  String? _error;
  bool _searching = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final text = _query.text.trim();
    if (text.length < 2) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await ref.read(cityGeocoderProvider).search(text);
      if (mounted) setState(() => _results = results);
    } on CitySearchFailed catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final muted = PlannerColors.of(context).mutedText;
    return AlertDialog(
      title: const Text(ProfileCard.weatherLabel),
      content: SizedBox(
        width: AppSizes.readableWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _query,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'City name, such as Denver',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: _search,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              CitySearchDialog.privacyNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_searching)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))
            else if (results != null && results.isEmpty)
              const Text('No city matches that name.')
            else if (results != null)
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final r in results)
                      ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text(r.name),
                        subtitle: Text([r.region, r.country].whereType<String>().join(', ')),
                        onTap: () => Navigator.of(context).pop(r.toWeatherCity()),
                      ),
                  ],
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

/// Settings → Appearance: theme, text size, the Dashboard quote.
class AppearanceCard extends ConsumerWidget {
  const AppearanceCard({super.key});

  static const themeLabel = 'Theme';
  static const fontSizeLabel = 'Text size';
  static const dashboardLabel = 'Dashboard layout';
  static const dashboardNote = 'Show, hide and reorder the cards with Customize on the Dashboard.';
  static const quoteLabel = 'Dashboard quote';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = _settings(ref);
    final repository = ref.watch(userSettingsRepositoryProvider);
    return PlannerCard(
      title: 'Appearance',
      icon: Icons.palette_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ChoiceRow<ThemePreference>(
            icon: Icons.brightness_6_outlined,
            label: themeLabel,
            value: settings.theme,
            choices: {for (final t in ThemePreference.values) t: t.label},
            onChanged: repository.setTheme,
          ),
          _ChoiceRow<FontSize>(
            icon: Icons.format_size,
            label: fontSizeLabel,
            value: settings.fontSize,
            choices: {for (final f in FontSize.values) f: f.label},
            onChanged: repository.setFontSize,
          ),
          const SizedBox(height: AppSpacing.sm),
          SavedTextField(
            value: settings.dashboardQuote ?? '',
            label: quoteLabel,
            hint: PlannerSettings.defaultQuote,
            maxLines: 2,
            onSave: (text) => repository.setDashboardQuote(
              text.length > UserSettingsRepository.maxQuoteLength
                  ? text.substring(0, UserSettingsRepository.maxQuoteLength)
                  : text,
            ),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.dashboard_customize_outlined),
            title: Text(dashboardLabel),
            subtitle: Text(dashboardNote),
          ),
        ],
      ),
    );
  }
}

/// Settings → Notifications: whether reminders reach this device, and
/// which kinds of reminder are on.
class NotificationsCard extends ConsumerWidget {
  const NotificationsCard({super.key});

  static String subtitle(ReminderKind kind) => switch (kind) {
    ReminderKind.task => 'Tasks with a reminder.',
    ReminderKind.event => 'Events with a reminder.',
    ReminderKind.appointment => 'Appointments with a reminder.',
    ReminderKind.bill => 'Bills with a reminder.',
    ReminderKind.habit => 'Habit check-ins, once Habits is ready.',
    ReminderKind.birthday => 'Family birthdays with a reminder.',
    ReminderKind.maintenance => 'At 9 AM on the day home upkeep is due.',
    ReminderKind.warranty => 'At 9 AM, 30 days before a warranty ends (when the inventory is on).',
    ReminderKind.dailyPlanning => 'Each morning when your day starts.',
    ReminderKind.weeklyPlanning => 'On the first day of your week.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = _settings(ref);
    final repository = ref.watch(userSettingsRepositoryProvider);
    return PlannerCard(
      title: 'Notifications',
      icon: Icons.notifications_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ReminderPermissionBanner(showWhenOn: true),
          for (final kind in ReminderKind.values)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(kind.label),
              subtitle: Text(subtitle(kind)),
              value: settings.notifications.isOn(kind),
              onChanged: (on) => repository.setNotification(kind, on),
            ),
        ],
      ),
    );
  }
}

/// Settings → Optional sections: parts of the planner that stay hidden
/// until turned on.
class OptionalSectionsCard extends ConsumerWidget {
  const OptionalSectionsCard({super.key});

  static const title = 'Optional sections';
  static const inventoryLabel = 'Home inventory';
  static const inventoryNote =
      'What you own, where it is, receipts and warranty dates. Shows as a tab '
      'on Home & Household.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = _settings(ref);
    final repository = ref.watch(userSettingsRepositoryProvider);
    return PlannerCard(
      title: title,
      icon: Icons.tune,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(inventoryLabel),
        subtitle: const Text(inventoryNote),
        value: settings.showInventory,
        onChanged: repository.setShowInventory,
      ),
    );
  }
}

/// Settings → Data and privacy: privacy mode, and export and delete (a
/// later step).
class DataPrivacyCard extends ConsumerWidget {
  const DataPrivacyCard({super.key});

  static const privacyLabel = 'Privacy mode';
  static const privacyNote =
      "Reminders on the lock screen say only \"Reminder\", not what they're about.";
  static const exportLabel = 'Export my data';
  static const deleteLabel = 'Delete all my data';
  static const later = 'Coming in a later step.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = _settings(ref);
    final repository = ref.watch(userSettingsRepositoryProvider);
    return PlannerCard(
      title: 'Data and privacy',
      icon: Icons.shield_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.visibility_off_outlined),
            title: const Text(privacyLabel),
            subtitle: const Text(privacyNote),
            value: settings.privacyMode,
            onChanged: repository.setPrivacyMode,
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: Icon(Icons.download_outlined),
            title: Text(exportLabel),
            subtitle: Text(later),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: Icon(Icons.delete_forever_outlined),
            title: Text(deleteLabel),
            subtitle: Text(later),
          ),
        ],
      ),
    );
  }
}

/// Settings → About: the version, where data is kept, and signing out.
class AboutCard extends ConsumerWidget {
  const AboutCard({super.key});

  static const versionLabel = 'Version';
  static const serverLabel = 'Server';
  static const noServer = 'None: this planner is kept on this device only.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = AppScope.of(context);
    final state = auth.state;
    final version = ref.watch(appVersionProvider).value ?? '…';
    final scheme = Theme.of(context).colorScheme;
    return PlannerCard(
      title: 'About',
      icon: Icons.info_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.tag),
            title: const Text(versionLabel),
            subtitle: Text('The Life Hub $version'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.dns_outlined),
            title: const Text(serverLabel),
            subtitle: Text(switch (state) {
              SignedIn(:final account) => ServerAddress.display(account.serverUrl),
              _ => noServer,
            }),
          ),
          if (state is SignedIn) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                onPressed: () => signOutWithWarning(context, auth),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
