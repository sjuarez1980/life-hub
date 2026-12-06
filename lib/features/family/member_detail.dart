import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/saved_text_field.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';
import 'package:life_hub/features/family/domain/family_logic.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/member_editor.dart';
import 'package:life_hub/features/family/widgets/activity_seasons.dart';
import 'package:life_hub/features/family/widgets/family_tasks.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// How far ahead a profile's calendar looks.
const personCalendarDays = 60;

/// Event occurrences and birthdays for [personId], from today for
/// [personCalendarDays] days (their tasks have their own list).
final personOccurrencesProvider = Provider.autoDispose
    .family<AsyncValue<List<Occurrence>>, String>((ref, personId) {
      final today = ref.watch(todayProvider);
      final range = (from: today, to: today.addDays(personCalendarDays));
      return ref
          .watch(occurrencesProvider(range))
          .whenData(
            (all) => [
              for (final o in all)
                if (o.kind != OccurrenceKind.task && personOf(o) == personId) o,
            ],
          );
    });

/// One person's profile: header, then tabs for their overview, calendar,
/// activities, contacts, notes and milestones.
class MemberDetail extends ConsumerWidget {
  const MemberDetail({required this.memberId, required this.onBack, super.key});

  static const gone = 'This profile was deleted.';
  static const backTooltip = 'Back to Family';
  static const tabs = [
    'Overview',
    'Calendar',
    'Activities',
    'Contacts',
    'Notes',
    'Milestones',
  ];

  final String memberId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(familyMemberProvider(memberId));
    final member = value.value;
    final back = IconButton(
      tooltip: backTooltip,
      icon: const Icon(Icons.arrow_back),
      onPressed: onBack,
    );
    if (member == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          back,
          Expanded(
            child: Center(
              child: value.isLoading
                  ? const CircularProgressIndicator()
                  : const Text(gone),
            ),
          ),
        ],
      );
    }
    final theme = Theme.of(context);
    final facts = memberFacts(member, ref.watch(todayProvider));
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              back,
              const SizedBox(width: AppSpacing.sm),
              MemberAvatar.of(member, size: AppSizes.familyAvatar),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: theme.textTheme.headlineSmall),
                    if (facts.isNotEmpty)
                      Text(
                        facts.join(' · '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: PlannerColors.of(context).mutedText,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: MemberEditor.editTitle,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    unawaited(showMemberEditor(context, member: member)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final t in tabs) Tab(text: t)],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _OverviewTab(member: member),
                _CalendarTab(member: member),
                _ActivitiesTab(member: member),
                _ContactsTab(member: member),
                _NotesTab(member: member),
                const _MilestonesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Space around a tab's content, scrolling.
class _TabList extends StatelessWidget {
  const _TabList({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    children: children,
  );
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab({required this.member});

  final FamilyMemberRecord member;

  static const dashboardTitle = 'Show on the Dashboard';
  static const dashboardHelp =
      'Name always shows. Contacts and notes never appear on the Dashboard.';

  /// "Show Corbin on the Family Hub card".
  static String showOnHub(String name) => 'Show $name on the Family Hub card';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final birthday = member.birthday;
    String? birthdayLine;
    if (birthday != null) {
      final days = FamilyDates.daysToBirthday(birthday, today);
      final next = FamilyDates.nextBirthday(birthday, today);
      final turns = FamilyDates.ageOn(birthday, next);
      final when = days == 0
          ? 'today!'
          : (days == 1 ? 'tomorrow' : 'in $days days');
      birthdayLine =
          '${EditorFormat.date(birthday)} · '
          '${member.showAge && turns != null ? 'turns $turns $when' : 'birthday $when'}';
    }
    final age = birthday == null ? null : FamilyDates.ageOn(birthday, today);
    final details = <(IconData, String, String)>[
      if (birthdayLine != null) (Icons.cake_outlined, 'Birthday', birthdayLine),
      if (member.showAge && age != null) (Icons.numbers, 'Age', '$age'),
      if ((member.grade ?? '').isNotEmpty)
        (Icons.school_outlined, 'Grade', member.grade!),
      if ((member.school ?? '').isNotEmpty)
        (Icons.apartment_outlined, 'School or work', member.school!),
      if (member.schoolInfo?.teacher case final teacher?
          when teacher.isNotEmpty)
        (Icons.person_pin_outlined, 'Teacher', teacher),
      if (member.schoolInfo?.hours case final hours? when hours.isNotEmpty)
        (Icons.schedule_outlined, 'School hours', hours),
      if ((member.interests ?? '').isNotEmpty)
        (Icons.interests_outlined, 'Interests', member.interests!),
    ];
    final upcoming =
        ref.watch(personOccurrencesProvider(member.id)).value ?? const [];
    final shown = member.dashboardFields ?? DashboardField.defaults;
    final onHub =
        ref
            .watch(plannerSettingsProvider)
            .value
            ?.dashboardLayout
            .showsMember(member.id) ??
        true;
    final repo = ref.read(familyRepositoryProvider);
    return _TabList(
      children: [
        PlannerCard(
          title: 'About',
          icon: Icons.person_outline,
          action: PlannerCardAction(
            label: 'Edit',
            onPressed: () =>
                unawaited(showMemberEditor(context, member: member)),
          ),
          child: details.isEmpty
              ? const Text('Add a birthday, grade or school with Edit.')
              : Column(
                  children: [
                    for (final (icon, label, value) in details)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Icon(icon),
                        title: Text(label),
                        subtitle: Text(value),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        PlannerCard(
          title: 'Coming up',
          icon: Icons.event_outlined,
          child: upcoming.isEmpty
              ? const Text('Nothing in the next $personCalendarDays days.')
              : Column(
                  children: [
                    for (final o in upcoming.take(3))
                      _OccurrenceRow(occurrence: o, showDate: true),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        PlannerCard(
          title: dashboardTitle,
          icon: Icons.dashboard_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(dashboardHelp, style: Theme.of(context).textTheme.bodySmall),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(showOnHub(member.name)),
                value: onHub,
                onChanged: (on) => unawaited(
                  ref
                      .read(userSettingsRepositoryProvider)
                      .updateDashboardLayout(
                        (l) => l.withMemberShown(member.id, on),
                      ),
                ),
              ),
              if (onHub) const Divider(),
              if (onHub)
                for (final field in DashboardField.values)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(field.label),
                    value: shown.contains(field),
                    onChanged: (on) => unawaited(
                      repo.setDashboardFields(member.id, {
                        for (final f in shown)
                          if (f != field) f,
                        if (on) field,
                      }),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

/// An occurrence in a profile's lists; opens its editor.
class _OccurrenceRow extends ConsumerWidget {
  const _OccurrenceRow({required this.occurrence, this.showDate = false});

  final Occurrence occurrence;
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(categoryColorsProvider);
    return OccurrenceTile(
      occurrence: occurrence,
      category: categoryOf(occurrence, colors),
      trailing: showDate ? Text(EditorFormat.date(occurrence.firstDay)) : null,
      onTap: () => openOccurrence(context, occurrence),
    );
  }
}

class _CalendarTab extends ConsumerWidget {
  const _CalendarTab({required this.member});

  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final upcoming = ref.watch(personOccurrencesProvider(member.id));
    final theme = Theme.of(context);
    final byDay = <LocalDate, List<Occurrence>>{};
    for (final o in upcoming.value ?? const <Occurrence>[]) {
      final day = o.firstDay.isBefore(today) ? today : o.firstDay;
      byDay.putIfAbsent(day, () => []).add(o);
    }
    return _TabList(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.tonalIcon(
              onPressed: () =>
                  unawaited(showEventEditor(context, personId: member.id)),
              icon: const Icon(Icons.event_outlined),
              label: Text('Add event for ${member.name}'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  unawaited(showTaskEditor(context, personId: member.id)),
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Add task for ${member.name}'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (upcoming.isLoading && upcoming.value == null)
          const Center(child: CircularProgressIndicator())
        else if (byDay.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              'Nothing for ${member.name} in the next $personCalendarDays days. '
              'Choose "For: ${member.name}" on an event, or add a season on '
              'Activities, to see it here.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final MapEntry(key: day, value: items) in byDay.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              day == today ? 'Today' : EditorFormat.date(day),
              style: theme.textTheme.titleSmall,
            ),
          ),
          for (final o in items) _OccurrenceRow(occurrence: o),
        ],
        const SizedBox(height: AppSpacing.md),
        FamilyTasksCard(member: member),
      ],
    );
  }
}

class _ActivitiesTab extends ConsumerStatefulWidget {
  const _ActivitiesTab({required this.member});

  final FamilyMemberRecord member;

  @override
  ConsumerState<_ActivitiesTab> createState() => _ActivitiesTabState();
}

class _ActivitiesTabState extends ConsumerState<_ActivitiesTab> {
  final _new = TextEditingController();

  @override
  void dispose() {
    _new.dispose();
    super.dispose();
  }

  Future<void> _save(List<String> activities) => ref
      .read(familyRepositoryProvider)
      .edit(
        widget.member.id,
        FamilyMembersCompanion(activities: Value(activities)),
      );

  void _add() {
    final text = _new.text.trim();
    if (text.isEmpty) return;
    final current = widget.member.activities;
    if (!current.any((a) => a.toLowerCase() == text.toLowerCase())) {
      unawaited(_save([...current, text]));
    }
    _new.clear();
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    return _TabList(
      children: [
        ActivitySeasonsCard(member: member),
        const SizedBox(height: AppSpacing.md),
        PlannerCard(
          title: 'Activities',
          icon: Icons.sports_soccer_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (member.activities.isEmpty)
                const Text('Sports, lessons, clubs: whatever keeps them busy.')
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final a in member.activities)
                      InputChip(
                        label: Text(a),
                        deleteButtonTooltipMessage: 'Remove $a',
                        onDeleted: () => unawaited(
                          _save([
                            for (final x in member.activities)
                              if (x != a) x,
                          ]),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _new,
                      maxLength: 100,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Add an activity',
                        hintText: 'Soccer, Piano',
                        counterText: '',
                      ),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(onPressed: _add, child: const Text('Add')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PlannerCard(
          title: 'Interests',
          icon: Icons.interests_outlined,
          child: SavedTextField(
            value: member.interests ?? '',
            hint: 'Dinosaurs, drawing, Lego',
            maxLines: 4,
            onSave: (text) => unawaited(
              ref
                  .read(familyRepositoryProvider)
                  .edit(
                    member.id,
                    FamilyMembersCompanion(
                      interests: Value(
                        text.trim().isEmpty ? null : text.trim(),
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactsTab extends ConsumerWidget {
  const _ContactsTab({required this.member});

  final FamilyMemberRecord member;

  static const addLabel = 'Add contact';

  Future<void> _edit(BuildContext context, WidgetRef ref, {int? index}) async {
    final contacts = member.contacts;
    final result = await showDialog<FamilyContact?>(
      context: context,
      builder: (_) =>
          ContactDialog(contact: index == null ? null : contacts[index]),
    );
    if (result == null) return;
    final updated = [...contacts];
    if (index == null) {
      updated.add(result);
    } else {
      updated[index] = result;
    }
    await ref
        .read(familyRepositoryProvider)
        .edit(member.id, FamilyMembersCompanion(contacts: Value(updated)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = member.contacts;
    final muted = PlannerColors.of(context).mutedText;
    return _TabList(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            onPressed: () => unawaited(_edit(context, ref)),
            icon: const Icon(Icons.person_add_alt_outlined),
            label: const Text(addLabel),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (contacts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              'Coaches, teachers, doctors, carpool: the people to call.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final (i, c) in contacts.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.contact_phone_outlined),
            title: Text(c.name),
            subtitle: Text(
              [c.role, c.phone].where((s) => s.isNotEmpty).join(' · '),
              style: TextStyle(color: muted),
            ),
            onTap: () => unawaited(_edit(context, ref, index: i)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (c.phone.isNotEmpty)
                  IconButton(
                    tooltip: 'Copy phone number',
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: c.phone));
                      if (context.mounted) {
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(content: Text('Copied ${c.phone}')),
                        );
                      }
                    },
                  ),
                IconButton(
                  tooltip: 'Remove ${c.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => unawaited(
                    ref
                        .read(familyRepositoryProvider)
                        .edit(
                          member.id,
                          FamilyMembersCompanion(
                            contacts: Value([
                              for (final (j, x) in contacts.indexed)
                                if (j != i) x,
                            ]),
                          ),
                        ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Adds or changes a contact. Returns the contact, or null when cancelled.
class ContactDialog extends StatefulWidget {
  const ContactDialog({this.contact, super.key});

  final FamilyContact? contact;

  static const nameRequired = 'Give the contact a name.';

  @override
  State<ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<ContactDialog> {
  late final _name = TextEditingController(text: widget.contact?.name ?? '');
  late final _role = TextEditingController(text: widget.contact?.role ?? '');
  late final _phone = TextEditingController(text: widget.contact?.phone ?? '');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = ContactDialog.nameRequired);
      return;
    }
    Navigator.of(context).pop(
      FamilyContact(
        name: name,
        role: _role.text.trim(),
        phone: _phone.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.contact == null ? 'Add contact' : 'Edit contact'),
    content: SizedBox(
      width: AppSizes.dialogMinWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 100,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Name',
              errorText: _error,
              counterText: '',
            ),
          ),
          TextField(
            controller: _role,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Role',
              hintText: 'Soccer coach, Teacher',
              counterText: '',
            ),
          ),
          TextField(
            controller: _phone,
            maxLength: 40,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone',
              counterText: '',
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}

class _NotesTab extends ConsumerWidget {
  const _NotesTab({required this.member});

  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _TabList(
    children: [
      SavedTextField(
        value: member.notes ?? '',
        label: 'Notes',
        hint: 'Sizes, allergies, things to remember',
        maxLines: null,
        onSave: (text) => unawaited(
          ref
              .read(familyRepositoryProvider)
              .edit(
                member.id,
                FamilyMembersCompanion(
                  notes: Value(text.trim().isEmpty ? null : text.trim()),
                ),
              ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        'Only you can see these notes. They never appear on the Dashboard.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

class _MilestonesTab extends StatelessWidget {
  const _MilestonesTab();

  static const message =
      'Milestones and achievements will show here once Memories is added.';

  @override
  Widget build(BuildContext context) => const Center(
    child: EmptyState(icon: Icons.emoji_events_outlined, message: message),
  );
}
