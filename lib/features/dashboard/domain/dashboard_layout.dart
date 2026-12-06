import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The Dashboard's customizable cards, in their default order.
enum DashboardCard {
  calendar('calendar', 'Calendar'),
  focus('focus', "Today's Focus"),
  thisWeek('this_week', 'This Week'),
  family('family', 'Family'),
  grocery('grocery', 'Grocery List'),
  priorities('priorities', 'Top Priorities'),
  quickLinks('quick_links', 'Quick Links');

  const DashboardCard(this.wire, this.label);

  final String wire;
  final String label;

  static DashboardCard? fromWire(Object? wire) {
    for (final c in values) {
      if (c.wire == wire) return c;
    }
    return null;
  }
}

/// The icons a Quick Link can have, by the name stored with it.
abstract final class QuickLinkIcons {
  static const all = <String, IconData>{
    'star': Icons.star_outline,
    'calendar': Icons.calendar_month_outlined,
    'week': Icons.view_week_outlined,
    'today': Icons.today_outlined,
    'list': Icons.checklist,
    'cart': Icons.shopping_cart_outlined,
    'note': Icons.sticky_note_2_outlined,
    'home': Icons.house_outlined,
    'family': Icons.people_outline,
    'money': Icons.attach_money,
    'fitness': Icons.fitness_center,
    'heart': Icons.favorite_border,
    'work': Icons.work_outline,
    'gift': Icons.card_giftcard,
    'travel': Icons.flight_outlined,
    'food': Icons.restaurant_outlined,
    'book': Icons.menu_book_outlined,
    'camera': Icons.photo_camera_outlined,
  };

  static const fallback = 'star';

  static IconData of(String name) => all[name] ?? all[fallback]!;
}

/// A shortcut on the Quick Links card: a label, an icon and the page it
/// opens (an app path such as "/weekly" or "/lists/abc").
@immutable
class QuickLink {
  const QuickLink({required this.id, required this.label, required this.icon, required this.target});

  /// Reads one stored link; null when it is unusable.
  static QuickLink? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final label = json['label'];
    final target = json['target'];
    if (id is! String || label is! String || target is! String) return null;
    if (label.trim().isEmpty || !target.startsWith('/')) return null;
    final icon = json['icon'];
    return QuickLink(
      id: id,
      label: label,
      icon: icon is String && QuickLinkIcons.all.containsKey(icon) ? icon : QuickLinkIcons.fallback,
      target: target,
    );
  }

  final String id;
  final String label;

  /// A key of [QuickLinkIcons.all].
  final String icon;
  final String target;

  static const maxLabel = 40;

  QuickLink copyWith({String? label, String? icon, String? target}) => QuickLink(
    id: id,
    label: label ?? this.label,
    icon: icon ?? this.icon,
    target: target ?? this.target,
  );

  Map<String, Object?> toJson() => {'id': id, 'label': label, 'icon': icon, 'target': target};

  @override
  bool operator ==(Object other) =>
      other is QuickLink &&
      other.id == id &&
      other.label == label &&
      other.icon == icon &&
      other.target == target;

  @override
  int get hashCode => Object.hash(id, label, icon, target);

  @override
  String toString() => 'QuickLink($label → $target)';
}

/// How the Dashboard is arranged: the cards in order, which are hidden,
/// the Quick Links, and the family members left off the Family Hub card.
/// Stored as JSON in user_settings.dashboard_layout.
@immutable
class DashboardLayout {
  const DashboardLayout({
    this.order = DashboardCard.values,
    this.hidden = const {},
    this.quickLinks = const [],
    this.hiddenMembers = const {},
  });

  /// Reads the stored JSON. Unknown cards are ignored, cards missing from
  /// it (added in a later version) go at the end, shown.
  factory DashboardLayout.fromJson(Object? json) {
    if (json is! Map) return const DashboardLayout();
    final order = <DashboardCard>[];
    final hidden = <DashboardCard>{};
    final cards = json['cards'];
    if (cards is List) {
      for (final c in cards) {
        if (c is! Map) continue;
        final card = DashboardCard.fromWire(c['id']);
        if (card == null || order.contains(card)) continue;
        order.add(card);
        if (c['visible'] == false) hidden.add(card);
      }
    }
    for (final card in DashboardCard.values) {
      if (!order.contains(card)) order.add(card);
    }
    final links = json['quick_links'];
    final members = json['hidden_members'];
    final seen = <String>{};
    return DashboardLayout(
      order: List.unmodifiable(order),
      hidden: Set.unmodifiable(hidden),
      quickLinks: List.unmodifiable([
        if (links is List)
          for (final l in links.map(QuickLink.fromJson))
            if (l != null && seen.add(l.id)) l,
      ]),
      hiddenMembers: Set.unmodifiable({
        if (members is List)
          for (final m in members)
            if (m is String) m,
      }),
    );
  }

  final List<DashboardCard> order;
  final Set<DashboardCard> hidden;
  final List<QuickLink> quickLinks;

  /// Family member ids not shown on the Family Hub card. Stored as the
  /// ones left off, so someone added later shows until hidden.
  final Set<String> hiddenMembers;

  /// The most Quick Links kept.
  static const maxQuickLinks = 12;

  /// The cards shown, in order.
  List<DashboardCard> get visible => [
    for (final c in order)
      if (!hidden.contains(c)) c,
  ];

  bool isVisible(DashboardCard card) => !hidden.contains(card);

  /// Whether family member [id] is on the Family Hub card.
  bool showsMember(String id) => !hiddenMembers.contains(id);

  DashboardLayout withVisible(DashboardCard card, bool visible) => DashboardLayout(
    order: order,
    hidden: visible ? ({...hidden}..remove(card)) : {...hidden, card},
    quickLinks: quickLinks,
    hiddenMembers: hiddenMembers,
  );

  DashboardLayout withMemberShown(String id, bool shown) => DashboardLayout(
    order: order,
    hidden: hidden,
    quickLinks: quickLinks,
    hiddenMembers: shown ? ({...hiddenMembers}..remove(id)) : {...hiddenMembers, id},
  );

  /// Moves the card at [from] to [to] (indexes in [order], [to] counted
  /// after removing it).
  DashboardLayout moveCard(int from, int to) {
    final next = [...order];
    next.insert(to.clamp(0, next.length - 1), next.removeAt(from));
    return DashboardLayout(
      order: next,
      hidden: hidden,
      quickLinks: quickLinks,
      hiddenMembers: hiddenMembers,
    );
  }

  DashboardLayout withQuickLinks(List<QuickLink> links) => DashboardLayout(
    order: order,
    hidden: hidden,
    quickLinks: links.length > maxQuickLinks ? links.sublist(0, maxQuickLinks) : links,
    hiddenMembers: hiddenMembers,
  );

  /// The default cards and order, keeping the Quick Links and who shows
  /// on the Family Hub card.
  DashboardLayout resetCards() =>
      DashboardLayout(quickLinks: quickLinks, hiddenMembers: hiddenMembers);

  Map<String, Object?> toJson() => {
    'cards': [
      for (final c in order) {'id': c.wire, 'visible': !hidden.contains(c)},
    ],
    'quick_links': [for (final l in quickLinks) l.toJson()],
    'hidden_members': [...hiddenMembers.toList()..sort()],
  };

  @override
  bool operator ==(Object other) =>
      other is DashboardLayout &&
      listEquals(other.order, order) &&
      setEquals(other.hidden, hidden) &&
      listEquals(other.quickLinks, quickLinks) &&
      setEquals(other.hiddenMembers, hiddenMembers);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(order),
    Object.hashAllUnordered(hidden),
    Object.hashAll(quickLinks),
    Object.hashAllUnordered(hiddenMembers),
  );
}
