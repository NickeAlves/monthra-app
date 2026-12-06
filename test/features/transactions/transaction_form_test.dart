import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/forms/money_field.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/transactions_page.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/transaction_store.dart';
import 'transactions_test_helpers.dart';

const _path = '/api/v1/transactions';

/// "Pay invoice" of the demo card's open invoice (December 2026).
const _payment = TransactionPreset(
  kind: TransactionKind.transfer,
  toAccountId: 'acc-card',
  amount: 85089,
  toInvoiceMonth: YearMonth(2026, 12),
);

/// Opens the form of a new transaction from [preset] over the page.
Future<void> _openPreset(WidgetTester tester, TransactionPreset preset) async {
  final context = tester.element(find.byType(TransactionsPage));
  unawaited(showTransactionForm(context, preset: preset));
  await tester.settle();
  expect(find.text(pt.transactionFormCreate), findsOneWidget);
}

/// Whether [select] shows [text].
Finder _shows(Finder select, String text) =>
    find.descendant(of: select, matching: find.text(text));

void main() {
  group('a new transaction', () {
    testWidgets('an expense on the first open account, today', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.type(pt.transactionFormAmount, '4567');
      await tester.type(pt.transactionFormDescription, ' Feira ');
      await tester.pick(selectOf(pt.transactionFormCategory), 'Mercado');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();

      expect(sentTo(server, 'POST', _path).single.data, {
        'kind': 'expense',
        'accountId': 'acc-checking',
        'amount': 4567,
        'date': '2026-11-23',
        'categoryId': 'cat-groceries',
        'description': 'Feira',
      });
      expect(find.text(pt.transactionCreated), findsOneWidget);
      expect(find.text('Feira'), findsOneWidget);
    });

    testWidgets('the next one starts on the account used last', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.tap(find.text(pt.transactionKind('income')).last);
      await tester.pump();
      await tester.type(pt.transactionFormAmount, '10000');
      await tester.pick(selectOf(pt.transactionFormCategory), 'Renda extra');
      await tester.pick(selectOf(pt.transactionFormAccount), 'Reserva');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      expect(
        (sentTo(server, 'POST', _path).single.data! as Map)['accountId'],
        'acc-savings',
      );

      await tester.openNewTransaction();
      expect(
        find.descendant(
          of: selectOf(pt.transactionFormAccount),
          matching: find.text('Reserva'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('income lists the income categories', (tester) async {
      await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.tap(find.text(pt.transactionKind('income')).last);
      await tester.pump();
      await tester.tap(selectOf(pt.transactionFormCategory));
      await tester.pumpAndSettle();
      expect(find.text('Salário'), findsWidgets);
      expect(find.text('Mercado'), findsNothing);
    });

    testWidgets('without a category of the type it points to them', (
      tester,
    ) async {
      final server = ProfileServer(
        categories: [
          for (final c in ProfileServer().categories)
            if (c['kind'] == 'expense') c,
        ],
      );
      await pumpTransactions(tester, server: server);
      await tester.openNewTransaction();
      await tester.tap(find.text(pt.transactionKind('income')).last);
      await tester.pump();
      expect(find.text(pt.transactionFormNoCategories), findsOneWidget);

      await tester.tap(find.text(pt.transactionFormManageCategories));
      await tester.settle();
      expect(tester.appLocation.path, '/categories');
    });

    testWidgets('a transfer between currencies asks what arrived', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.tap(find.text(pt.transactionKind('transfer')).last);
      await tester.pump();
      expect(find.text(pt.transactionFormCategory), findsNothing);
      await tester.pick(
        selectOf(pt.transactionFormFromAccount),
        'Conta em dólar',
      );
      await tester.pick(selectOf(pt.transactionFormToAccount), 'Banco Azul');
      expect(find.text(pt.transactionFormToAmount), findsOneWidget);
      await tester.type(pt.transactionFormAmount, '20000');

      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      expect(sentTo(server, 'POST', _path), isEmpty);
      expect(find.text(pt.errorFieldRequired), findsOneWidget);

      await tester.type(pt.transactionFormToAmount, '104000');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      expect(sentTo(server, 'POST', _path).single.data, {
        'kind': 'transfer',
        'accountId': 'acc-usd',
        'amount': 20000,
        'date': '2026-11-23',
        'toAccountId': 'acc-checking',
        'toAmount': 104000,
      });
    });

    testWidgets('a transfer to the card pays the last closed invoice', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.tap(find.text(pt.transactionKind('transfer')).last);
      await tester.pump();
      await tester.pick(selectOf(pt.transactionFormToAccount), 'Cartão Roxo');
      expect(
        find.descendant(
          of: selectOf(pt.transactionFormToInvoice),
          matching: find.text('Novembro de 2026'),
        ),
        findsOneWidget,
      );
      await tester.type(pt.transactionFormAmount, '85089');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      final body = sentTo(server, 'POST', _path).single.data! as Map;
      expect(body['toAccountId'], 'acc-card');
      // The default is the server's to pick.
      expect(body.containsKey('toInvoiceMonth'), isFalse);
    });

    testWidgets('a purchase in installments on the card', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.pick(selectOf(pt.transactionFormAccount), 'Cartão Roxo');
      expect(
        find.descendant(
          of: selectOf(pt.transactionFormInvoice),
          matching: find.text('Dezembro de 2026'),
        ),
        findsOneWidget,
      );
      await tester.type(pt.transactionFormAmount, '10000');
      await tester.pick(selectOf(pt.transactionFormCategory), 'Lazer');
      await tester.pick(
        selectOf(pt.transactionFormInstallments),
        pt.transactionFormInstallmentsCount(3),
      );

      expect(find.text(pt.transactionFormTotal), findsOneWidget);
      expect(find.text(pt.transactionFormFirstInvoice), findsOneWidget);
      expect(
        findAmount(
          '${pt.transactionFormPlanUneven(brl(3334), 2, brl(3333))}. '
          '${pt.transactionFormPlanLast('23 de jan. de 2027')}',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      final body = sentTo(server, 'POST', _path).single.data! as Map;
      expect(body['installments'], 3);
      expect(body['amount'], 10000);
      expect(body.containsKey('invoiceMonth'), isFalse);
      expect(find.text(pt.transactionCreatedInstallments(3)), findsOneWidget);
    });

    testWidgets('an invoice picked goes with it', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.pick(selectOf(pt.transactionFormAccount), 'Cartão Roxo');
      await tester.pick(selectOf(pt.transactionFormInvoice), 'Janeiro de 2027');
      await tester.type(pt.transactionFormAmount, '5000');
      await tester.pick(selectOf(pt.transactionFormCategory), 'Lazer');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      expect(
        (sentTo(server, 'POST', _path).single.data! as Map)['invoiceMonth'],
        '2027-01',
      );
    });

    testWidgets("the server's field errors show under their fields", (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      server.fail(
        _path,
        Reply.problem(
          422,
          'validation_failed',
          errors: [
            {'field': 'description', 'code': 'too_long'},
          ],
        ),
      );
      await tester.openNewTransaction();
      await tester.type(pt.transactionFormAmount, '100');
      await tester.pick(selectOf(pt.transactionFormCategory), 'Mercado');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      expect(find.text(pt.errorTooLong(200)), findsOneWidget);
      expect(find.text(pt.transactionFormCreate), findsOneWidget);
    });

    testWidgets('closing with changes asks first', (tester) async {
      await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.type(pt.transactionFormAmount, '100');
      await tester.tap(find.text(pt.appCancel));
      await tester.settle();
      expect(find.text(pt.formDiscardTitle), findsOneWidget);
      await tester.tap(find.text(pt.formDiscard));
      await tester.settle();
      expect(find.text(pt.transactionFormCreate), findsNothing);
    });
  });

  group('a transaction', () {
    testWidgets('saves only what changed', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('Aluguel');
      expect(find.text(pt.transactionFormKindFixed), findsOneWidget);
      expect(find.text(pt.transactionFormInstallments), findsNothing);
      await tester.type(pt.transactionFormAmount, '260000');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();

      final sent = sentTo(server, 'PATCH', '$_path/t-rent').single;
      expect(sent.data, {'amount': 260000});
      expect(sent.query, isEmpty);
      expect(find.text(pt.transactionSaved), findsOneWidget);
    });

    testWidgets('saving nothing sends nothing', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('Aluguel');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();
      expect(sentTo(server, 'PATCH', '$_path/t-rent'), isEmpty);
      expect(find.text(pt.transactionFormEditTitle), findsNothing);
    });

    testWidgets('an installment asks how far a change goes', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('TV');
      expect(
        find.textContaining(pt.transactionFormInstallmentOf(2, 3)),
        findsOneWidget,
      );
      await tester.type(pt.transactionFormAmount, '13000');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();

      expect(find.text(pt.transactionScopeEditTitle), findsOneWidget);
      for (final scope in ['this', 'future', 'all']) {
        expect(find.text(pt.transactionScope(scope)), findsOneWidget);
      }
      expect(sentTo(server, 'PATCH', '$_path/t-tv-2'), isEmpty);
      await tester.tap(find.text(pt.transactionScope('future')));
      await tester.settle();

      expect(sentTo(server, 'PATCH', '$_path/t-tv-2').single.query, {
        'scope': 'future',
      });
      final amounts = {
        for (final t in server.transactions.items)
          if (t['description'] == 'TV') t['id']: t['amount'],
      };
      expect(amounts, {'t-tv-1': 12000, 't-tv-2': 13000, 't-tv-3': 13000});
    });

    testWidgets('cancelling the question keeps the form', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('TV');
      await tester.type(pt.transactionFormAmount, '13000');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();
      await tester.tap(find.text(pt.appCancel).last);
      await tester.settle();
      expect(sentTo(server, 'PATCH', '$_path/t-tv-2'), isEmpty);
      expect(find.text(pt.transactionFormEditTitle), findsOneWidget);
    });

    testWidgets('moving an installment takes the whole purchase', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('TV');
      await tester.pick(selectOf(pt.transactionFormAccount), 'Banco Azul');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();

      expect(
        find.textContaining(pt.transactionScopeAccountMoves),
        findsOneWidget,
      );
      expect(find.text(pt.transactionScope('this')), findsNothing);
      await tester.tap(find.text(pt.transactionScope('all')));
      await tester.settle();
      final sent = sentTo(server, 'PATCH', '$_path/t-tv-2').single;
      expect(sent.query, {'scope': 'all'});
      expect(sent.data, {'accountId': 'acc-checking'});
    });

    testWidgets("an occurrence's new day is its own: no question", (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('Streaming');
      expect(find.textContaining(pt.transactionFormRecurring), findsOneWidget);
      await tester.tap(find.byType(ShadDatePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('13').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();

      expect(find.text(pt.transactionScopeEditTitle), findsNothing);
      final sent = sentTo(server, 'PATCH', '$_path/t-stream').single;
      expect(sent.data, {'date': '2026-11-13'});
      expect(sent.query, isEmpty);
    });

    testWidgets('deletes one after asking', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('Aluguel');
      await tester.tap(find.text(pt.transactionFormDelete));
      await tester.settle();
      expect(find.text(pt.transactionDeleteTitle), findsOneWidget);
      await tester.tap(find.text(pt.transactionDeleteConfirm).last);
      await tester.settle();

      expect(sentTo(server, 'DELETE', '$_path/t-rent').single.query, isEmpty);
      expect(find.text(pt.transactionDeleted), findsOneWidget);
      expect(find.text('Aluguel'), findsNothing);
    });

    testWidgets('deletes as much of a series as asked', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.openTransaction('TV');
      await tester.tap(find.text(pt.transactionFormDelete));
      await tester.settle();
      expect(find.text(pt.transactionScopeDeleteTitle), findsOneWidget);
      await tester.tap(find.text(pt.transactionScope('all')));
      await tester.settle();

      expect(sentTo(server, 'DELETE', '$_path/t-tv-2').single.query, {
        'scope': 'all',
      });
      expect(
        server.transactions.items.where((t) => t['description'] == 'TV'),
        isEmpty,
      );
      expect(find.text('TV'), findsNothing);
    });

    testWidgets('an imported one keeps the bank amount and day', (
      tester,
    ) async {
      final server = ProfileServer(
        transactions: [
          transactionJson(
            id: 't-bank',
            kind: 'expense',
            accountId: 'acc-checking',
            categoryId: 'cat-groceries',
            amount: 2500,
            date: '2026-11-20',
            description: 'Padaria',
            source: 'open_finance',
          ),
        ],
      );
      await pumpTransactions(tester, server: server);
      expect(find.text(pt.accountsImported), findsOneWidget);
      await tester.openTransaction('Padaria');
      expect(find.text(pt.transactionFormImported), findsOneWidget);
      expect(tester.widget<MoneyField>(find.byType(MoneyField)).enabled, false);
      expect(
        tester
            .widget<ShadDatePickerFormField>(
              find.byType(ShadDatePickerFormField),
            )
            .enabled,
        false,
      );
    });
  });

  group('a preset', () {
    testWidgets('pays the invoice from an account that is not a card', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      // The card was used last: it still never pays itself.
      ProviderScope.containerOf(tester.element(find.byType(TransactionsPage)))
          .read(lastTransactionAccountProvider.notifier)
          .remember('acc-card');
      await _openPreset(tester, _payment);
      expect(
        _shows(selectOf(pt.transactionFormFromAccount), 'Banco Azul'),
        findsOne,
      );
      expect(
        _shows(selectOf(pt.transactionFormToAccount), 'Cartão Roxo'),
        findsOne,
      );
      expect(
        _shows(selectOf(pt.transactionFormToInvoice), 'Dezembro de 2026'),
        findsOne,
      );

      // Another day keeps the invoice being paid.
      await tester.tap(find.byType(ShadDatePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('13').last);
      await tester.pumpAndSettle();
      expect(
        _shows(selectOf(pt.transactionFormToInvoice), 'Dezembro de 2026'),
        findsOne,
      );

      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      final body = sentTo(server, 'POST', _path).single.data! as Map;
      expect(body['kind'], 'transfer');
      expect(body['accountId'], 'acc-checking');
      expect(body['toAccountId'], 'acc-card');
      expect(body['amount'], 85089);
      expect(body['date'], '2026-11-13');
      expect(body['toInvoiceMonth'], '2026-12');
      expect(find.text(pt.transactionCreated), findsOneWidget);
    });

    testWidgets('another destination drops the invoice', (tester) async {
      final server = await pumpTransactions(tester);
      await _openPreset(tester, _payment);
      await tester.pick(selectOf(pt.transactionFormToAccount), 'Reserva');
      expect(find.text(pt.transactionFormToInvoice), findsNothing);
      await tester.pick(selectOf(pt.transactionFormToAccount), 'Cartão Roxo');
      // Back to the invoice the day pays: the last one closed.
      expect(
        _shows(selectOf(pt.transactionFormToInvoice), 'Novembro de 2026'),
        findsOne,
      );

      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      final body = sentTo(server, 'POST', _path).single.data! as Map;
      expect(body.containsKey('toInvoiceMonth'), isFalse);
    });

    testWidgets('from another currency the amount is what arrives', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await _openPreset(
        tester,
        const TransactionPreset(
          kind: TransactionKind.transfer,
          accountId: 'acc-usd',
          toAccountId: 'acc-card',
          amount: 85089,
          toInvoiceMonth: YearMonth(2026, 12),
        ),
      );
      expect(
        _shows(selectOf(pt.transactionFormFromAccount), 'Conta em dólar'),
        findsOne,
      );
      await tester.type(pt.transactionFormAmount, '16000');
      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      final body = sentTo(server, 'POST', _path).single.data! as Map;
      expect(body['accountId'], 'acc-usd');
      expect(body['amount'], 16000);
      expect(body['toAmount'], 85089);
      expect(body['toInvoiceMonth'], '2026-12');
    });
  });
}
