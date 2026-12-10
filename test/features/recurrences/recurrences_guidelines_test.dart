import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../settings/security_test_helpers.dart' show expectGuidelines;
import 'recurrences_test_helpers.dart';

const tablet = Size(800, 1100);

/// The tap target, label and contrast guidelines on the recurrences page,
/// a recurrence's page, the form with "Repeat" on and a recurrence's form
/// at the three sizes in both themes, and twice the text size without an
/// overflow.
void main() {
  const sizes = [('phone', phone), ('tablet', tablet), ('desktop', desktop)];

  /// A new expense with "Repeat" on, ending after a number of times, the
  /// form scrolled to its end.
  Future<void> repeat(WidgetTester tester) async {
    await tester.openNewTransaction();
    await tester.type(pt.transactionFormAmount, '4990');
    final toggle = find.byType(ShadSwitch);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.pick(
      selectOf(pt.transactionFormEnds),
      pt.transactionFormEnd('afterCount'),
    );
    // A control half out of the scrolled sheet reads as a short target.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await tester.settle();
  }

  for (final brightness in Brightness.values) {
    for (final (name, size) in sizes) {
      group('${brightness.name} $name', () {
        testWidgets('the page', (tester) async {
          await pumpRecurrences(tester, size: size, brightness: brightness);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets("a recurrence's page", (tester) async {
          await pumpRecurrences(
            tester,
            size: size,
            brightness: brightness,
            location: '/recurrences/r-stream',
          );
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the form with Repeat on', (tester) async {
          await pumpRecurrences(
            tester,
            size: size,
            brightness: brightness,
            location: '/transactions',
          );
          await repeat(tester);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets("a recurrence's form", (tester) async {
          await pumpRecurrences(
            tester,
            size: size,
            brightness: brightness,
            location: '/recurrences/r-course',
          );
          await tester.tapLabel(pt.recurrenceEdit);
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
      await pumpRecurrences(tester, size: size);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Revista'));
      await tester.tap(find.text('Revista'));
      await tester.settle();
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.recurrenceEdit);
      expect(tester.takeException(), isNull);
    });
  }
}
