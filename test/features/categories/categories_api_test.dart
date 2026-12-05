import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/categories/data/categories_api.dart';
import 'package:monthra/features/categories/data/models/category.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';

void main() {
  test('list reads the categories', () async {
    final server = ProfileServer();
    final categories = await CategoriesApi(fakeApi(server.adapter).api).list();

    expect(server.adapter.paths, ['GET /api/v1/categories']);
    expect(categories, hasLength(9));
    final groceries = categories[1];
    expect(groceries.name, 'Mercado');
    expect(groceries.kind, CategoryKind.expense);
    expect(groceries.icon, 'shopping-cart');
    expect(groceries.color, '#22C55E');
    expect(groceries.defaultKey, 'groceries');
    expect(categories[7].kind, CategoryKind.income);
    expect(groceries.toString(), isNot(contains('Mercado')));
  });

  test("the owner's own categories have no default key", () async {
    final server = ProfileServer(
      categories: [categoryJson(id: 'c1', name: 'Café', kind: 'savings')],
    );
    final category = (await CategoriesApi(
      fakeApi(server.adapter).api,
    ).list()).single;
    expect(category.defaultKey, isNull);
    expect(category.kind, CategoryKind.unknown);
  });

  test('create posts the draft', () async {
    final server = ProfileServer();
    final api = CategoriesApi(fakeApi(server.adapter).api);
    final category = await api.create(
      const CategoryDraft(
        name: 'Café',
        kind: CategoryKind.expense,
        icon: 'coffee',
        color: '#B45309',
      ),
    );
    final sent = server.adapter.sent.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/api/v1/categories');
    expect(sent.query, isEmpty);
    expect(sent.data, {
      'name': 'Café',
      'kind': 'expense',
      'icon': 'coffee',
      'color': '#B45309',
    });
    expect(category.name, 'Café');
    expect(category.defaultKey, isNull);
    expect(server.categories.last['id'], category.id);
  });

  test('create past the cap is limit_reached', () async {
    final server = ProfileServer()..maxCategories = 9;
    final api = CategoriesApi(fakeApi(server.adapter).api);
    await expectLater(
      api.create(
        const CategoryDraft(
          name: 'X',
          kind: CategoryKind.income,
          icon: 'tag',
          color: '#737373',
        ),
      ),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.code,
          'code',
          ProblemCode.limitReached,
        ),
      ),
    );
  });

  test('update patches only the changes, in an encoded path', () async {
    final server = ProfileServer(
      categories: [categoryJson(id: 'a/b', name: 'Old')],
    );
    final api = CategoriesApi(fakeApi(server.adapter).api);
    final category = await api.update(
      'a/b',
      const CategoryChanges(icon: 'pizza'),
    );
    final sent = server.adapter.sent.single;
    expect(sent.method, 'PATCH');
    expect(sent.path, '/api/v1/categories/a%2Fb');
    expect(sent.data, {'icon': 'pizza'});
    expect(category.icon, 'pizza');
    expect(category.name, 'Old');
  });

  test('delete sends reassignTo only when given', () async {
    final server = ProfileServer()..categoriesInUse = {'cat-dining'};
    final api = CategoriesApi(fakeApi(server.adapter).api);

    await api.delete('cat-leisure');
    await expectLater(
      api.delete('cat-dining'),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.code,
          'code',
          ProblemCode.categoryInUse,
        ),
      ),
    );
    await api.delete('cat-dining', reassignTo: 'cat-groceries');

    expect(server.adapter.paths, [
      'DELETE /api/v1/categories/cat-leisure',
      'DELETE /api/v1/categories/cat-dining',
      'DELETE /api/v1/categories/cat-dining',
    ]);
    expect(server.adapter.sent.map((r) => r.query), [
      isEmpty,
      isEmpty,
      {'reassignTo': 'cat-groceries'},
    ]);
    expect(server.reassigned, ['cat-dining -> cat-groceries']);
    expect(
      server.categories.map((c) => c['id']),
      isNot(anyOf(contains('cat-dining'), contains('cat-leisure'))),
    );
  });

  test('a target of the other kind is a field error', () async {
    final server = ProfileServer()..categoriesUsedByRecurrence = {'cat-health'};
    final api = CategoriesApi(fakeApi(server.adapter).api);
    await expectLater(
      api.delete('cat-health'),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.code,
          'code',
          ProblemCode.usedByRecurrence,
        ),
      ),
    );
    await expectLater(
      api.delete('cat-health', reassignTo: 'cat-salary'),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.problem.codesOf('reassignTo'),
          'reassignTo',
          [FieldCode.kindMismatch.wire],
        ),
      ),
    );
  });
}
