import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings/security_test_helpers.dart' show expectGuidelines;
import 'investments_test_helpers.dart';

const tablet = Size(800, 1100);

/// The tap target, label and contrast guidelines on the portfolio, an
/// investment's page, the investment form and the movement form at the
/// three sizes in both themes, and twice the text size without an overflow.
void main() {
  const sizes = [('phone', phone), ('tablet', tablet), ('desktop', desktop)];
  const petr = '/investments/inv-petr';

  for (final brightness in Brightness.values) {
    for (final (name, size) in sizes) {
      group('${brightness.name} $name', () {
        testWidgets('the portfolio', (tester) async {
          await pumpInvestments(tester, size: size, brightness: brightness);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets("an investment's page", (tester) async {
          await pumpInvestments(
            tester,
            size: size,
            brightness: brightness,
            location: petr,
          );
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the investment form', (tester) async {
          await pumpInvestments(
            tester,
            size: size,
            brightness: brightness,
            location: petr,
          );
          await tester.tapText(pt.investmentEdit);
          await tester.drag(
            find.byType(Scrollable).last,
            const Offset(0, -2000),
          );
          await tester.settle();
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the movement form', (tester) async {
          await pumpInvestments(
            tester,
            size: size,
            brightness: brightness,
            location: petr,
          );
          await tester.openNewMovement();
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
      await pumpInvestments(tester, size: size);
      expect(tester.takeException(), isNull);
      await tester.tapText('Petrobras · PETR4');
      expect(tester.takeException(), isNull);
      await tester.openNewMovement();
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.appCancel);
      await tester.tapText(pt.investmentEdit);
      expect(tester.takeException(), isNull);
    });
  }
}
