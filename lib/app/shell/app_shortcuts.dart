import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keyboard shortcuts: Ctrl+K (Cmd+K on Mac) for search, N for a new item.
///
/// Listens to the keyboard globally rather than through the focus tree, so
/// the shortcuts work no matter which widget (if any) has focus. The
/// single-key N shortcut is ignored while a text field has focus, so typing
/// the letter n still works.
class AppShortcuts extends StatefulWidget {
  const AppShortcuts({
    super.key,
    required this.onSearch,
    required this.onNewItem,
    required this.child,
    this.enabled = true,
  });

  final VoidCallback onSearch;
  final VoidCallback onNewItem;
  final bool enabled;
  final Widget child;

  @override
  State<AppShortcuts> createState() => _AppShortcutsState();
}

class _AppShortcutsState extends State<AppShortcuts> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// Returns true when the key was used, so nothing else (including the
  /// browser's own Ctrl+K) acts on it.
  bool _onKey(KeyEvent event) {
    if (!widget.enabled || event is! KeyDownEvent) return false;
    final keyboard = HardwareKeyboard.instance;
    final command = keyboard.isControlPressed || keyboard.isMetaPressed;
    final otherModifier = keyboard.isAltPressed || keyboard.isShiftPressed;

    if (event.logicalKey == LogicalKeyboardKey.keyK &&
        command &&
        !otherModifier) {
      widget.onSearch();
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyN &&
        !command &&
        !otherModifier &&
        !_isTyping()) {
      widget.onNewItem();
      return true;
    }
    return false;
  }

  static bool _isTyping() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    if (focused.widget is EditableText) return true;
    return focused.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
