import 'package:life_hub/core/database/app_database.dart';

/// The grocery aisles, in store-walk order. A grocery item's category is
/// one of these names (or anything else the user typed).
abstract final class GroceryAisles {
  static const produce = 'Produce';
  static const dairy = 'Dairy';
  static const meat = 'Meat';
  static const pantry = 'Pantry';
  static const frozen = 'Frozen';
  static const household = 'Household';
  static const other = 'Other';

  static const all = [produce, dairy, meat, pantry, frozen, household, other];

  /// Words that point to an aisle. Checked whole-word, so "ham" doesn't
  /// match "shampoo".
  static const _words = {
    produce: [
      'apple',
      'apples',
      'banana',
      'bananas',
      'lettuce',
      'spinach',
      'kale',
      'tomato',
      'tomatoes',
      'onion',
      'onions',
      'garlic',
      'potato',
      'potatoes',
      'carrot',
      'carrots',
      'celery',
      'pepper',
      'peppers',
      'avocado',
      'avocados',
      'lemon',
      'lemons',
      'lime',
      'limes',
      'berries',
      'strawberries',
      'blueberries',
      'grapes',
      'cucumber',
      'broccoli',
      'mushrooms',
      'herbs',
      'cilantro',
      'parsley',
      'fruit',
      'salad',
      'oranges',
      'orange',
      'zucchini',
      'ginger',
    ],
    dairy: [
      'milk',
      'cheese',
      'butter',
      'yogurt',
      'yoghurt',
      'cream',
      'eggs',
      'egg',
      'sour cream',
      'cottage cheese',
      'half and half',
      'creamer',
    ],
    meat: [
      'chicken',
      'beef',
      'pork',
      'turkey',
      'bacon',
      'sausage',
      'ham',
      'steak',
      'ground beef',
      'salmon',
      'fish',
      'shrimp',
      'tuna steak',
      'lamb',
      'meat',
    ],
    frozen: ['ice cream', 'ice', 'popsicles'],
    household: [
      'paper towels',
      'toilet paper',
      'detergent',
      'soap',
      'dish soap',
      'shampoo',
      'toothpaste',
      'trash bags',
      'foil',
      'batteries',
      'sponges',
      'tissues',
      'napkins',
      'bleach',
      'cleaner',
    ],
    pantry: [
      'rice',
      'pasta',
      'flour',
      'sugar',
      'salt',
      'oil',
      'olive oil',
      'cereal',
      'oats',
      'beans',
      'bread',
      'coffee',
      'tea',
      'peanut butter',
      'jam',
      'honey',
      'spices',
      'sauce',
      'soup',
      'crackers',
      'chips',
      'nuts',
      'vinegar',
      'tortillas',
      'canned',
      'snacks',
    ],
  };

  /// A best guess at [name]'s aisle, or null when nothing matches (the
  /// item then shows under Other until the user picks one).
  static String? guess(String name) {
    final text = ' ${name.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), ' ')} ';
    // "Frozen spinach" is in the freezer, not with the produce.
    if (text.contains(' frozen ')) return frozen;
    // The longest phrase wins ("peanut butter" is pantry, not dairy); on a
    // tie the earlier aisle here does.
    String? best;
    var bestLength = 0;
    for (final aisle in [frozen, household, produce, dairy, meat, pantry]) {
      for (final word in _words[aisle]!) {
        if (word.length > bestLength && text.contains(' $word ')) {
          best = aisle;
          bestLength = word.length;
        }
      }
    }
    return best;
  }
}

/// Items shown under one heading.
class ItemGroup {
  const ItemGroup(this.name, this.items);

  /// The heading; null for the one group of an ungrouped list.
  final String? name;
  final List<ListItemRecord> items;

  @override
  String toString() => 'ItemGroup($name, ${items.map((i) => i.name).toList()})';
}

/// How a list's items are laid out on screen.
abstract final class ListLayout {
  /// The heading for items with no category, on a list that isn't a
  /// grocery list.
  static const uncategorized = 'No category';

  /// Splits the not-yet-checked [items] (already in their order) into
  /// groups. Ungrouped: one group. Grocery lists group by aisle in
  /// store-walk order (other names the user typed come after the aisles,
  /// and items with no category go to Other); other lists group by
  /// category name A–Z, with uncategorized items last. Checked items are
  /// left out: they are shown together at the end (see [checked]).
  static List<ItemGroup> groups(
    List<ListItemRecord> items, {
    required bool byCategory,
    required bool grocery,
  }) {
    final open = [
      for (final i in items)
        if (!i.checked) i,
    ];
    if (!byCategory) return open.isEmpty ? const [] : [ItemGroup(null, open)];
    final byName = <String, List<ListItemRecord>>{};
    for (final item in open) {
      // "dairy" and "Dairy" are one group, headed as first written.
      final name = _groupName(item.category, grocery: grocery);
      final heading = byName.keys.firstWhere(
        (k) => k.toLowerCase() == name.toLowerCase(),
        orElse: () => name,
      );
      (byName[heading] ??= []).add(item);
    }
    int rank(String name) {
      if (grocery) {
        final aisle = GroceryAisles.all.indexOf(name);
        if (name == GroceryAisles.other) return 2;
        return aisle >= 0 ? 0 : 1;
      }
      return name == uncategorized ? 1 : 0;
    }

    final names = byName.keys.toList()
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        if (byRank != 0) return byRank;
        if (grocery && rank(a) == 0) {
          return GroceryAisles.all.indexOf(a).compareTo(GroceryAisles.all.indexOf(b));
        }
        return a.toLowerCase().compareTo(b.toLowerCase());
      });
    return [for (final n in names) ItemGroup(n, byName[n]!)];
  }

  /// The checked items, in their order.
  static List<ListItemRecord> checked(List<ListItemRecord> items) => [
    for (final i in items)
      if (i.checked) i,
  ];

  static String _groupName(String? category, {required bool grocery}) {
    final c = category?.trim() ?? '';
    if (c.isEmpty) return grocery ? GroceryAisles.other : uncategorized;
    if (grocery) {
      // "produce" files under Produce.
      for (final aisle in GroceryAisles.all) {
        if (aisle.toLowerCase() == c.toLowerCase()) return aisle;
      }
    }
    return c;
  }
}

/// The order value for an item put between [before] and [after] (either
/// may be missing: the start or end of the list). Null when there is no
/// room left between them and the list must be numbered again.
double? sortOrderBetween(double? before, double? after) {
  if (before == null && after == null) return 1;
  if (before == null) return after! - 1;
  if (after == null) return before + 1;
  final mid = (before + after) / 2;
  return mid > before && mid < after ? mid : null;
}

/// What fast add makes of "2 lb chicken": a quantity, a unit and a name.
class QuickItem {
  const QuickItem(this.name, {this.quantity, this.unit});

  final String name;
  final String? quantity;
  final String? unit;

  /// Units understood after a leading number.
  static const units = {
    'lb',
    'lbs',
    'oz',
    'kg',
    'g',
    'l',
    'ml',
    'gal',
    'gallon',
    'gallons',
    'qt',
    'pt',
    'cup',
    'cups',
    'can',
    'cans',
    'box',
    'boxes',
    'bag',
    'bags',
    'pack',
    'packs',
    'bunch',
    'bunches',
    'dozen',
    'bottle',
    'bottles',
    'jar',
    'jars',
    'loaf',
    'loaves',
    'pkg',
  };

  /// "2 lb chicken" → 2, lb, chicken; "3 apples" → 3, apples; "1.5 kg
  /// flour" → 1.5, kg, flour. Anything else is just a name. A number alone
  /// stays a name ("7" is an item called 7).
  static QuickItem parse(String text) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final m = RegExp(r'^(\d+(?:[.,/]\d+)?)\s+(.+)$').firstMatch(t);
    if (m == null) return QuickItem(t);
    final quantity = m[1]!;
    final rest = m[2]!;
    final words = rest.split(' ');
    if (words.length > 1 && units.contains(words.first.toLowerCase())) {
      return QuickItem(words.skip(1).join(' '), quantity: quantity, unit: words.first);
    }
    return QuickItem(rest, quantity: quantity);
  }

  @override
  bool operator ==(Object other) =>
      other is QuickItem && other.name == name && other.quantity == quantity && other.unit == unit;

  @override
  int get hashCode => Object.hash(name, quantity, unit);

  @override
  String toString() => 'QuickItem($quantity, $unit, $name)';
}

/// Where a dragged item lands, as the ids it ends up between. [oldIndex]
/// is its place in [ids]; [newIndex] its place once moved (counted with
/// the item already taken out, as `onReorderItem` reports it). Null when
/// it lands where it started.
({String? afterId, String? beforeId})? dropTarget(List<String> ids, int oldIndex, int newIndex) {
  if (newIndex == oldIndex) return null;
  final rest = [...ids]..removeAt(oldIndex);
  return (
    afterId: newIndex == 0 ? null : rest[newIndex - 1],
    beforeId: newIndex >= rest.length ? null : rest[newIndex],
  );
}
