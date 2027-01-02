import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/accounts/presentation/account_detail_page.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';

import '../../helpers/app.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';
import '../transactions/transactions_test_helpers.dart';

/// The `GET /accounts/{id}` reads of [id] (the statement's edges).
List<Map<String, String>> _balanceReads(ProfileServer server, String id) =>
    sentTo(server, 'GET', '/api/v1/accounts/$id').map((r) => r.query).toList();

/// The demo accounts with the card archived.
List<Map<String, Object?>> _archivedCard() => [
  for (final a in demoAccounts())
    if (a['id'] == 'acc-card') {...a, 'archived': true} else a,
];

void main() {
  group('an account', () {
    testWidgets(
      "lists the month from its side, each day's balance at its end",
      (tester) async {
        final server = await pumpAccounts(
          tester,
          location: '/accounts/acc-checking',
          size: tall,
        );
        expect(sentTo(server, 'GET', '/api/v1/transactions').single.query, {
          'from': '2026-11-01',
          'to': '2026-11-30',
          'accountId': 'acc-checking',
          'asOf': '2026-11-23',
        });
        expect(
          _balanceReads(server, 'acc-checking'),
          unorderedEquals([
            {'asOf': '2026-10-31'},
            {'asOf': '2026-11-30'},
          ]),
        );
        expect(find.text(pt.accountStatementTitle), findsOneWidget);

        // Opening: today's balance less November up to today; closing: plus
        // the gym fee scheduled for the 28th and Friday's transfer to
        // savings, which the recurrence will record on the 27th.
        expect(find.text(pt.accountStatementOpening), findsOneWidget);
        expect(findAmount(brl(-30922)), findsOneWidget);
        expect(find.text(pt.accountStatementClosing), findsOneWidget);
        expect(findAmount(brl(507420 - 50000)), findsOneWidget);
        expect(find.text(pt.recurrencesProjected), findsOneWidget);
        expect(findAmount('−${brl(50000)}'), findsOneWidget);
        for (final balance in [
          457420,
          473410,
          523410,
          569088,
          465088,
          565088,
          569078,
          819078,
        ]) {
          expect(
            findAmount(pt.accountStatementDayBalance(brl(balance))),
            findsOneWidget,
            reason: '$balance',
          );
        }

        // Out to savings, in from the dollars, the rent, the salary.
        expect(findAmount('−${brl(100000)}'), findsOneWidget);
        expect(findAmount('+${brl(104000)}'), findsOneWidget);
        expect(findAmount('−${brl(250000)}'), findsOneWidget);
        expect(findAmount('+${brl(850000)}'), findsOneWidget);
        // The card's dinner is not this account's.
        expect(find.text('Jantar'), findsNothing);
        expect(find.text(pt.invoicesTitle), findsNothing);
      },
    );

    testWidgets('a later month counts what the recurrences will record', (
      tester,
    ) async {
      final server = await pumpAccounts(
        tester,
        location: '/accounts/acc-checking?month=2026-12',
        size: tall,
      );
      expect(
        sentTo(server, 'GET', '/api/v1/recurrences/upcoming').single.query,
        {'from': '2026-12-01', 'to': '2026-12-31', 'asOf': '2026-11-23'},
      );
      // Nothing recorded on it after November: the server's balance on both
      // edges is November's closing (507420). The opening takes Friday's
      // transfer of the 27th; the closing all of December too: the salary,
      // the rent, the streaming and four more transfers.
      const recorded = 507420;
      const opening = recorded - 50000;
      const closing = opening + 850000 - 250000 - 3990 - 4 * 50000;
      expect(find.text(pt.accountStatementOpening), findsOneWidget);
      expect(findAmount(brl(opening)), findsOneWidget);
      expect(findAmount(brl(closing)), findsOneWidget);
      expect(find.text(pt.recurrencesProjected), findsNWidgets(7));
      // Each day's balance at its end, the 25th back to the 4th.
      for (final balance in [
        closing,
        closing + 50000,
        closing + 100000,
        closing + 103990,
        closing + 153990,
        closing + 403990,
        // The 4th: the salary not in yet, that Friday's transfer out.
        opening - 50000,
      ]) {
        expect(
          findAmount(pt.accountStatementDayBalance(brl(balance))),
          findsOneWidget,
          reason: '$balance',
        );
      }
      // The dollars' cloud plan and the card's course are not this
      // account's.
      expect(find.text('Nuvem'), findsNothing);
      expect(find.text('Curso de inglês'), findsNothing);
    });

    testWidgets("the statement's month moves with the address", (tester) async {
      final server = await pumpAccounts(
        tester,
        location: '/accounts/acc-checking',
        size: tall,
      );
      await tester.tapLabel(pt.dashboardPreviousMonth);
      expect(
        tester.appLocation.toString(),
        '/accounts/acc-checking?month=2026-10',
      );
      expect(sentTo(server, 'GET', '/api/v1/transactions').last.query, {
        'from': '2026-10-01',
        'to': '2026-10-31',
        'accountId': 'acc-checking',
        'asOf': '2026-11-23',
      });
      expect(find.text('Farmácia'), findsOneWidget);
      expect(find.text('Supermercado'), findsNothing);

      await tester.tapLabel(pt.dashboardThisMonth);
      expect(tester.appLocation.toString(), '/accounts/acc-checking');
      expect(find.text('Supermercado'), findsOneWidget);
    });

    testWidgets('"See in Transactions" opens its month there', (tester) async {
      await pumpAccounts(
        tester,
        location: '/accounts/acc-checking?month=2026-10',
        size: tall,
      );
      await tester.tap(find.text(pt.accountStatementSeeAll));
      await tester.settle();
      expect(
        tester.appLocation.toString(),
        '/transactions?month=2026-10&account=acc-checking',
      );
      expect(find.text('Farmácia'), findsOneWidget);
    });

    testWidgets('an empty month offers a transaction from the account', (
      tester,
    ) async {
      await pumpAccounts(
        tester,
        location: '/accounts/acc-savings?month=2027-03',
        server: ProfileServer(recurrences: []),
        size: tall,
      );
      expect(find.text(pt.transactionsEmptyTitle('Março de 2027')), findsOne);
      expect(find.text(pt.accountStatementEmptyMessage), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.text(pt.shellNewTransaction),
        ),
      );
      await tester.settle();
      expect(find.text(pt.transactionFormCreate), findsOneWidget);
      expect(
        find.descendant(
          of: selectOf(pt.transactionFormAccount),
          matching: find.text('Reserva'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('reads the next page near the end', (tester) async {
      final server = ProfileServer(transactions: manyTransactions(60));
      await pumpAccounts(
        tester,
        server: server,
        location: '/accounts/acc-checking',
      );
      await tester.scrollToEnd();
      final reads = sentTo(server, 'GET', '/api/v1/transactions');
      expect(reads, hasLength(2));
      expect(reads.last.query['cursor'], '50');
      await tester.scrollTo(find.text('Compra 0'));
      expect(find.text('Compra 0'), findsOneWidget);
    });

    testWidgets('a long month builds only the rows near the screen', (
      tester,
    ) async {
      await pumpAccounts(
        tester,
        server: ProfileServer(
          transactions: manyTransactions(300),
          recurrences: [],
        ),
        location: '/accounts/acc-checking',
        size: phone,
      );
      await tester.scrollToEnd(
        onScreen: () => expect(tester.builtRows, lessThan(maxBuiltRows)),
      );
      expect(find.text('Compra 0'), findsOneWidget);
    });

    testWidgets('a write reads the statement again', (tester) async {
      final server = await pumpAccounts(
        tester,
        location: '/accounts/acc-checking',
        size: tall,
      );
      await tester.openTransaction('Supermercado');
      await tester.type(pt.transactionFormAmount, '40000');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();
      expect(sentTo(server, 'GET', '/api/v1/transactions'), hasLength(2));
      expect(findAmount('−${brl(40000)}'), findsOneWidget);
      expect(_balanceReads(server, 'acc-checking'), hasLength(4));
    });
  });

  group('a card', () {
    testWidgets("lists the invoice's entries between it and its months", (
      tester,
    ) async {
      final server = await pumpAccounts(
        tester,
        location: '/accounts/acc-card',
        size: tall,
      );
      expect(sentTo(server, 'GET', '/api/v1/transactions').single.query, {
        'invoice': '2026-12',
        'accountId': 'acc-card',
        'asOf': '2026-11-23',
      });
      // No balances: the invoice's summary has them.
      expect(_balanceReads(server, 'acc-card'), isEmpty);
      expect(find.text(pt.accountStatementOpening), findsNothing);
      expect(find.text('Jantar'), findsOneWidget);
      expect(find.text('TV'), findsOneWidget);
      expect(findAmount('−${brl(12990)}'), findsOneWidget);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top(pt.invoicesTitle), lessThan(top(pt.invoiceEntriesTitle)));
      expect(top(pt.invoiceEntriesTitle), lessThan(top(pt.invoicesAround)));

      await tester.tap(find.text(pt.accountStatementSeeAll));
      await tester.settle();
      expect(
        tester.appLocation.toString(),
        '/transactions?account=acc-card&invoice=2026-12',
      );
    });

    testWidgets(
      'the open invoice lists the charges still to come, with a note',
      (tester) async {
        await pumpAccounts(tester, location: '/accounts/acc-card', size: tall);
        // The course starts on December 1st, before the invoice closes on
        // the 3rd; January's falls on the next one.
        final course = find.descendant(
          of: find.ancestor(
            of: find.text(pt.recurrencesProjected),
            matching: find.byType(TransactionRow),
          ),
          matching: find.text('Curso de inglês'),
        );
        expect(course, findsOneWidget);
        expect(findAmount(pt.invoiceScheduled(brl(19000))), findsOneWidget);
        // The total stays what is recorded.
        expect(find.text(pt.invoiceTotal), findsOneWidget);
      },
    );

    testWidgets('an invoice with nothing still to come has no note', (
      tester,
    ) async {
      await pumpAccounts(
        tester,
        location: '/accounts/acc-card?invoice=2026-11',
        size: tall,
      );
      expect(find.text(pt.recurrencesProjected), findsNothing);
      expect(find.textContaining('previsto'), findsNothing);
    });

    testWidgets('another invoice lists its own entries', (tester) async {
      final server = await pumpAccounts(
        tester,
        location: '/accounts/acc-card',
        size: tall,
      );
      await tester.tapLabel(pt.invoicesNext);
      expect(
        sentTo(server, 'GET', '/api/v1/transactions').last.query['invoice'],
        '2027-01',
      );
      expect(find.text('Jantar'), findsNothing);
      expect(find.text('TV'), findsOneWidget);
      expect(find.text(pt.invoicePay), findsNothing);
    });

    testWidgets('an empty invoice says so', (tester) async {
      await pumpAccounts(
        tester,
        location: '/accounts/acc-card?invoice=2027-06',
        size: tall,
      );
      expect(find.text(pt.invoiceEntriesEmptyTitle), findsOneWidget);
      // A card's entries come from purchases: no shortcut here.
      expect(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.text(pt.shellNewTransaction),
        ),
        findsNothing,
      );
    });

    testWidgets('pays what is left of the invoice', (tester) async {
      final server = await pumpAccounts(
        tester,
        location: '/accounts/acc-card',
        size: tall,
      );
      final invoiceReads = sentTo(
        server,
        'GET',
        '/api/v1/accounts/acc-card/invoices',
      ).length;
      await tester.tap(find.text(pt.invoicePay));
      await tester.settle();
      expect(find.text(pt.transactionFormCreate), findsOneWidget);
      expect(
        find.descendant(
          of: selectOf(pt.transactionFormFromAccount),
          matching: find.text('Banco Azul'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: selectOf(pt.transactionFormToInvoice),
          matching: find.text('Dezembro de 2026'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text(pt.transactionFormCreate));
      await tester.settle();
      final body =
          sentTo(server, 'POST', '/api/v1/transactions').single.data! as Map;
      expect(body['kind'], 'transfer');
      expect(body['accountId'], 'acc-checking');
      expect(body['toAccountId'], 'acc-card');
      expect(body['amount'], 85089);
      expect(body['toInvoiceMonth'], '2026-12');

      // The invoice and its entries read again, the payment among them.
      expect(
        sentTo(server, 'GET', '/api/v1/accounts/acc-card/invoices').length,
        greaterThan(invoiceReads),
      );
      expect(findAmount('+${brl(85089)}'), findsOneWidget);
    });

    testWidgets('nothing to pay, nothing offered', (tester) async {
      // Paid, upcoming, and the open one of a card put away.
      await pumpAccounts(
        tester,
        location: '/accounts/acc-card?invoice=2026-10',
        size: tall,
      );
      expect(find.text(pt.invoicePay), findsNothing);
    });

    testWidgets('an archived card offers no payment', (tester) async {
      await pumpAccounts(
        tester,
        server: ProfileServer(accounts: _archivedCard()),
        location: '/accounts/acc-card',
        size: tall,
      );
      expect(find.text(pt.invoiceRemaining), findsOneWidget);
      expect(find.text(pt.invoicePay), findsNothing);
    });

    testWidgets('a long invoice builds only the rows near the screen, the '
        'months around it below', (tester) async {
      await pumpAccounts(
        tester,
        server: ProfileServer(
          transactions: [
            for (final t in manyTransactions(300, accountId: 'acc-card'))
              {...t, 'invoiceMonth': '2026-12'},
          ],
          recurrences: [],
        ),
        location: '/accounts/acc-card',
        size: phone,
      );
      await tester.scrollToEnd(
        onScreen: () => expect(tester.builtRows, lessThan(maxBuiltRows)),
      );
      await tester.scrollTo(find.text(pt.invoicesAround));
      expect(find.text(pt.invoicesAround), findsOneWidget);
    });
  });

  test('a month address leaves out the current one', () {
    expect(
      AccountDetailPage.monthLocation(
        'acc-checking',
        const YearMonth(2026, 10),
        testMonth,
      ),
      '/accounts/acc-checking?month=2026-10',
    );
    expect(
      AccountDetailPage.monthLocation('acc-checking', testMonth, testMonth),
      '/accounts/acc-checking',
    );
    expect(
      AccountDetailPage.monthOf(Uri.parse('/accounts/a?month=2026-10')),
      const YearMonth(2026, 10),
    );
  });
}
