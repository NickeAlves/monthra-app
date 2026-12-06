import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';

import '../../helpers/golden.dart';
import 'transactions_test_helpers.dart';

/// What a golden shows on top of the page.
enum _Scene { page, installments, transfer, filters, scope, invoice }

/// Goldens (pt-BR, motion off) of the transactions page on a desktop and a
/// phone (and a card's invoice on a desktop), the form (a card purchase in
/// installments as a dialog and a sheet, a transfer to the card), the
/// filters and the scope question, in both themes.
void main() {
  const scenes = [
    ('transactions_desktop', Size(1280, 1100), _Scene.page),
    ('transactions_phone', Size(390, 1500), _Scene.page),
    ('transaction_form_desktop', Size(1280, 1300), _Scene.installments),
    ('transaction_form_phone', Size(390, 1300), _Scene.installments),
    ('transaction_transfer_desktop', Size(1280, 1100), _Scene.transfer),
    ('transaction_filters_desktop', Size(1280, 900), _Scene.filters),
    ('transaction_scope_phone', Size(390, 844), _Scene.scope),
    ('transactions_invoice_desktop', Size(1280, 900), _Scene.invoice),
  ];

  for (final (name, size, scene) in scenes) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets(brightness.name, tags: ['golden'], (tester) async {
          await pumpTransactions(
            tester,
            size: size,
            brightness: brightness,
            location: switch (scene) {
              _Scene.filters => '/transactions?kind=expense&tag=casa',
              _Scene.invoice =>
                '/transactions?account=acc-card&invoice=2026-12',
              _ => '/transactions',
            },
          );
          switch (scene) {
            case _Scene.page || _Scene.invoice:
              break;
            case _Scene.installments:
              await tester.openNewTransaction();
              await tester.pick(
                selectOf(pt.transactionFormAccount),
                'Cartão Roxo',
              );
              await tester.type(pt.transactionFormAmount, '239990');
              await tester.type(pt.transactionFormDescription, 'Notebook');
              await tester.pick(selectOf(pt.transactionFormCategory), 'Lazer');
              await tester.pick(
                selectOf(pt.transactionFormInstallments),
                pt.transactionFormInstallmentsCount(10),
              );
            case _Scene.transfer:
              await tester.openNewTransaction();
              await tester.tap(find.text(pt.transactionKind('transfer')).last);
              await tester.pump();
              await tester.pick(
                selectOf(pt.transactionFormToAccount),
                'Cartão Roxo',
              );
              await tester.type(pt.transactionFormAmount, '85089');
            case _Scene.filters:
              await tester.tapLabel(pt.transactionsFiltersActive(2));
            case _Scene.scope:
              await tester.openTransaction('TV');
              await tester.type(pt.transactionFormAmount, '13000');
              await tester.tap(find.text(pt.transactionFormSave));
              await tester.settle();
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
