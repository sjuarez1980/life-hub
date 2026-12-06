import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/family/domain/family_hub.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/lists/list_dialogs.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a list's page.
void openList(BuildContext context, String id) => context.go('${AppSection.lists.path}/$id');

/// The Family page's tools: gift ideas, packing lists and outing ideas,
/// all kept in Lists.
class FamilyToolsCard extends ConsumerWidget {
  const FamilyToolsCard({super.key});

  static const title = 'Family tools';
  static const giftsLabel = 'Birthdays & gifts';
  static const giftsHelp = 'Gift ideas for birthdays and holidays';
  static const outingsLabel = 'Family outing ideas';
  static const outingsHelp = 'Places to go and things to do together';
  static const packingLabel = 'Packing lists';
  static const packingHelp = 'For activities and trips';
  static const newPacking = 'New packing list';
  static const newPackingName = 'Packing list';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(listsProvider).value ?? const <ListRecord>[];
    final seasons = ref.watch(allActivitiesProvider).value ?? const <ActivityRecord>[];
    final packing = [
      for (final l in lists)
        if (l.listType == ListType.packing) l,
    ];
    final muted = PlannerColors.of(context).mutedText;
    final repo = ref.read(listRepositoryProvider);

    Future<void> openFamilyList(ListType type) async {
      final id = await repo.familyList(type);
      if (context.mounted) openList(context, id);
    }

    Future<void> addPacking() async {
      final name = await askForName(
        context,
        title: newPacking,
        initial: newPackingName,
        action: 'Create',
      );
      if (name == null || name.trim().isEmpty) return;
      final id = await repo.addList(name, type: ListType.packing);
      if (context.mounted) openList(context, id);
    }

    return PlannerCard(
      title: title,
      icon: Icons.handyman_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.card_giftcard),
            title: const Text(giftsLabel),
            subtitle: const Text(giftsHelp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(openFamilyList(ListType.giftIdeas)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.park_outlined),
            title: const Text(outingsLabel),
            subtitle: const Text(outingsHelp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(openFamilyList(ListType.outingIdeas)),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.luggage_outlined),
            title: Text(packingLabel),
            subtitle: Text(packingHelp),
          ),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xl),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final l in packing)
                  Tooltip(
                    message: _usedBy(l, seasons),
                    child: ActionChip(
                      avatar: const Icon(Icons.luggage_outlined, size: AppSizes.iconSm),
                      label: Text(l.name),
                      onPressed: () => openList(context, l.id),
                    ),
                  ),
                ActionChip(
                  avatar: Icon(Icons.add, size: AppSizes.iconSm, color: muted),
                  label: const Text(newPacking),
                  onPressed: () => unawaited(addPacking()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "For Baseball, Soccer" when seasons take the list along.
  static String _usedBy(ListRecord list, List<ActivityRecord> seasons) {
    final names = {
      for (final s in seasons)
        if (s.packingListId == list.id) s.name,
    };
    return names.isEmpty ? list.name : 'For ${names.join(', ')}';
  }
}

/// School information per child: grade, school, teacher, room, hours and
/// the school's phone. Only people with school details show; Add picks
/// someone else.
class SchoolInfoCard extends ConsumerWidget {
  const SchoolInfoCard({super.key});

  static const title = 'School';
  static const addLabel = 'Add';
  static const empty = 'Add a grade, school and teacher for each child.';

  /// Whether [m] has any school details.
  static bool hasSchool(FamilyMemberRecord m) =>
      (m.grade ?? '').isNotEmpty || (m.school ?? '').isNotEmpty || !(m.schoolInfo?.isEmpty ?? true);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[];
    final kids = members.where(hasSchool).toList();
    final others = members.where((m) => !hasSchool(m)).toList();
    return PlannerCard(
      title: title,
      icon: Icons.backpack_outlined,
      action: others.isEmpty
          ? null
          : PlannerCardAction(
              label: addLabel,
              onPressed: () async {
                final picked = others.length == 1 ? others.first : await _pick(context, others);
                if (picked != null && context.mounted) {
                  await showSchoolEditor(context, picked);
                }
              },
            ),
      child: kids.isEmpty
          ? const Text(empty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final m in kids) SchoolTile(member: m)],
            ),
    );
  }

  static Future<FamilyMemberRecord?> _pick(BuildContext context, List<FamilyMemberRecord> people) =>
      showDialog<FamilyMemberRecord>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('School information for'),
          children: [
            for (final m in people)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(m),
                child: Row(
                  children: [
                    MemberAvatar.of(m, size: AppSizes.iconLg),
                    const SizedBox(width: AppSpacing.md),
                    Text(m.name),
                  ],
                ),
              ),
          ],
        ),
      );
}

/// One child's school details; tap to edit.
class SchoolTile extends StatelessWidget {
  const SchoolTile({required this.member, super.key});

  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final info = member.schoolInfo ?? const SchoolInfo();
    final lines = [
      [member.grade, member.school].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
      [
        if (info.teacher.isNotEmpty) 'Teacher: ${info.teacher}',
        if (info.room.isNotEmpty) 'Room ${info.room}',
      ].join(' · '),
      if (info.hours.isNotEmpty) 'Hours: ${info.hours}',
      if (info.notes.isNotEmpty) info.notes,
    ].where((l) => l.isNotEmpty);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: () => unawaited(showSchoolEditor(context, member)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MemberAvatar.of(member, size: AppSizes.iconLg),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name, style: theme.textTheme.titleSmall),
                  for (final line in lines)
                    Text(line, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ],
              ),
            ),
            if (info.phone.isNotEmpty)
              IconButton(
                tooltip: 'Copy school phone ${info.phone}',
                icon: const Icon(Icons.phone_outlined, size: AppSizes.iconSm),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: info.phone));
                  if (context.mounted) {
                    ScaffoldMessenger.maybeOf(context)
                        ?.showSnackBar(const SnackBar(content: Text('Phone number copied.')));
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Edits [member]'s grade, school and school details.
Future<void> showSchoolEditor(BuildContext context, FamilyMemberRecord member) => showDialog<void>(
  context: context,
  builder: (_) => SchoolEditor(member: member),
);

class SchoolEditor extends ConsumerStatefulWidget {
  const SchoolEditor({required this.member, super.key});

  final FamilyMemberRecord member;

  static const gradeLabel = 'Grade';
  static const schoolLabel = 'School';
  static const teacherLabel = 'Teacher';
  static const roomLabel = 'Room';
  static const hoursLabel = 'School hours';
  static const phoneLabel = 'School phone';
  static const notesLabel = 'Notes';

  @override
  ConsumerState<SchoolEditor> createState() => _SchoolEditorState();
}

class _SchoolEditorState extends ConsumerState<SchoolEditor> {
  late final FamilyMemberRecord _m = widget.member;
  late final SchoolInfo _info = _m.schoolInfo ?? const SchoolInfo();
  late final _grade = TextEditingController(text: _m.grade ?? '');
  late final _school = TextEditingController(text: _m.school ?? '');
  late final _teacher = TextEditingController(text: _info.teacher);
  late final _room = TextEditingController(text: _info.room);
  late final _hours = TextEditingController(text: _info.hours);
  late final _phone = TextEditingController(text: _info.phone);
  late final _notes = TextEditingController(text: _info.notes);
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_grade, _school, _teacher, _room, _hours, _phone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(familyRepositoryProvider)
        .setSchool(
          _m.id,
          grade: _grade.text,
          school: _school.text,
          info: SchoolInfo(
            teacher: _teacher.text.trim(),
            room: _room.text.trim(),
            phone: _phone.text.trim(),
            hours: _hours.text.trim(),
            notes: _notes.text.trim(),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    Widget field(
      TextEditingController c,
      String label, {
      String? hint,
      TextInputType? keyboard,
      int maxLines = 1,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
    return AlertDialog(
      title: Text('School: ${_m.name}'),
      content: SizedBox(
        width: AppSizes.readableWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field(_grade, SchoolEditor.gradeLabel, hint: '4th grade'),
              field(_school, SchoolEditor.schoolLabel),
              field(_teacher, SchoolEditor.teacherLabel),
              field(_room, SchoolEditor.roomLabel),
              field(_hours, SchoolEditor.hoursLabel, hint: '8:15 – 3:05'),
              field(_phone, SchoolEditor.phoneLabel, keyboard: TextInputType.phone),
              field(_notes, SchoolEditor.notesLabel, maxLines: 3),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: _saving ? null : () => unawaited(_save()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
