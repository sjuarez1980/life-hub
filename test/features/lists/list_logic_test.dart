import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/lists/domain/list_logic.dart';

ListItemRecord item(String name, {String? category, bool checked = false, double order = 0}) =>
    ListItemRecord(
      id: name.padRight(15, 'x').substring(0, 15),
      owner: 'user00000000001',
      deleted: false,
      clientUpdated: DateTime.utc(2026, 12, 4),
      syncState: SyncState.synced,
      listId: 'listaaaaaaaaaa1',
      name: name,
      checked: checked,
      sortOrder: order,
      category: category,
      priority: TaskPriority.none,
    );

void main() {
  // Records holding lists don't compare by value, so groups read as text.
  List<String> shape(List<ItemGroup> groups) => [
    for (final g in groups) '${g.name}: ${g.items.map((i) => i.name).join(', ')}',
  ];

  group('grouping', () {
    final items = [
      item('Paper towels', category: 'Household'),
      item('Milk', category: 'dairy'),
      item('Candles'),
      item('Apples', category: 'Produce'),
      item('Gift wrap', category: 'Party'),
      item('Cheese', category: 'Dairy', checked: true),
      item('Yogurt', category: 'Dairy'),
    ];

    test('grocery lists group by aisle in store-walk order', () {
      expect(shape(ListLayout.groups(items, byCategory: true, grocery: true)), [
        'Produce: Apples',
        'Dairy: Milk, Yogurt',
        'Household: Paper towels',
        'Party: Gift wrap',
        'Other: Candles',
      ]);
    });

    test('other lists group A-Z, any case, with uncategorized items last', () {
      expect(shape(ListLayout.groups(items, byCategory: true, grocery: false)), [
        'dairy: Milk, Yogurt',
        'Household: Paper towels',
        'Party: Gift wrap',
        'Produce: Apples',
        'No category: Candles',
      ]);
    });

    test('ungrouped is one group; checked items are kept apart', () {
      expect(shape(ListLayout.groups(items, byCategory: false, grocery: true)), [
        'null: Paper towels, Milk, Candles, Apples, Gift wrap, Yogurt',
      ]);
      expect(ListLayout.checked(items).map((i) => i.name), ['Cheese']);
      expect(
        ListLayout.groups([item('Done', checked: true)], byCategory: false, grocery: false),
        isEmpty,
      );
    });
  });

  group('aisle guesses', () {
    test('known words find their aisle; the longest phrase wins', () {
      expect(
        {
          for (final n in [
            'Bananas',
            '2% milk',
            'Ground beef',
            'Peanut butter',
            'Frozen spinach',
            'Ice cream',
            'Dish soap',
            'Rice',
            'Shampoo',
            'Birthday candles',
          ])
            n: GroceryAisles.guess(n),
        },
        {
          'Bananas': 'Produce',
          '2% milk': 'Dairy',
          'Ground beef': 'Meat',
          'Peanut butter': 'Pantry',
          'Frozen spinach': 'Frozen',
          'Ice cream': 'Frozen',
          'Dish soap': 'Household',
          'Rice': 'Pantry',
          'Shampoo': 'Household',
          'Birthday candles': null,
        },
      );
    });
  });

  group('fast add', () {
    test('reads a leading quantity and a known unit', () {
      expect(
        QuickItem.parse(' 2 lb  chicken '),
        const QuickItem('chicken', quantity: '2', unit: 'lb'),
      );
      expect(QuickItem.parse('3 apples'), const QuickItem('apples', quantity: '3'));
      expect(
        QuickItem.parse('1.5 kg flour'),
        const QuickItem('flour', quantity: '1.5', unit: 'kg'),
      );
      expect(
        QuickItem.parse('2 cans'),
        const QuickItem('cans', quantity: '2'),
        reason: 'a unit alone is the name',
      );
      expect(QuickItem.parse('7'), const QuickItem('7'));
      expect(QuickItem.parse('Milk'), const QuickItem('Milk'));
    });
  });

  group('ordering', () {
    test('a value between two neighbours, or null when none fits', () {
      expect(sortOrderBetween(null, null), 1);
      expect(sortOrderBetween(null, 3), 2);
      expect(sortOrderBetween(3, null), 4);
      expect(sortOrderBetween(1, 2), 1.5);
      expect(sortOrderBetween(1, 1), isNull);
      expect(sortOrderBetween(1.0, 1.0000000000000002), isNull);
    });

    test('a drop becomes the ids it lands between', () {
      const ids = ['a', 'b', 'c', 'd'];
      expect(dropTarget(ids, 3, 0), (afterId: null, beforeId: 'a'));
      expect(dropTarget(ids, 0, 3), (afterId: 'd', beforeId: null));
      expect(dropTarget(ids, 0, 1), (afterId: 'b', beforeId: 'c'));
      expect(dropTarget(ids, 2, 1), (afterId: 'a', beforeId: 'b'));
      expect(dropTarget(ids, 1, 1), isNull);
      expect(dropTarget(ids, 3, 3), isNull);
    });
  });
}
