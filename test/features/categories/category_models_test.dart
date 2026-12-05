import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/features/categories/data/models/category.dart';

import '../../helpers/finance_fixtures.dart';

void main() {
  final groceries = Category.fromJson(
    categoryJson(
      id: 'cat-groceries',
      name: 'Mercado',
      icon: 'shopping-cart',
      color: '#22C55E',
      defaultKey: 'groceries',
    ),
  );

  group('CategoryDraft', () {
    test('sends every field, the kind by its wire name', () {
      const draft = CategoryDraft(
        name: 'Bônus',
        kind: CategoryKind.income,
        icon: 'gift',
        color: '#EC4899',
      );
      expect(draft.toJson(), {
        'name': 'Bônus',
        'kind': 'income',
        'icon': 'gift',
        'color': '#EC4899',
      });
      expect(draft.toString(), isNot(contains('Bônus')));
    });
  });

  group('CategoryChanges.between', () {
    test('is empty when nothing changed', () {
      final changes = CategoryChanges.between(
        before: groceries,
        name: 'Mercado',
        icon: 'shopping-cart',
        color: '#22c55e',
      );
      expect(changes.isEmpty, isTrue);
      expect(changes.toJson(), isEmpty);
    });

    test('sends only what changed', () {
      final changes = CategoryChanges.between(
        before: groceries,
        name: 'Feira',
        icon: 'shopping-cart',
        color: '#84CC16',
      );
      expect(changes.toJson(), {'name': 'Feira', 'color': '#84CC16'});
      expect(changes.toString(), 'CategoryChanges(name, color)');
    });

    test('a default whose shown name stays is not renamed', () {
      // The name the server gave in the reader's language goes back
      // untouched: sending it would fix it in every language.
      final changes = CategoryChanges.between(
        before: groceries,
        name: 'Mercado',
        icon: 'apple',
        color: '#22C55E',
      );
      expect(changes.toJson(), {'icon': 'apple'});
    });
  });

  test('the limits mirror the server', () {
    expect(CategoryLimits.maxName, 50);
    expect(CategoryLimits.maxCategories, 200);
  });
}
