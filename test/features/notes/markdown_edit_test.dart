import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/features/notes/domain/markdown_edit.dart';

TextEditingValue v(String text, int start, [int? end]) => TextEditingValue(
  text: text,
  selection: TextSelection(baseOffset: start, extentOffset: end ?? start),
);

void main() {
  group('bold and italic', () {
    test('wrap the selection and keep it selected', () {
      final r = MarkdownEdit.toggleWrap(v('Call the plumber', 9, 16), '**');
      expect(r.text, 'Call the **plumber**');
      expect(r.selection.textInside(r.text), 'plumber');
    });

    test('unwrap when already wrapped', () {
      final r = MarkdownEdit.toggleWrap(
        v('Call the **plumber**', 11, 18),
        '**',
      );
      expect(r.text, 'Call the plumber');
      expect(r.selection.textInside(r.text), 'plumber');
    });

    test('with nothing selected, the cursor goes between a pair', () {
      final r = MarkdownEdit.toggleWrap(v('Note: ', 6), '_');
      expect(r.text, 'Note: __');
      expect(r.selection.baseOffset, 7);
    });

    test('a field that was never focused adds at the end', () {
      final r = MarkdownEdit.toggleWrap(
        const TextEditingValue(text: 'Hi '),
        '**',
      );
      expect(r.text, 'Hi ****');
    });
  });

  group('line starts', () {
    test('a heading goes on the line with the cursor', () {
      final r = MarkdownEdit.toggleLinePrefix(v('Groceries\nMilk', 3), '# ');
      expect(r.text, '# Groceries\nMilk');
      expect(r.selection.baseOffset, 5);
    });

    test('every selected line becomes a bullet, and back', () {
      final on = MarkdownEdit.toggleLinePrefix(
        v('Milk\nEggs\nBread', 0, 14),
        '- ',
      );
      expect(on.text, '- Milk\n- Eggs\n- Bread');
      final off = MarkdownEdit.toggleLinePrefix(
        v(on.text, 0, on.text.length),
        '- ',
      );
      expect(off.text, 'Milk\nEggs\nBread');
    });

    test('a bullet turns into a checklist item, not both', () {
      final r = MarkdownEdit.toggleLinePrefix(v('- Milk', 3), '- [ ] ');
      expect(r.text, '- [ ] Milk');
    });
  });

  test('the snippet drops markdown marks', () {
    expect(
      MarkdownEdit.snippet(
        '# Plumber\n- [ ] Call **Joe** at _noon_\n- Bring [quote](https://x.y)',
      ),
      'Plumber Call Joe at noon Bring quote',
    );
    expect(MarkdownEdit.snippet(null), '');
    expect(
      MarkdownEdit.snippet('snake_case_name stays'),
      'snake_case_name stays',
    );
    final long = MarkdownEdit.snippet('word ' * 100, maxLength: 20);
    expect(long.length, lessThanOrEqualTo(20));
    expect(long, endsWith('…'));
  });
}
