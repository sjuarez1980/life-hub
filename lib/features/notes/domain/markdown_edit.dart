import 'package:flutter/services.dart';

/// The formatting toolbar's changes to markdown text, and a plain-text
/// snippet for the notes list.
abstract final class MarkdownEdit {
  /// Wraps the selection in [marker] ("**" bold, "_" italic), or unwraps it
  /// when it is already wrapped. With nothing selected, puts a pair of
  /// markers at the cursor with the cursor between them.
  static TextEditingValue toggleWrap(TextEditingValue value, String marker) {
    final text = value.text;
    final sel = _selection(value);
    final start = sel.start;
    final end = sel.end;
    final m = marker.length;
    final before = start >= m ? text.substring(start - m, start) : '';
    final after = end + m <= text.length ? text.substring(end, end + m) : '';
    if (before == marker && after == marker) {
      return TextEditingValue(
        text: text
            .replaceRange(end, end + m, '')
            .replaceRange(start - m, start, ''),
        selection: TextSelection(baseOffset: start - m, extentOffset: end - m),
      );
    }
    final selected = text.substring(start, end);
    return TextEditingValue(
      text: text.replaceRange(start, end, '$marker$selected$marker'),
      selection: TextSelection(baseOffset: start + m, extentOffset: end + m),
    );
  }

  /// Adds [prefix] ("# " heading, "- " bullet, "- [ ] " checklist) to
  /// every line in the selection, or removes it when all of them have it.
  static TextEditingValue toggleLinePrefix(
    TextEditingValue value,
    String prefix,
  ) {
    final text = value.text;
    final sel = _selection(value);
    final first = sel.start == 0
        ? 0
        : text.lastIndexOf('\n', sel.start - 1) + 1;
    var last = text.indexOf('\n', sel.end);
    if (last < 0) last = text.length;
    final lines = text.substring(first, last).split('\n');
    final remove = lines.every((l) => l.startsWith(prefix));
    final changed = [
      for (final l in lines)
        remove ? l.substring(prefix.length) : _swapPrefix(l, prefix),
    ].join('\n');
    final delta = changed.length - (last - first);
    // How much the first line grew or shrank: the cursor moves with it.
    final firstDelta = remove
        ? -prefix.length
        : _swapPrefix(lines.first, prefix).length - lines.first.length;
    return TextEditingValue(
      text: text.replaceRange(first, last, changed),
      selection: TextSelection(
        baseOffset: (sel.start + firstDelta).clamp(
          first,
          first + changed.length,
        ),
        extentOffset: (sel.end + delta).clamp(first, first + changed.length),
      ),
    );
  }

  /// Line starts the toolbar can add; a line gets one at a time.
  static const _linePrefixes = ['- [ ] ', '- [x] ', '# ', '- '];

  static String _swapPrefix(String line, String prefix) {
    for (final p in _linePrefixes) {
      if (line.startsWith(p)) return '$prefix${line.substring(p.length)}';
    }
    return '$prefix$line';
  }

  static TextSelection _selection(TextEditingValue value) {
    final s = value.selection;
    if (!s.isValid) return TextSelection.collapsed(offset: value.text.length);
    return TextSelection(baseOffset: s.start, extentOffset: s.end);
  }

  /// The text without markdown marks, on one line, for the notes list.
  static String snippet(String? markdown, {int maxLength = 140}) {
    if (markdown == null) return '';
    final lines = [
      for (final raw in markdown.split('\n'))
        raw
            .replaceFirst(RegExp(r'^\s*#{1,6}\s+'), '')
            .replaceFirst(RegExp(r'^\s*[-*+]\s+\[[ xX]\]\s+'), '')
            .replaceFirst(RegExp(r'^\s*[-*+]\s+'), '')
            .replaceFirst(RegExp(r'^\s*>\s?'), '')
            .replaceAll(RegExp(r'\*\*|__|\*|`|~~'), '')
            .replaceAllMapped(
              RegExp(r'(^|\W)_(\S.*?\S|\S)_(?=\W|$)'),
              (m) => '${m[1]}${m[2]}',
            )
            .replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m[1]!)
            .trim(),
    ];
    final text = lines.where((l) => l.isNotEmpty).join(' ');
    return text.length <= maxLength
        ? text
        : '${text.substring(0, maxLength - 1).trimRight()}…';
  }
}
