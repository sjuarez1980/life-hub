import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The theme color a member chose, or null.
Color? memberColor(BuildContext context, String? color) {
  final category = color == null
      ? null
      : PlannerCategory.values.asNameMap()[color];
  return category == null ? null : PlannerColors.of(context).category(category);
}

/// "CJ" for "Corbin James", "C" for "Corbin".
String memberInitials(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  final first = words.first.characters.first;
  return words.length == 1
      ? first.toUpperCase()
      : '$first${words.last.characters.first}'.toUpperCase();
}

/// A member's photo in a circle, or their initials, ringed in their color.
/// [preview] shows picked bytes before they are saved.
class MemberAvatar extends ConsumerWidget {
  const MemberAvatar({
    required this.name,
    this.memberId,
    this.photo = '',
    this.color,
    this.size = AppSizes.familyAvatar,
    this.preview,
    super.key,
  });

  /// Builds one from a saved member.
  MemberAvatar.of(
    FamilyMemberRecord member, {
    double size = AppSizes.familyAvatar,
    Key? key,
  }) : this(
         name: member.name,
         memberId: member.id,
         photo: member.photo,
         color: member.color,
         size: size,
         key: key,
       );

  final String name;
  final String? memberId;
  final String photo;
  final String? color;
  final double size;
  final Uint8List? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final id = memberId;
    final bytes =
        preview ??
        (id == null || photo.isEmpty
            ? null
            : ref.watch(familyPhotoProvider((id, photo))).value);
    final ring = memberColor(context, color) ?? scheme.outlineVariant;
    return Semantics(
      label: bytes == null ? null : 'Photo of $name',
      image: bytes != null,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surfaceContainerHighest,
          border: Border.all(
            color: ring,
            width: size >= AppSizes.familyAvatar ? 3 : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        child: bytes == null
            ? Text(
                memberInitials(name),
                style: TextStyle(
                  fontSize: size * 0.36,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
                textScaler: TextScaler.noScaling,
              )
            : Image.memory(
                bytes,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(Icons.person, size: size * 0.5),
              ),
      ),
    );
  }
}
