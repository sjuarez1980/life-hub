import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// A text field that saves what is typed: shortly after typing stops, when
/// it loses focus, and when it goes away. Shows changes made elsewhere
/// (another device) while it isn't being edited.
class SavedTextField extends StatefulWidget {
  const SavedTextField({
    required this.value,
    required this.onSave,
    this.label,
    this.hint,
    this.maxLines = 1,
    this.dense = false,
    super.key,
  });

  /// How long typing must pause before saving.
  static const saveDelay = Duration(milliseconds: 600);

  final String value;
  final void Function(String text) onSave;
  final String? label;
  final String? hint;
  final int? maxLines;
  final bool dense;

  @override
  State<SavedTextField> createState() => _SavedTextFieldState();
}

class _SavedTextFieldState extends State<SavedTextField> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  Timer? _timer;
  late String _saved = widget.value;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _save();
    });
  }

  @override
  void didUpdateWidget(SavedTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && !_focus.hasFocus && _timer == null) {
      _controller.text = widget.value;
      _saved = widget.value;
    }
  }

  void _save() {
    _timer?.cancel();
    _timer = null;
    final text = _controller.text;
    if (text.trim() == _saved.trim()) return;
    _saved = text;
    widget.onSave(text);
  }

  @override
  void dispose() {
    _save();
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    maxLines: widget.maxLines,
    minLines: 1,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      isDense: widget.dense,
    ),
    onChanged: (_) {
      _timer?.cancel();
      _timer = Timer(SavedTextField.saveDelay, _save);
    },
    onSubmitted: (_) => _save(),
  );
}
