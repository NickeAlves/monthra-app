import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/presentation/categories_page.dart';
import 'package:monthra/features/settings/application/profile_controller.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/frame.dart';
import '../../helpers/profile_server.dart';
import '../accounts/accounts_test_helpers.dart';
import 'categories_test_helpers.dart';

void main() {
  group('the list', () {
    testWidgets('shows each kind in the API order, with the count', (
      tester,
    ) async {
      await pumpCategories(tester);
      expect(find.byType(CategoriesPage), findsOneWidget);
      expect(find.text(pt.categoriesCount(9, 200)), findsOneWidget);
      expect(find.text(pt.categoriesExpenses), findsOneWidget);
      expect(find.text(pt.categoriesIncome), findsOneWidget);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Moradia'), lessThan(top('Mercado')));
      expect(top('Mercado'), lessThan(top('Assinaturas')));
      expect(top('Salário'), lessThan(top('Renda extra')));
      // Side by side on a desktop: income on the right.
      expect(
        tester.getTopLeft(find.text('Salário')).dx,
        greaterThan(tester.getTopLeft(find.text('Mercado')).dx),
      );
      expect(find.byType(CategoryRow), findsNWidgets(9));
      expect(find.text(pt.categoriesLimitReached(200)), findsNothing);
    });

    testWidgets('stacks the kinds on a phone', (tester) async {
      await pumpCategories(tester, size: phone);
      final expenses = tester.getTopLeft(find.text(pt.categoriesExpenses));
      final income = tester.getTopLeft(find.text(pt.categoriesIncome));
      expect(income.dy, greaterThan(expenses.dy));
      expect(income.dx, expenses.dx);
    });

    testWidgets('a row opens its form, also with the keyboard', (tester) async {
      await pumpCategories(tester);
      await open(tester, 'Mercado');
      expect(find.text(pt.categoryFormDefaultHint), findsOneWidget);
      expect(find.text(pt.categoryFormKindFixed), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.settle();
      expect(find.text(pt.categoryFormEditTitle), findsNothing);

      Focus.of(tester.element(find.text('Salário'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.settle();
      expect(find.text(pt.categoryFormEditTitle), findsOneWidget);
    });

    testWidgets("the owner's own category has no default hint", (tester) async {
      await pumpCategories(
        tester,
        server: ProfileServer(
          categories: [categoryJson(id: 'c1', name: 'Café')],
        ),
      );
      await open(tester, 'Café');
      expect(find.text(pt.categoryFormDefaultHint), findsNothing);
      expect(find.text(pt.categoriesNoIncome), findsOneWidget);
    });

    testWidgets('without categories it offers to create one', (tester) async {
      await pumpCategories(tester, server: ProfileServer(categories: []));
      expect(find.text(pt.categoriesEmptyTitle), findsOneWidget);
      expect(find.text(pt.categoriesNew), findsNothing);
      await tester.tapLabel(pt.categoriesCreateFirst);
      expect(find.text(pt.categoryFormNewDescription), findsOneWidget);
    });

    testWidgets('a failed read offers to try again', (tester) async {
      final server = ProfileServer()
        ..fail('/api/v1/categories', Reply.problem(500, 'internal_error'));
      await pumpCategories(tester, server: server);
      expect(find.text(pt.categoriesLoadError), findsOneWidget);
      await tester.tapLabel(pt.appRetry);
      expect(find.text('Mercado'), findsOneWidget);
    });

    testWidgets('at the cap "New category" is off and the page says why', (
      tester,
    ) async {
      await pumpCategories(
        tester,
        server: ProfileServer(
          categories: [
            for (var i = 0; i < CategoryLimits.maxCategories; i++)
              categoryJson(id: 'c$i', name: 'Categoria $i'),
          ],
        ),
      );
      expect(find.text(pt.categoriesCount(200, 200)), findsOneWidget);
      expect(find.text(pt.categoriesLimitReached(200)), findsOneWidget);
      expect(buttonOf(tester, pt.categoriesNew).enabled, isFalse);
    });

    testWidgets('reads the names again once the profile has a new language', (
      tester,
    ) async {
      final server = await pumpCategories(tester);
      final gate = server.hold();
      final reads = calls(server, 'GET', '/api/v1/categories');
      unawaited(
        tester.appContainer
            .read(profileControllerProvider.notifier)
            .setLocale(AppLocale.enUs),
      );
      await tester.pumpUntilLocalized(tester.appPage, AppLocale.enUs);
      await tester.settle();
      // The UI is in English already, but the server still names the
      // defaults in the stored language: nothing is read yet.
      expect(calls(server, 'GET', '/api/v1/categories'), reads);

      gate.complete();
      await tester.settle();
      expect(calls(server, 'GET', '/api/v1/categories'), reads + 1);
      final paths = server.adapter.paths.toList();
      expect(
        paths.lastIndexOf('GET /api/v1/categories'),
        greaterThan(paths.lastIndexOf('PATCH /api/v1/me/preferences')),
      );
    });
  });

  group('the form', () {
    testWidgets('creates a category with the kind, icon and color picked', (
      tester,
    ) async {
      final server = await pumpCategories(tester);
      final reads = calls(server, 'GET', '/api/v1/categories');
      await tester.tapLabel(pt.categoriesNew);
      expect(find.text(pt.categoryFormNewDescription), findsOneWidget);

      await tester.type(pt.categoryFormName, '  Bônus ');
      await tester.tapLabel(pt.categoryKindIncome);
      await tester.tapLabel(pt.categoryFormChangeIcon);
      expect(find.text(pt.categoryIconPickerTitle), findsOneWidget);
      await tester.tapLabel(pt.categoryIconName('gift'));
      expect(find.text(pt.categoryIconPickerTitle), findsNothing);
      expect(find.text(pt.categoryIconName('gift')), findsOneWidget);
      await tester.tapLabel(pt.categoryColorName('pink'));
      await tester.tapLabel(pt.categoryFormCreate);

      expect(bodies(server, 'POST', '/api/v1/categories'), [
        {'name': 'Bônus', 'kind': 'income', 'icon': 'gift', 'color': '#EC4899'},
      ]);
      expect(find.text(pt.categoryFormCreated), findsOneWidget);
      expect(find.text(pt.categoryFormNewDescription), findsNothing);
      // The list reads again and shows it with the income.
      expect(calls(server, 'GET', '/api/v1/categories'), greaterThan(reads));
      expect(find.text('Bônus'), findsOneWidget);
      expect(find.text(pt.categoriesCount(10, 200)), findsOneWidget);
    });

    testWidgets('a new category starts as an expense with a tag', (
      tester,
    ) async {
      final server = await pumpCategories(tester);
      await tester.tapLabel(pt.categoriesNew);
      await tester.type(pt.categoryFormName, 'Café');
      await tester.tapLabel(pt.categoryFormCreate);
      expect(bodies(server, 'POST', '/api/v1/categories'), [
        {
          'name': 'Café',
          'kind': 'expense',
          'icon': 'tag',
          'color': CategoryColor.forest.hex,
        },
      ]);
    });

    testWidgets('editing sends only what changed', (tester) async {
      final server = await pumpCategories(tester);
      await open(tester, 'Mercado');
      await tester.tapLabel(pt.categoryColorName('lime'));
      await tester.tapLabel(pt.categoryFormSave);
      expect(bodies(server, 'PATCH', '/api/v1/categories/cat-groceries'), [
        {'color': '#84CC16'},
      ]);
      expect(find.text(pt.categoryFormSaved), findsOneWidget);
    });

    testWidgets('an untouched form saves nothing', (tester) async {
      final server = await pumpCategories(tester);
      await open(tester, 'Mercado');
      await tester.tapLabel(pt.categoryFormSave);
      expect(find.text(pt.categoryFormEditTitle), findsNothing);
      expect(
        server.adapter.count('PATCH', '/api/v1/categories/cat-groceries'),
        0,
      );
    });

    testWidgets('marks the icon and the color in use', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCategories(
        tester,
        server: ProfileServer(
          categories: [
            categoryJson(
              id: 'c1',
              name: 'Padaria',
              icon: 'coffee',
              color: '#123456',
            ),
          ],
        ),
      );
      await open(tester, 'Padaria');
      // A color outside the palette comes first, selected.
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(pt.categoryColorName('other')),
        ),
        isSemantics(isButton: true, hasSelectedState: true, isSelected: true),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(pt.categoryColorName('forest')),
        ),
        isSemantics(hasSelectedState: true, isSelected: false),
      );

      await tester.tapLabel(pt.categoryFormChangeIcon);
      for (final group in CategoryIconGroup.values) {
        expect(find.text(pt.categoryIconGroup(group.name)), findsOneWidget);
      }
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(pt.categoryIconName('coffee')).last,
        ),
        isSemantics(isButton: true, hasSelectedState: true, isSelected: true),
      );
      // Closed without a pick, the icon stays.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.settle();
      expect(find.text(pt.categoryIconPickerTitle), findsNothing);
      expect(find.text(pt.categoryFormEditTitle), findsOneWidget);
      expect(find.text(pt.categoryIconName('coffee')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('checks the name before sending', (tester) async {
      final server = await pumpCategories(tester);
      await tester.tapLabel(pt.categoriesNew);
      await tester.type(pt.categoryFormName, '   ');
      await tester.tapLabel(pt.categoryFormCreate);
      expect(find.text(pt.errorFieldRequired), findsOneWidget);
      expect(server.adapter.count('POST', '/api/v1/categories'), 0);
    });

    testWidgets("shows the server's word under its field", (tester) async {
      final server = await pumpCategories(tester);
      server.fail(
        '/api/v1/categories',
        Reply.problem(
          422,
          'validation_failed',
          errors: [
            {'field': 'name', 'code': 'invalid'},
          ],
        ),
      );
      await tester.tapLabel(pt.categoriesNew);
      await tester.type(pt.categoryFormName, 'Café');
      await tester.tapLabel(pt.categoryFormCreate);
      expect(find.text(pt.errorFieldInvalid), findsOneWidget);
      expect(find.text(pt.errorCheckFields), findsNothing);
      await tester.type(pt.categoryFormName, 'Café 2');
      expect(find.text(pt.errorFieldInvalid), findsNothing);
    });

    testWidgets('past the cap it says so', (tester) async {
      final server = await pumpCategories(
        tester,
        server: ProfileServer()..maxCategories = 9,
      );
      await tester.tapLabel(pt.categoriesNew);
      await tester.type(pt.categoryFormName, 'Mais uma');
      await tester.tapLabel(pt.categoryFormCreate);
      expect(find.text(pt.categoriesLimitReached(200)), findsOneWidget);
      expect(server.categories, hasLength(9));
    });

    testWidgets('asks before throwing a change away', (tester) async {
      final server = await pumpCategories(tester);
      await tester.tapLabel(pt.categoriesNew);
      await tester.tapLabel(pt.categoryColorName('red'));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(pt.formDiscardTitle), findsOneWidget);
      await tester.tap(find.text(pt.formDiscard));
      await tester.pumpAndSettle();
      expect(find.text(pt.categoryFormNewDescription), findsNothing);
      expect(server.adapter.count('POST', '/api/v1/categories'), 0);
    });

    testWidgets('is a bottom sheet on a phone, the picker too', (tester) async {
      await pumpCategories(tester, size: phone);
      await tester.tapLabel(pt.categoriesNew);
      expect(find.byType(ShadSheet), findsOneWidget);
      expect(tester.getRect(find.byType(ShadSheet)).bottom, phone.height);
      await tester.tapLabel(pt.categoryFormChangeIcon);
      expect(find.byType(ShadSheet), findsNWidgets(2));
    });
  });

  group('deleting', () {
    testWidgets('an unused category goes after a confirmation', (tester) async {
      final server = await pumpCategories(tester);
      await open(tester, 'Lazer');
      await tester.tapLabel(pt.categoryFormDelete);
      expect(find.text(pt.categoryDeleteMessage), findsOneWidget);
      await tester.tap(find.text(pt.appCancel).last);
      await tester.settle();
      expect(
        server.adapter.count('DELETE', '/api/v1/categories/cat-leisure'),
        0,
      );
      expect(find.text(pt.categoryFormEditTitle), findsOneWidget);

      await askToDelete(tester);
      expect(
        server.adapter.sent
            .where((r) => r.method == 'DELETE')
            .map((r) => r.query),
        [isEmpty],
      );
      expect(find.text(pt.categoryDeletedToast), findsOneWidget);
      expect(find.text(pt.categoryFormEditTitle), findsNothing);
      expect(find.text('Lazer'), findsNothing);
    });

    testWidgets('one in use asks which category takes its records, and '
        'the dashboard reads again', (tester) async {
      final server = ProfileServer()..categoriesInUse = {'cat-dining'};
      await pumpCategories(tester, server: server, location: '/');
      await tester.tap(find.text(pt.navCategories).first);
      await tester.settle();
      final summaries = calls(server, 'GET', '/api/v1/dashboard/summary');

      await open(tester, 'Restaurantes');
      await askToDelete(tester);
      expect(find.text(pt.categoryReassignTitle), findsOneWidget);
      expect(
        find.text(pt.categoryReassignMessage('Restaurantes')),
        findsOneWidget,
      );
      // A target is required.
      await tester.tapLabel(pt.categoryReassignConfirm);
      expect(find.text(pt.errorFieldRequired), findsOneWidget);

      await tester.pick(find.byType(ShadSelect<String>), 'Mercado');
      await tester.tapLabel(pt.categoryReassignConfirm);
      expect(server.reassigned, ['cat-dining -> cat-groceries']);
      expect(find.text(pt.categoryReassignTitle), findsNothing);
      expect(find.text(pt.categoryFormEditTitle), findsNothing);
      expect(find.text(pt.categoryDeletedToast), findsOneWidget);
      expect(find.text('Restaurantes'), findsNothing);
      expect(
        calls(server, 'GET', '/api/v1/dashboard/summary'),
        greaterThan(summaries),
      );
    });

    testWidgets('the targets are the others of its kind', (tester) async {
      final server = ProfileServer()
        ..categoriesUsedByRecurrence = {'cat-salary'};
      await pumpCategories(tester, server: server);
      await open(tester, 'Salário');
      await askToDelete(tester);
      await tester.tap(find.byType(ShadSelect<String>));
      await tester.pumpAndSettle();
      // Only "Renda extra" is offered, not an expense category.
      expect(find.text('Renda extra'), findsNWidgets(2));
      expect(find.text('Mercado'), findsOneWidget);
    });

    testWidgets('with no other category of its kind it says what to do', (
      tester,
    ) async {
      final server = ProfileServer(
        categories: [
          categoryJson(id: 'c1', name: 'Café'),
          categoryJson(id: 'c2', name: 'Bônus', kind: 'income'),
        ],
      )..categoriesInUse = {'c2'};
      await pumpCategories(tester, server: server);
      await open(tester, 'Bônus');
      await askToDelete(tester);
      expect(find.text(pt.categoryReassignNoTarget('income')), findsOneWidget);
      expect(find.byType(ShadSelect<String>), findsNothing);
      await tester.tap(find.text(pt.appClose).last);
      await tester.settle();
      expect(find.text(pt.categoryReassignTitle), findsNothing);
      // The form stays, nothing was deleted.
      expect(find.text(pt.categoryFormEditTitle), findsOneWidget);
      expect(server.categories, hasLength(2));
    });

    testWidgets('a target deleted meanwhile asks for another', (tester) async {
      final server = ProfileServer()..categoriesInUse = {'cat-dining'};
      await pumpCategories(tester, server: server);
      await open(tester, 'Restaurantes');
      await askToDelete(tester);
      await tester.pick(find.byType(ShadSelect<String>), 'Mercado');
      // Another device deletes "Mercado".
      server.categories = [
        for (final c in server.categories)
          if (c['id'] != 'cat-groceries') c,
      ];
      await tester.tapLabel(pt.categoryReassignConfirm);
      expect(find.text(pt.categoryReassignGone), findsOneWidget);
      expect(find.text(pt.categoryReassignPlaceholder), findsOneWidget);
      expect(server.categories.map((c) => c['id']), contains('cat-dining'));

      await tester.pick(find.byType(ShadSelect<String>), 'Transporte');
      await tester.tapLabel(pt.categoryReassignConfirm);
      expect(server.reassigned, ['cat-dining -> cat-transport']);
      expect(find.text(pt.categoryDeletedToast), findsOneWidget);
    });

    testWidgets('another failure shows in the form', (tester) async {
      final server = await pumpCategories(tester);
      await open(tester, 'Lazer');
      server.fail(
        '/api/v1/categories/cat-leisure',
        Reply.problem(500, 'internal_error'),
      );
      await askToDelete(tester);
      expect(find.text(pt.categoryFormEditTitle), findsOneWidget);
      expect(find.byType(FormAlert), findsOneWidget);
      expect(server.categories.map((c) => c['id']), contains('cat-leisure'));
    });
  });

  testWidgets('only the button whose request runs spins', (tester) async {
    Finder spinnerIn(String label) => find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(ShadButton))
          .first,
      matching: find.byType(ButtonSpinner),
    );

    final server = await pumpCategories(tester);
    await open(tester, 'Lazer');
    await tester.type(pt.categoryFormName, 'Diversão');
    final save = server.hold();
    await tester.tapLabel(pt.categoryFormSave);
    expect(spinnerIn(pt.categoryFormSave), findsOneWidget);
    expect(spinnerIn(pt.categoryFormDelete), findsNothing);
    expect(spinnerIn(pt.appCancel), findsNothing);
    expect(buttonOf(tester, pt.categoryFormDelete).enabled, isFalse);
    save.complete();
    await tester.settle();
    expect(find.byType(ButtonSpinner), findsNothing);

    await open(tester, 'Diversão');
    final delete = server.hold('DELETE');
    await askToDelete(tester);
    expect(spinnerIn(pt.categoryFormDelete), findsOneWidget);
    expect(spinnerIn(pt.categoryFormSave), findsNothing);
    delete.complete();
    await tester.settle();
    expect(find.byType(ButtonSpinner), findsNothing);
    expect(find.text('Diversão'), findsNothing);
  });

  testWidgets('the menu lists the categories after the accounts', (
    tester,
  ) async {
    await pumpCategories(tester, location: '/');
    final accounts = tester.getTopLeft(find.text(pt.navAccounts).first);
    final categories = tester.getTopLeft(find.text(pt.navCategories).first);
    expect(categories.dy, greaterThan(accounts.dy));
    await tester.tap(find.text(pt.navCategories).first);
    await tester.settle();
    expect(tester.appLocation.path, '/categories');
    expect(find.byType(CategoriesPage), findsOneWidget);
  });

  testWidgets('on a phone the categories are under More', (tester) async {
    await pumpCategories(tester, location: '/', size: phone);
    expect(find.text(pt.navCategories), findsNothing);
    await tester.tapLabel(pt.navMore);
    await tester.tapLabel(pt.navCategories);
    expect(tester.appLocation.path, '/categories');
    expect(find.byType(CategoriesPage), findsOneWidget);
  });
}
