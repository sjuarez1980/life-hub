import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/capture/domain/repeat_choice.dart';
import 'package:life_hub/features/settings/domain/settings_options.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Shared formatting for the editors.
abstract final class EditorFormat {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// How dates are written: the planner's date format setting (the app
  /// keeps it up to date).
  static DateOrder dateOrder = DateOrder.mdy;

  /// "Fri, Dec 4, 2026" (or "Fri, 4 Dec 2026", "Fri, 2026-12-04").
  static String date(LocalDate d) =>
      '${_weekdays[d.weekday - 1]}, ${dateOrder.format(d)}';

  /// "HH:MM" from a picked time.
  static String hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static TimeOfDay? parseTime(String? hhmm) {
    if (hhmm == null) return null;
    final parts = hhmm.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  /// "9:30 AM" (or the device's 24-hour style).
  static String time(BuildContext context, String hhmm) {
    final t = parseTime(hhmm);
    return t == null
        ? hhmm
        : MaterialLocalizations.of(context).formatTimeOfDay(t);
  }
}

/// A row that shows a value and opens a picker when tapped, with a clear
/// button when it has a value and [onClear] is given.
class PickerRow extends StatelessWidget {
  const PickerRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  final IconData icon;
  final String label;

  /// Null shows "None".
  final String? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        error ?? value ?? 'None',
        style: error == null
            ? null
            : TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      onTap: onTap,
      trailing: value != null && onClear != null && enabled
          ? IconButton(
              tooltip: 'Clear $label',
              icon: const Icon(Icons.clear),
              onPressed: onClear,
            )
          : null,
    );
  }
}

/// A date, picked from a calendar.
class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon = Icons.event_outlined,
    this.clearable = true,
    this.errorText,
    this.firstYear = 2000,
    super.key,
  });

  final String label;

  /// The earliest year the calendar offers (birthdays go further back).
  final int firstYear;
  final LocalDate? value;
  final ValueChanged<LocalDate?> onChanged;
  final IconData icon;
  final bool clearable;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final current = value;
    return PickerRow(
      icon: icon,
      label: label,
      value: current == null ? null : EditorFormat.date(current),
      errorText: errorText,
      onClear: clearable ? () => onChanged(null) : null,
      onTap: () async {
        final initial = current ?? LocalDate.today();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime(initial.year, initial.month, initial.day),
          firstDate: DateTime(firstYear),
          lastDate: DateTime(2100, 12, 31),
        );
        if (picked != null) onChanged(LocalDate.fromDateTime(picked));
      },
    );
  }
}

/// A wall-clock time "HH:MM", picked with the time picker.
class TimeField extends StatelessWidget {
  const TimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final current = value;
    return PickerRow(
      icon: Icons.schedule,
      label: label,
      value: current == null ? null : EditorFormat.time(context, current),
      enabled: enabled,
      errorText: errorText,
      onClear: () => onChanged(null),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime:
              EditorFormat.parseTime(current) ??
              const TimeOfDay(hour: 9, minute: 0),
        );
        if (picked != null) onChanged(EditorFormat.hhmm(picked));
      },
    );
  }
}

/// A heading above a group of fields.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// Picks one category (or none), each shown with its color.
class CategoryPicker extends ConsumerWidget {
  const CategoryPicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  static const none = 'No category';

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories =
        ref.watch(categoriesProvider).value ?? const <CategoryRecord>[];
    final colors = PlannerCategory.values.asNameMap();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FieldLabel('Category'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: const Text(none),
              selected: value == null,
              onSelected: (_) => onChanged(null),
            ),
            for (final category in categories)
              ChoiceChip(
                avatar: colors[category.color] == null
                    ? null
                    // The chip's label already names it.
                    : ExcludeSemantics(
                        child: CategoryDot(colors[category.color]!),
                      ),
                label: Text(category.name),
                selected: value == category.id,
                onSelected: (_) => onChanged(category.id),
              ),
          ],
        ),
      ],
    );
  }
}

/// Picks any number of tags, and makes new ones in place.
class TagPicker extends ConsumerStatefulWidget {
  const TagPicker({required this.value, required this.onChanged, super.key});

  static const newTag = 'New tag';

  final List<String> value;
  final ValueChanged<List<String>> onChanged;

  @override
  ConsumerState<TagPicker> createState() => _TagPickerState();
}

class _TagPickerState extends ConsumerState<TagPicker> {
  final _name = TextEditingController();
  bool _adding = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _adding = false);
      return;
    }
    if (name.length > 60) {
      setState(() => _error = 'Use 60 characters or fewer.');
      return;
    }
    final tags = ref.read(tagsProvider).value ?? const <TagRecord>[];
    final same = tags
        .where((t) => t.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    final id = same?.id ?? await ref.read(tagRepositoryProvider).add(name);
    if (!widget.value.contains(id)) widget.onChanged([...widget.value, id]);
    _name.clear();
    if (mounted) {
      setState(() {
        _adding = false;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = ref.watch(tagsProvider).value ?? const <TagRecord>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FieldLabel('Tags'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final tag in tags)
              FilterChip(
                label: Text(tag.name),
                selected: widget.value.contains(tag.id),
                onSelected: (on) => widget.onChanged(
                  on
                      ? [...widget.value, tag.id]
                      : [...widget.value.where((t) => t != tag.id)],
                ),
              ),
            if (!_adding)
              ActionChip(
                avatar: const Icon(Icons.add),
                label: const Text(TagPicker.newTag),
                onPressed: () => setState(() => _adding = true),
              ),
          ],
        ),
        if (_adding)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Tag name',
                errorText: _error,
                suffixIcon: IconButton(
                  tooltip: 'Add tag',
                  icon: const Icon(Icons.check),
                  onPressed: _create,
                ),
              ),
              onSubmitted: (_) => _create(),
            ),
          ),
      ],
    );
  }
}

/// Shows how something repeats and opens [RepeatPickerDialog] to change it.
class RepeatField extends StatelessWidget {
  const RepeatField({
    required this.value,
    required this.start,
    required this.onChanged,
    super.key,
  });

  final RepeatChoice value;

  /// The first date (the due date or start date) the repeat counts from.
  final LocalDate start;
  final ValueChanged<RepeatChoice> onChanged;

  @override
  Widget build(BuildContext context) => PickerRow(
    icon: Icons.repeat,
    label: 'Repeats',
    value: value.describe(start),
    onTap: () async {
      final picked = await showDialog<RepeatChoice>(
        context: context,
        builder: (_) => RepeatPickerDialog(initial: value, start: start),
      );
      if (picked != null) onChanged(picked);
    },
  );
}

/// Picks a repeat: Never, Daily, Weekdays, Weekly on chosen days, Monthly
/// (on the date or the weekday), Yearly, or Custom (every N days, weeks,
/// months or years, ending never, on a date, or after a number of times).
class RepeatPickerDialog extends StatefulWidget {
  const RepeatPickerDialog({
    required this.initial,
    required this.start,
    super.key,
  });

  final RepeatChoice initial;
  final LocalDate start;

  @override
  State<RepeatPickerDialog> createState() => _RepeatPickerDialogState();
}

class _RepeatPickerDialogState extends State<RepeatPickerDialog> {
  late RepeatChoice _choice = widget.initial;
  late final _interval = TextEditingController(
    text: '${widget.initial.interval}',
  );
  late final _count = TextEditingController(text: '${widget.initial.count}');

  @override
  void dispose() {
    _interval.dispose();
    _count.dispose();
    super.dispose();
  }

  void _set(RepeatChoice choice) => setState(() => _choice = choice);

  Widget _weekdayChips() => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (var day = 1; day <= 7; day++)
        FilterChip(
          label: Text(RepeatChoice.dayNames[day - 1]),
          selected:
              (_choice.weekdays.isEmpty
                      ? {widget.start.weekday}
                      : _choice.weekdays)
                  .contains(day),
          onSelected: (on) {
            final days = {
              ...(_choice.weekdays.isEmpty
                  ? {widget.start.weekday}
                  : _choice.weekdays),
            };
            on ? days.add(day) : days.remove(day);
            // At least one day stays chosen.
            if (days.isNotEmpty) _set(_choice.copyWith(weekdays: days));
          },
        ),
    ],
  );

  Widget _monthlyMode() {
    final onDay = const RepeatChoice(kind: RepeatKind.monthly)
        .describe(widget.start);
    final onWeekday = const RepeatChoice(
      kind: RepeatKind.monthly,
      monthlyByWeekday: true,
    ).describe(widget.start);
    return SegmentedButton<bool>(
      segments: [
        ButtonSegment(
          value: false,
          label: Text(onDay.replaceFirst('Monthly ', '')),
        ),
        ButtonSegment(
          value: true,
          label: Text(onWeekday.replaceFirst('Monthly ', '')),
        ),
      ],
      selected: {_choice.monthlyByWeekday},
      onSelectionChanged: (s) =>
          _set(_choice.copyWith(monthlyByWeekday: s.first)),
    );
  }

  Widget _custom() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Text('Every'),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: AppSizes.minTouchTarget * 1.5,
            child: TextField(
              controller: _interval,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Number'),
              onChanged: (t) =>
                  _set(_choice.copyWith(interval: int.tryParse(t) ?? 0)),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          DropdownButton<RepeatUnit>(
            value: _choice.unit,
            onChanged: (u) => _set(_choice.copyWith(unit: u)),
            items: [
              for (final u in RepeatUnit.values)
                DropdownMenuItem(
                  value: u,
                  child: Text(_choice.interval == 1 ? u.label : '${u.label}s'),
                ),
            ],
          ),
        ],
      ),
      if (_choice.unit == RepeatUnit.week) ...[
        const SizedBox(height: AppSpacing.sm),
        _weekdayChips(),
      ],
      if (_choice.unit == RepeatUnit.month) ...[
        const SizedBox(height: AppSpacing.sm),
        _monthlyMode(),
      ],
      const FieldLabel('Ends'),
      SegmentedButton<RepeatEnd>(
        segments: const [
          ButtonSegment(value: RepeatEnd.never, label: Text('Never')),
          ButtonSegment(value: RepeatEnd.onDate, label: Text('On a date')),
          ButtonSegment(value: RepeatEnd.afterCount, label: Text('After')),
        ],
        selected: {_choice.end},
        onSelectionChanged: (s) => _set(_choice.copyWith(end: s.first)),
      ),
      if (_choice.end == RepeatEnd.onDate)
        DateField(
          label: 'Last date',
          value: _choice.until,
          clearable: false,
          onChanged: (d) => _set(_choice.copyWith(until: d)),
        ),
      if (_choice.end == RepeatEnd.afterCount)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: TextField(
            controller: _count,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Times',
              suffixText: 'times',
            ),
            onChanged: (t) =>
                _set(_choice.copyWith(count: int.tryParse(t) ?? 0)),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final problem = _choice.problem(widget.start);
    return AlertDialog(
      title: const Text('Repeat'),
      content: SizedBox(
        width: AppSizes.dialogMaxWidth,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final kind in RepeatKind.values)
                    ChoiceChip(
                      label: Text(kind.label),
                      selected: _choice.kind == kind,
                      onSelected: (_) => _set(_choice.copyWith(kind: kind)),
                    ),
                ],
              ),
              if (_choice.kind == RepeatKind.weekly) ...[
                const FieldLabel('On'),
                _weekdayChips(),
              ],
              if (_choice.kind == RepeatKind.monthly) ...[
                const FieldLabel('On'),
                _monthlyMode(),
              ],
              if (_choice.kind == RepeatKind.custom) ...[
                const SizedBox(height: AppSpacing.md),
                _custom(),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                problem ?? _choice.describe(widget.start),
                style: problem == null
                    ? Theme.of(context).textTheme.bodyMedium
                    : TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: problem == null
              ? () => Navigator.of(context).pop(_choice)
              : null,
          child: const Text('Done'),
        ),
      ],
    );
  }
}
