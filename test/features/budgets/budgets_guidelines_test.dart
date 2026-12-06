import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings/security_test_helpers.dart' show expectGuidelines;
import 'budgets_test_helpers.dart';

const tablet = Size(800, 1100);

/// The tap target, label and contrast guidelines on the budgets page, a
/// projected month, a new budget's form and a budget's form at the three
/// sizes in both themes, and twice the text size without an overflow.
void main() {
  const sizes = [('phone', phone), ('tablet', tablet), ('desktop', desktop)];

  for (final brightness in Brightness.values) {
    for (final (name, size) in sizes) {
      group('${brightness.name} $name', () {
        testWidgets('the page', (tester) async {
          await pumpBudgets(tester, size: size, brightness: brightness);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('a projected month', (tester) async {
          await pumpBudgets(
            tester,
            size: size,
            brightness: brightness,
            location: '/budgets?month=2026-12',
          );
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets("a new budget's form", (tester) async {
          await pumpBudgets(tester, size: size, brightness: brightness);
          await tester.openNewBudget();
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets("a budget's form", (tester) async {
          await pumpBudgets(tester, size: size, brightness: brightness);
          await tester.openBudget('Restaurantes');
          // A control half out of the scrolled sheet reads as a short target.
          await tester.drag(
            find.byType(Scrollable).last,
            const Offset(0, -2000),
          );
          await tester.settle();
          await expectGuidelines(tester, phone: name == 'phone');
        });
      });
    }
  }

  for (final (name, size) in sizes) {
    testWidgets('copes with twice the text size on a $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpBudgets(tester, size: size);
      expect(tester.takeException(), isNull);
      await tester.openBudget('Restaurantes');
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.appCancel);
      await tester.openNewBudget();
      expect(tester.takeException(), isNull);
    });
  }
}
