import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('shows title as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const SectionHeader('Errands'));
    expect(
      tester.getSemantics(find.text('Errands')),
      matchesSemantics(label: 'Errands', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('shows trailing widget', (tester) async {
    await pumpThemed(
      tester,
      SectionHeader(
        'Meals',
        trailing: TextButton(onPressed: () {}, child: const Text('Edit')),
      ),
    );
    expect(find.text('Edit'), findsOneWidget);
  });
}
