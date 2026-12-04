import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';

void main() {
  test('starts expanded when nothing is saved', () {
    expect(SideMenuController(InMemorySideMenuStore()).collapsed, isFalse);
  });

  test('starts with the saved choice', () {
    final store = InMemorySideMenuStore(collapsed: true);
    expect(SideMenuController(store).collapsed, isTrue);
  });

  test('toggle flips, saves and notifies', () {
    final store = InMemorySideMenuStore();
    final controller = SideMenuController(store);
    var notified = 0;
    controller.addListener(() => notified++);

    controller.toggle();
    expect(controller.collapsed, isTrue);
    expect(store.collapsed, isTrue);

    controller.toggle();
    expect(controller.collapsed, isFalse);
    expect(store.collapsed, isFalse);
    expect(notified, 2);
  });
}
