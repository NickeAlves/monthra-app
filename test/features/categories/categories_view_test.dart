import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/domain/categories_view.dart';

import '../../helpers/finance_fixtures.dart';

void main() {
  final demo = [for (final json in demoCategories()) Category.fromJson(json)];

  test('splits the kinds and keeps the API order', () {
    final view = CategoriesView.build(demo);
    expect(view.expense.map((c) => c.id), [
      'cat-housing',
      'cat-groceries',
      'cat-dining',
      'cat-transport',
      'cat-health',
      'cat-leisure',
      'cat-subscriptions',
    ]);
    expect(view.income.map((c) => c.id), ['cat-salary', 'cat-side_income']);
    expect(view.total, 9);
    expect(view.isEmpty, isFalse);
    expect(view.canCreate, isTrue);
  });

  test('an unknown kind shows in neither list but counts', () {
    final view = CategoriesView.build([
      ...demo,
      Category.fromJson(categoryJson(id: 'x', name: 'X', kind: 'savings')),
    ]);
    expect(view.expense, hasLength(7));
    expect(view.income, hasLength(2));
    expect(view.total, 10);
    expect(
      view.reassignTargets(
        view.expense.first.copyWith(kind: CategoryKind.unknown),
      ),
      isEmpty,
    );
  });

  test('the cap stops creating', () {
    final many = [
      for (var i = 0; i < CategoryLimits.maxCategories; i++)
        Category.fromJson(categoryJson(id: 'c$i', name: 'C$i')),
    ];
    expect(CategoriesView.build(many).canCreate, isFalse);
    expect(CategoriesView.build(many.skip(1).toList()).canCreate, isTrue);
  });

  test('reassign targets are the others of the same kind', () {
    final view = CategoriesView.build(demo);
    final salary = view.income.first;
    expect(view.reassignTargets(salary).map((c) => c.id), ['cat-side_income']);
    expect(view.reassignTargets(view.income.last).map((c) => c.id), [
      'cat-salary',
    ]);
    final dining = view.expense[2];
    expect(view.reassignTargets(dining), hasLength(6));
    expect(view.reassignTargets(dining), isNot(contains(dining)));
  });

  test('nothing at all is empty', () {
    final view = CategoriesView.build(const []);
    expect(view.isEmpty, isTrue);
    expect(view.total, 0);
  });
}
