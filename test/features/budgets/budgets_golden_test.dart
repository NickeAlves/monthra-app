import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';

import '../../helpers/golden.dart';
import 'budgets_test_helpers.dart';

/// What a golden shows on top of the page.
enum _Scene { page, projected, edit, create }

/// Goldens (pt-BR, motion off) of the budgets page on a desktop and a
/// phone, a projected month, a budget's form (a dialog) and a new one (a
/// sheet), in both themes.
void main() {
  const scenes = [
    ('budgets_desktop', Size(1280, 1100), _Scene.page),
    ('budgets_phone', Size(390, 1150), _Scene.page),
    ('budgets_projected_phone', Size(390, 1150), _Scene.projected),
    ('budget_form_desktop', Size(1280, 1000), _Scene.edit),
    ('budget_form_new_phone', Size(390, 1000), _Scene.create),
  ];

  for (final (name, size, scene) in scenes) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets(brightness.name, tags: ['golden'], (tester) async {
          await pumpBudgets(
            tester,
            size: size,
            brightness: brightness,
            location: scene == _Scene.projected
                ? '/budgets?month=2026-12'
                : '/budgets',
          );
          switch (scene) {
            case _Scene.page || _Scene.projected:
              break;
            case _Scene.edit:
              await tester.openBudget('Restaurantes');
            case _Scene.create:
              await tester.openNewBudget();
              await tester.pick(selectOf(pt.budgetFormCategory), 'Saúde');
              await tester.type(pt.budgetFormLimit, '20000');
          }
          // No caret or focus ring blinking in the image.
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.settle();
          expect(tester.takeException(), isNull);

          if (!goldensRunHere) {
            markTestSkipped('image comparison runs on Linux only (see README)');
            return;
          }
          await expectLater(
            find.byType(MonthraApp),
            matchesGoldenFile('goldens/${name}_${brightness.name}.png'),
          );
        });
      }
    });
  }
}
