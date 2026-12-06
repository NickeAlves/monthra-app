import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings/security_test_helpers.dart' show expectGuidelines;
import 'transactions_test_helpers.dart';

const tablet = Size(800, 1100);

/// The tap target, label and contrast guidelines on the transactions page,
/// the form (a card purchase in installments, a transfer to the card), the
/// filters and the scope question at the three sizes in both themes, and
/// twice the text size without an overflow.
void main() {
  const sizes = [('phone', phone), ('tablet', tablet), ('desktop', desktop)];

  /// A new purchase of 3 installments on the card, in the form.
  Future<void> installments(WidgetTester tester) async {
    await tester.openNewTransaction();
    await tester.pick(selectOf(pt.transactionFormAccount), 'Cartão Roxo');
    await tester.type(pt.transactionFormAmount, '10000');
    await tester.pick(
      selectOf(pt.transactionFormInstallments),
      pt.transactionFormInstallmentsCount(3),
    );
    // The form's end in view: a control half out of the scrolled sheet
    // reads as a short tap target.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await tester.settle();
  }

  /// The question of how far a change to the TV's installment goes.
  Future<void> scope(WidgetTester tester) async {
    await tester.openTransaction('TV');
    await tester.type(pt.transactionFormAmount, '13000');
    await tester.tap(find.text(pt.transactionFormSave));
    await tester.settle();
    expect(find.text(pt.transactionScopeEditTitle), findsOneWidget);
  }

  for (final brightness in Brightness.values) {
    for (final (name, size) in sizes) {
      group('${brightness.name} $name', () {
        testWidgets('the list', (tester) async {
          await pumpTransactions(tester, size: size, brightness: brightness);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('a purchase in installments', (tester) async {
          await pumpTransactions(tester, size: size, brightness: brightness);
          await installments(tester);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('a transfer to the card', (tester) async {
          await pumpTransactions(tester, size: size, brightness: brightness);
          await tester.openNewTransaction();
          await tester.tap(find.text(pt.transactionKind('transfer')).last);
          await tester.pump();
          await tester.pick(
            selectOf(pt.transactionFormToAccount),
            'Cartão Roxo',
          );
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the filters', (tester) async {
          await pumpTransactions(
            tester,
            size: size,
            brightness: brightness,
            location: '/transactions?kind=expense&tag=casa',
          );
          await expectGuidelines(tester, phone: name == 'phone');
          await tester.tapLabel(pt.transactionsFiltersActive(2));
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the scope question', (tester) async {
          await pumpTransactions(tester, size: size, brightness: brightness);
          await scope(tester);
          await expectGuidelines(tester, phone: name == 'phone');
        });
      });
    }
  }

  for (final (name, size) in sizes) {
    testWidgets('copes with twice the text size on a $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpTransactions(
        tester,
        size: size,
        location: '/transactions?tag=casa',
      );
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.transactionsFilterRemove('#casa'));
      expect(tester.takeException(), isNull);
      await installments(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(pt.appCancel).last);
      await tester.settle();
      await tester.tap(find.text(pt.formDiscard));
      await tester.settle();
      await tester.tapLabel(pt.transactionsFiltersActive(0));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(pt.transactionsFiltersApply));
      await tester.settle();
      await scope(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
