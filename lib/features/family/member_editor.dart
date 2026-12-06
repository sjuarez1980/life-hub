import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/data/family_repository.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the profile editor: a new person when [member] is null. Returns
/// the person's id once saved, or null when closed or deleted.
Future<String?> showMemberEditor(
  BuildContext context, {
  FamilyMemberRecord? member,
}) => showAdaptiveEditor<String>(
  context,
  builder: (_) => MemberEditor(member: member),
);

/// A person's basic details: photo, name, nickname, birthday, grade,
/// school and color. Activities, contacts and notes have their own tabs.
class MemberEditor extends ConsumerStatefulWidget {
  const MemberEditor({this.member, super.key});

  final FamilyMemberRecord? member;

  static const newTitle = 'Add family member';
  static const editTitle = 'Edit profile';
  static const nameRequired = 'Give them a name.';
  static const addPhoto = 'Add photo';
  static const changePhoto = 'Change photo';
  static const removePhoto = 'Remove photo';
  static const showAgeLabel = 'Show age';
  static const showAgeHelp = 'Worked out from the birthday; never stored.';
  static const reminderLabel = 'Birthday reminder';

  /// Minutes before 9 AM on the birthday.
  static const reminderChoices = {
    0: 'On the day',
    1440: '1 day before',
    10080: '1 week before',
  };
  static const deleteTitle = 'Delete this profile?';
  static const deleteMessage =
      'Their details, photo and contacts are removed on every device. '
      'Tasks and events for them stay, for no one.';

  @override
  ConsumerState<MemberEditor> createState() => _MemberEditorState();
}

class _MemberEditorState extends ConsumerState<MemberEditor> {
  late final TextEditingController _name;
  late final TextEditingController _nickname;
  late final TextEditingController _grade;
  late final TextEditingController _school;
  late LocalDate? _birthday;
  late bool _showAge;
  late String? _color;
  late int? _reminder;

  /// A newly picked photo (saved with the profile), or a removal.
  ({String name, Uint8List bytes})? _newPhoto;
  bool _removePhoto = false;

  String? _nameError;
  bool _saving = false;
  late final List<Object?> _initial;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _name = TextEditingController(text: m?.name ?? '');
    _nickname = TextEditingController(text: m?.nickname ?? '');
    _grade = TextEditingController(text: m?.grade ?? '');
    _school = TextEditingController(text: m?.school ?? '');
    _birthday = m?.birthday;
    _showAge = m?.showAge ?? false;
    _color = m?.color;
    _reminder = m?.birthdayReminder;
    _initial = _snapshot();
    for (final c in [_name, _nickname, _grade, _school]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _nickname, _grade, _school]) {
      c.dispose();
    }
    super.dispose();
  }

  List<Object?> _snapshot() => [
    _name.text.trim(),
    _nickname.text.trim(),
    _grade.text.trim(),
    _school.text.trim(),
    _birthday,
    _showAge,
    _color,
    _reminder,
    _newPhoto?.name,
    _removePhoto,
  ];

  bool get _dirty {
    final now = _snapshot();
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _initial[i]) return true;
    }
    return false;
  }

  static String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _pickPhoto() async {
    final picked = await ref.read(noteFilePickerProvider)(image: true);
    if (picked == null || !mounted) return;
    if (picked.bytes.length > FamilyRepository.maxPhotoBytes) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Photos can be up to 5 MB.')),
      );
      return;
    }
    setState(() {
      _newPhoto = (name: picked.name, bytes: picked.bytes);
      _removePhoto = false;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    setState(
      () => _nameError = name.isEmpty ? MemberEditor.nameRequired : null,
    );
    if (_nameError != null) return;
    final repo = ref.read(familyRepositoryProvider);
    final values = FamilyMembersCompanion(
      name: Value(name),
      nickname: Value(_text(_nickname)),
      grade: Value(_text(_grade)),
      school: Value(_text(_school)),
      birthday: Value(_birthday),
      showAge: Value(_birthday != null && _showAge),
      color: Value(_color),
      birthdayReminder: Value(_birthday == null ? null : _reminder),
    );
    setState(() => _saving = true);
    try {
      final existing = widget.member;
      final id = existing == null ? await repo.add(values) : existing.id;
      if (existing != null) await repo.edit(id, values);
      final photo = _newPhoto;
      if (photo != null) {
        await repo.setPhoto(id, fileName: photo.name, bytes: photo.bytes);
      } else if (_removePhoto) {
        await repo.clearPhoto(id);
      }
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDelete(
      context,
      title: MemberEditor.deleteTitle,
      message: MemberEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(familyRepositoryProvider).delete(widget.member!.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final hasPhoto =
        _newPhoto != null ||
        (!_removePhoto && (member?.photo ?? '').isNotEmpty);
    return EditorFrame(
      title: member == null ? MemberEditor.newTitle : MemberEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: member == null ? null : _delete,
      children: [
        Row(
          children: [
            MemberAvatar(
              name: _name.text.trim().isEmpty ? '?' : _name.text,
              memberId: _removePhoto ? null : member?.id,
              photo: _removePhoto ? '' : member?.photo ?? '',
              color: _color,
              size: AppSizes.familyAvatarLarge,
              preview: _newPhoto?.bytes,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickPhoto,
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      hasPhoto
                          ? MemberEditor.changePhoto
                          : MemberEditor.addPhoto,
                    ),
                  ),
                  if (hasPhoto)
                    TextButton(
                      onPressed: () => setState(() {
                        _newPhoto = null;
                        _removePhoto = true;
                      }),
                      child: const Text(MemberEditor.removePhoto),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _name,
          autofocus: member == null,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Name',
            errorText: _nameError,
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _nickname,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nickname',
            hintText: 'What the family calls them',
            counterText: '',
          ),
        ),
        DateField(
          label: 'Birthday',
          icon: Icons.cake_outlined,
          value: _birthday,
          firstYear: 1900,
          onChanged: (d) => setState(() => _birthday = d),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.numbers),
          title: const Text(MemberEditor.showAgeLabel),
          subtitle: const Text(MemberEditor.showAgeHelp),
          value: _birthday != null && _showAge,
          onChanged: _birthday == null
              ? null
              : (v) => setState(() => _showAge = v),
        ),
        DropdownButtonFormField<int?>(
          initialValue: _birthday == null ? null : _reminder,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: MemberEditor.reminderLabel,
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            for (final MapEntry(:key, :value)
                in MemberEditor.reminderChoices.entries)
              DropdownMenuItem(value: key, child: Text(value)),
          ],
          onChanged: _birthday == null
              ? null
              : (v) => setState(() => _reminder = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _grade,
          maxLength: 50,
          decoration: const InputDecoration(
            labelText: 'Grade',
            hintText: '4th, Senior',
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _school,
          maxLength: 200,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'School or work',
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const FieldLabel('Color'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: const Text('None'),
              selected: _color == null,
              onSelected: (_) => setState(() => _color = null),
            ),
            for (final c in PlannerCategory.values)
              ChoiceChip(
                avatar: ExcludeSemantics(child: CategoryDot(c)),
                label: Text(c.label),
                selected: _color == c.name,
                onSelected: (_) => setState(() => _color = c.name),
              ),
          ],
        ),
      ],
    );
  }
}
