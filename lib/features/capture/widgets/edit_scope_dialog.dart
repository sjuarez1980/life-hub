import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Asks which occurrences of a repeating event a change applies to.
/// [action] is "Change" or "Delete". Null when dismissed.
Future<EditScope?> askEditScope(
  BuildContext context, {
  required String action,
}) => showDialog<EditScope>(
  context: context,
  builder: (context) => SimpleDialog(
    title: Text('$action a repeating event'),
    children: [
      for (final scope in EditScope.values)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(scope),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text(scope.label),
          ),
        ),
    ],
  ),
);
