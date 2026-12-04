import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/layout/breakpoints.dart';

void main() {
  test('classifies widths into compact, medium and expanded', () {
    expect(Breakpoints.of(0), WindowSize.compact);
    expect(Breakpoints.of(599.9), WindowSize.compact);
    expect(Breakpoints.of(600), WindowSize.medium);
    expect(Breakpoints.of(839.9), WindowSize.medium);
    expect(Breakpoints.of(840), WindowSize.expanded);
    expect(Breakpoints.of(1920), WindowSize.expanded);
  });
}
