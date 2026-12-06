import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/features/dashboard/domain/dashboard_layout.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const groceries = QuickLink(id: 'l1', label: 'Groceries', icon: 'cart', target: '/lists/g1');
  const notes = QuickLink(id: 'l2', label: 'Notes', icon: 'note', target: '/notes');

  group('DashboardLayout', () {
    test('defaults: every card shown in the standard order, no links', () {
      const layout = DashboardLayout();
      expect(layout.visible, DashboardCard.values);
      expect(layout.quickLinks, isEmpty);
      expect(DashboardLayout.fromJson(null), layout);
      expect(DashboardLayout.fromJson('nonsense'), layout);
    });

    test('JSON round trip keeps order, hidden cards and links', () {
      final layout = const DashboardLayout()
          .moveCard(DashboardCard.values.length - 1, 0)
          .withVisible(DashboardCard.grocery, false)
          .withQuickLinks([groceries, notes]);
      final back = DashboardLayout.fromJson(layout.toJson());
      expect(back, layout);
      expect(back.order.first, DashboardCard.quickLinks);
      expect(back.isVisible(DashboardCard.grocery), isFalse);
      expect(back.visible, isNot(contains(DashboardCard.grocery)));
      expect(layout.toJson()['cards'], contains(equals({'id': 'quick_links', 'visible': true})));
    });

    test('family members left off the Family Hub card are kept and survive changes', () {
      final layout = const DashboardLayout()
          .withMemberShown('person000000002', false)
          .withMemberShown('person000000001', false)
          .withMemberShown('person000000002', true);
      expect(layout.hiddenMembers, {'person000000001'});
      expect(layout.showsMember('person000000001'), isFalse);
      // Someone never mentioned (added later) shows.
      expect(layout.showsMember('person000000003'), isTrue);
      expect(layout.toJson()['hidden_members'], ['person000000001']);
      expect(DashboardLayout.fromJson(layout.toJson()), layout);
      // Other changes and Reset keep the choice.
      final changed = layout
          .withVisible(DashboardCard.grocery, false)
          .moveCard(0, 2)
          .withQuickLinks([groceries])
          .resetCards();
      expect(changed.hiddenMembers, {'person000000001'});
      expect(
        DashboardLayout.fromJson({
          'hidden_members': ['person000000001', 7, null],
        }).hiddenMembers,
        {'person000000001'},
      );
    });

    test('unknown or repeated cards are ignored and missing ones are added, shown', () {
      final layout = DashboardLayout.fromJson({
        'cards': [
          {'id': 'focus', 'visible': false},
          {'id': 'workout', 'visible': true},
          {'id': 'focus', 'visible': true},
          'junk',
        ],
      });
      expect(layout.order.first, DashboardCard.focus);
      expect(layout.order, hasLength(DashboardCard.values.length));
      expect(layout.order.toSet(), DashboardCard.values.toSet());
      expect(layout.hidden, {DashboardCard.focus});
    });

    test('bad or repeated links are dropped', () {
      final layout = DashboardLayout.fromJson({
        'quick_links': [
          groceries.toJson(),
          {'id': 'x', 'label': 'Web', 'icon': 'star', 'target': 'https://example.com'},
          {'id': 'y', 'label': '', 'icon': 'star', 'target': '/notes'},
          {'id': 'l1', 'label': 'Again', 'icon': 'star', 'target': '/notes'},
          {'id': 'z', 'label': 'Odd icon', 'icon': 'no-such-icon', 'target': '/notes'},
        ],
      });
      expect(layout.quickLinks.map((l) => l.id), ['l1', 'z']);
      expect(QuickLinkIcons.of(layout.quickLinks.last.icon), QuickLinkIcons.of('star'));
    });

    test('moveCard counts the target after removal, as reordering reports it', () {
      final moved = const DashboardLayout().moveCard(0, 2);
      expect(moved.order.take(3), [
        DashboardCard.focus,
        DashboardCard.thisWeek,
        DashboardCard.calendar,
      ]);
      expect(const DashboardLayout().moveCard(0, 99).order.last, DashboardCard.calendar);
    });

    test('hiding and showing again', () {
      final hidden = const DashboardLayout().withVisible(DashboardCard.calendar, false);
      expect(hidden.visible.first, DashboardCard.focus);
      expect(hidden.withVisible(DashboardCard.calendar, true), const DashboardLayout());
    });

    test('at most twelve links are kept', () {
      final many = [
        for (var i = 0; i < 20; i++)
          QuickLink(id: 'l$i', label: 'L$i', icon: 'star', target: '/notes'),
      ];
      expect(
        const DashboardLayout().withQuickLinks(many).quickLinks,
        hasLength(DashboardLayout.maxQuickLinks),
      );
    });

    test('resetCards restores the cards but keeps the links', () {
      final layout = const DashboardLayout()
          .moveCard(3, 0)
          .withVisible(DashboardCard.focus, false)
          .withQuickLinks([notes]);
      expect(layout.resetCards(), const DashboardLayout(quickLinks: [notes]));
    });
  });

  group('DashboardCard', () {
    test('wire names read back', () {
      for (final c in DashboardCard.values) {
        expect(DashboardCard.fromWire(c.wire), c);
      }
      expect(DashboardCard.fromWire('workout'), isNull);
      expect(DashboardCard.fromWire(3), isNull);
    });
  });

  group('QuickLink', () {
    test('copyWith and JSON', () {
      final renamed = groceries.copyWith(label: 'Shopping', icon: 'home');
      expect(renamed.id, 'l1');
      expect(renamed.label, 'Shopping');
      expect(QuickLink.fromJson(renamed.toJson()), renamed);
    });

    test('every icon name has an icon', () {
      expect(QuickLinkIcons.all, contains(QuickLinkIcons.fallback));
      for (final name in QuickLinkIcons.all.keys) {
        expect(QuickLinkIcons.of(name), isA<IconData>());
      }
    });
  });
}
