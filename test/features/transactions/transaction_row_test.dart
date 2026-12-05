import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';

import '../../helpers/finance_fixtures.dart';
import '../../helpers/frame.dart';
import '../../helpers/transaction_store.dart';
import '../accounts/accounts_test_helpers.dart';

Future<void> _pumpRows(
  WidgetTester tester,
  List<String> ids, {
  String? perspective,
}) async {
  final all = {
    for (final t in demoTransactions()) t['id']: Transaction.fromJson(t),
  };
  await tester.pumpFrame(
    SingleChildScrollView(
      child: Column(
        children: [
          for (final id in ids)
            TransactionRow(
              transaction: all[id]!,
              accounts: {
                for (final a in demoAccounts().map(Account.fromJson)) a.id: a,
              },
              categories: {
                for (final c in demoCategories().map(Category.fromJson))
                  c.id: c,
              },
              today: testNow,
              perspective: perspective,
              onPressed: () {},
            ),
        ],
      ),
    ),
    size: const Size(800, 900),
  );
}

void main() {
  testWidgets('in the list a transfer shows what left, unsigned', (
    tester,
  ) async {
    await _pumpRows(tester, ['t-savings', 't-rent']);
    expect(findAmount(brl(100000)), findsOneWidget);
    expect(findAmount('−${brl(250000)}'), findsOneWidget);
    expect(find.textContaining('Aluguel'), findsOneWidget);
    expect(find.textContaining('Moradia · Banco Azul'), findsOneWidget);
  });

  testWidgets("from an account's side transfers carry their sign", (
    tester,
  ) async {
    await _pumpRows(tester, [
      't-savings',
      't-exchange',
      't-rent',
    ], perspective: 'acc-checking');
    // Out to savings, in from the dollars (in reais), and the rent.
    expect(findAmount('−${brl(100000)}'), findsOneWidget);
    expect(findAmount('+${brl(104000)}'), findsOneWidget);
    expect(findAmount('−${brl(250000)}'), findsOneWidget);
    // The page is the account: its name leaves the rent's details, a
    // transfer keeps its route, and the dollars say what they were.
    expect(find.textContaining('Moradia · Banco Azul'), findsNothing);
    expect(find.textContaining('Banco Azul → Reserva'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data ?? '')
                .replaceAll(' ', ' ')
                .contains(
                  'Conta em dólar → Banco Azul · '
                  '${brl(20000, Currency.usd)} enviados',
                ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the sending side of an exchange keeps its own currency', (
    tester,
  ) async {
    await _pumpRows(tester, ['t-exchange'], perspective: 'acc-usd');
    expect(findAmount('−${brl(20000, Currency.usd)}'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data ?? '').replaceAll(' ', ' ').contains('recebidos'),
      ),
      findsOneWidget,
    );
  });
}
