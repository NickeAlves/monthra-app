import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/transactions/presentation/transactions_page.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/transaction_store.dart';
import 'transactions_test_helpers.dart';

/// A month as the invoice chip writes it.
String _month(int year, int month) =>
    DateFormat.yMMM('pt_BR').format(DateTime(year, month));

String _weekday(DateTime day) =>
    toBeginningOfSentenceCase(DateFormat.MMMEd('pt_BR').format(day), 'pt');

void main() {
  testWidgets('lists the month by day, newest first', (tester) async {
    final server = await pumpTransactions(tester, size: tall);
    expect(find.byType(TransactionsPage), findsOneWidget);
    expect(sentTo(server, 'GET', '/api/v1/transactions').single.query, {
      'from': '2026-11-01',
      'to': '2026-11-30',
      'asOf': '2026-11-23',
    });

    // The rest of the month also reads what the recurrences will record.
    expect(sentTo(server, 'GET', '/api/v1/recurrences/upcoming').single.query, {
      'from': '2026-11-24',
      'to': '2026-11-30',
      'asOf': '2026-11-23',
    });

    final headings = [
      _weekday(DateTime(2026, 11, 28)),
      _weekday(DateTime(2026, 11, 27)),
      pt.dayToday,
      pt.dayYesterday,
      _weekday(DateTime(2026, 11, 21)),
    ];
    final tops = [for (final h in headings) tester.getTopLeft(find.text(h)).dy];
    expect(tops, orderedEquals([...tops]..sort()));

    // The scheduled gym fee, the TV's 2nd installment, the exchange.
    expect(find.text(pt.transactionsScheduled), findsOneWidget);
    expect(find.textContaining('Lazer · Cartão Roxo · 2/3'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data ?? '')
                .replaceAll(' ', ' ')
                .contains(
                  'Conta em dólar → Banco Azul · ${brl(104000)} recebidos',
                ),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Streaming'), findsOneWidget);
    // The streaming and Friday's transfer to savings, still to come.
    expect(find.textContaining(pt.transactionsRepeats), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(pt.recurrencesProjected),
          matching: find.byType(TransactionRow),
        ),
        matching: find.textContaining('Banco Azul → Reserva'),
      ),
      findsOneWidget,
    );
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.textContaining('#casa #mercado'), findsOneWidget);
    expect(findAmount('−${brl(45678)}'), findsOneWidget);
    expect(findAmount('+${brl(850000)}'), findsOneWidget);
    // Both transfers to savings (the recorded and the projected one).
    expect(find.text(pt.transactionKind('transfer')), findsNWidgets(2));
    // October's pharmacy stays out.
    expect(find.text('Farmácia'), findsNothing);
  });

  testWidgets('the month moves with the address', (tester) async {
    await pumpTransactions(tester);
    await tester.tapLabel(pt.dashboardPreviousMonth);
    expect(tester.appLocation.toString(), '/transactions?month=2026-10');
    expect(find.text('Farmácia'), findsOneWidget);
    expect(find.text('Supermercado'), findsNothing);

    await tester.tapLabel(pt.dashboardThisMonth);
    expect(tester.appLocation.toString(), '/transactions');
    expect(find.text('Supermercado'), findsOneWidget);
  });

  testWidgets('filters go in the address and come off as chips', (
    tester,
  ) async {
    final server = await pumpTransactions(tester);
    await tester.tap(find.text(pt.transactionsFilters));
    await tester.settle();
    await tester.tap(find.text(pt.transactionKindPlural('income')).last);
    await tester.pump();
    await tester.pick(selectOf(pt.transactionsFilterAccount), 'Banco Azul');
    await tester.tap(find.text(pt.transactionsFiltersApply));
    await tester.settle();

    expect(
      tester.appLocation.toString(),
      '/transactions?account=acc-checking&kind=income',
    );
    expect(sentTo(server, 'GET', '/api/v1/transactions').last.query, {
      'from': '2026-11-01',
      'to': '2026-11-30',
      'accountId': 'acc-checking',
      'kind': 'income',
      'asOf': '2026-11-23',
    });
    expect(find.text('Salário de novembro'), findsOneWidget);
    expect(find.text('Supermercado'), findsNothing);
    expect(find.bySemanticsLabel(pt.transactionsFiltersActive(2)), findsOne);

    await tester.tapLabel(
      pt.transactionsFilterRemove(pt.transactionKindPlural('income')),
    );
    expect(tester.appLocation.toString(), '/transactions?account=acc-checking');
    expect(find.text('Supermercado'), findsOneWidget);

    await tester.tapLabel(pt.transactionsFilterRemove('Banco Azul'));
    expect(tester.appLocation.toString(), '/transactions');
  });

  testWidgets("a card's invoice takes the month's place", (tester) async {
    final server = ProfileServer(
      transactions: [
        ...demoTransactions(),
        transactionJson(
          id: 't-pay',
          kind: 'transfer',
          accountId: 'acc-checking',
          toAccountId: 'acc-card',
          toCurrency: 'BRL',
          amount: 30000,
          toAmount: 30000,
          date: '2026-11-20',
          toInvoiceMonth: '2026-12',
          description: 'Pagamento do cartão',
        ),
      ],
    );
    await pumpTransactions(
      tester,
      server: server,
      location: '/transactions?account=acc-card&invoice=2026-12',
    );
    expect(sentTo(server, 'GET', '/api/v1/transactions').single.query, {
      'invoice': '2026-12',
      'accountId': 'acc-card',
      'asOf': '2026-11-23',
    });
    // Its charges and the payment to it, whatever their month.
    expect(find.text('Jantar'), findsOneWidget);
    expect(find.text('TV'), findsOneWidget);
    expect(find.text('Pagamento do cartão'), findsOneWidget);
    expect(find.text('Supermercado'), findsNothing);
    expect(find.bySemanticsLabel(pt.dashboardPreviousMonth), findsNothing);
    expect(find.bySemanticsLabel(pt.transactionsFiltersActive(2)), findsOne);

    final chip = pt.transactionsInvoiceChip(_month(2026, 12));
    await tester.tapLabel(pt.transactionsFilterRemove(chip));
    expect(
      tester.appLocation.toString(),
      '/transactions?month=2026-12&account=acc-card',
    );
    expect(find.bySemanticsLabel(pt.dashboardPreviousMonth), findsOneWidget);
    expect(find.text('Pagamento do cartão'), findsNothing);
    expect(find.text('Jantar'), findsNothing);
    expect(find.text('TV'), findsOneWidget);
  });

  testWidgets('without its card the invoice goes too', (tester) async {
    await pumpTransactions(
      tester,
      location: '/transactions?account=acc-card&invoice=2026-12',
    );
    await tester.tapLabel(pt.transactionsFilterRemove('Cartão Roxo'));
    expect(tester.appLocation.toString(), '/transactions?month=2026-12');
  });

  testWidgets('an empty invoice says so', (tester) async {
    await pumpTransactions(
      tester,
      location: '/transactions?account=acc-card&invoice=2027-06',
    );
    expect(
      find.text(pt.transactionsInvoiceEmptyTitle(_month(2027, 6))),
      findsOneWidget,
    );
    expect(find.text(pt.transactionsNoMatchTitle), findsNothing);
  });

  testWidgets('the categories follow the type in the filters', (tester) async {
    await pumpTransactions(tester);
    await tester.tap(find.text(pt.transactionsFilters));
    await tester.settle();
    await tester.tap(find.text(pt.transactionKindPlural('transfer')).last);
    await tester.pump();
    expect(find.text(pt.transactionsFilterNoCategory), findsOneWidget);

    await tester.tap(find.text(pt.transactionKindPlural('expense')).last);
    await tester.pump();
    await tester.tap(selectOf(pt.transactionsFilterCategory));
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsWidgets);
    expect(find.text('Salário'), findsNothing);
  });

  testWidgets('the search waits for the typing to stop', (tester) async {
    final server = await pumpTransactions(tester, size: tall);
    final reads = sentTo(server, 'GET', '/api/v1/transactions').length;
    final field = find.descendant(
      of: find.byType(TransactionsPage),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, 'merc');
    await tester.pump(const Duration(milliseconds: 100));
    expect(sentTo(server, 'GET', '/api/v1/transactions'), hasLength(reads));
    await tester.pump(TransactionsPage.searchDelay);
    await tester.settle();

    expect(tester.appLocation.toString(), '/transactions?q=merc');
    expect(
      sentTo(server, 'GET', '/api/v1/transactions').last.query['q'],
      'merc',
    );
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.text('Aluguel'), findsNothing);

    await tester.tapLabel(pt.transactionsClearSearch);
    expect(tester.appLocation.toString(), '/transactions');
    expect(find.text('Aluguel'), findsOneWidget);
  });

  testWidgets('reads the next page near the end of the list', (tester) async {
    final server = ProfileServer(transactions: manyTransactions(60));
    await pumpTransactions(tester, server: server);
    expect(find.byType(TransactionRow), findsWidgets);
    expect(find.text('Compra 0', skipOffstage: false), findsNothing);

    await tester.scrollToEnd();

    final reads = sentTo(server, 'GET', '/api/v1/transactions');
    expect(reads, hasLength(2));
    expect(reads.last.query['cursor'], '50');
    await tester.scrollTo(find.text('Compra 0'));
    expect(find.text('Compra 0'), findsOneWidget);
    expect(find.text(pt.transactionsLoadMore), findsNothing);
  });

  testWidgets('a next page that fails offers to try again', (tester) async {
    final server = ProfileServer(transactions: manyTransactions(60));
    await pumpTransactions(tester, server: server);
    server.fail('/api/v1/transactions', Reply.problem(500, 'internal'));

    // The whole list on screen: its end asks for the next page, and what
    // it says shows without a scroll, which would try again by itself.
    tester.view.physicalSize = const Size(1280, 9000);
    await tester.settle();
    expect(find.text(pt.transactionsLoadMoreError), findsOneWidget);

    await tester.tapLabel(pt.appRetry);
    expect(find.text(pt.transactionsLoadMoreError), findsNothing);
    await tester.scrollTo(find.text('Compra 0'));
    expect(find.text('Compra 0'), findsOneWidget);
  });

  group('a long month on a phone', () {
    Future<ProfileServer> pumpLong(WidgetTester tester, {int count = 600}) =>
        pumpTransactions(
          tester,
          server: ProfileServer(transactions: manyTransactions(count)),
          size: phone,
        );

    testWidgets('builds only the rows near the screen', (tester) async {
      final server = await pumpLong(tester);
      expect(tester.builtRows, inInclusiveRange(5, maxBuiltRows));

      await tester.scrollToEnd(
        onScreen: () => expect(tester.builtRows, lessThan(maxBuiltRows)),
      );
      expect(sentTo(server, 'GET', '/api/v1/transactions'), hasLength(12));
      expect(find.text('Compra 0'), findsOneWidget);
      expect(tester.builtRows, inInclusiveRange(5, maxBuiltRows));
    });

    testWidgets('keeps every day under its heading, in order', (tester) async {
      await pumpLong(tester, count: 120);
      final days = <String>[];
      await tester.scrollToEnd(
        onScreen: () {
          final headings = find.descendant(
            of: find.byType(TransactionDayList),
            matching: find.byWidgetPredicate(
              (w) => w is MonthraSection && w.title != null,
            ),
          );
          for (final e in headings.evaluate()) {
            final text = tester
                .widget<Text>(
                  find
                      .descendant(
                        of: find.byElementPredicate((x) => x == e),
                        matching: find.byType(Text),
                      )
                      .first,
                )
                .data!;
            if (!days.contains(text)) days.add(text);
          }
        },
      );
      final recorded = days.sublist(days.indexOf(pt.dayYesterday));
      expect(recorded, hasLength(22));
      expect(recorded.last, contains('1 de nov.'));
    });

    testWidgets('the next page leaves the scroll where it is', (tester) async {
      await pumpLong(tester);
      final position = tester.pagePosition;
      final before = position.maxScrollExtent;
      position.jumpTo(before - 100);
      await tester.settle();
      expect(position.pixels, before - 100);
      expect(position.maxScrollExtent, greaterThan(before));
    });

    testWidgets('an edit leaves the scroll where it is', (tester) async {
      await pumpLong(tester, count: 40);
      await tester.openTransaction('Compra 10');
      final pixels = tester.pagePosition.pixels;
      expect(pixels, greaterThan(0));
      await tester.type(pt.transactionFormDescription, 'Feira');
      await tester.tap(find.text(pt.transactionFormSave));
      await tester.settle();
      expect(find.text('Feira'), findsOneWidget);
      expect(tester.pagePosition.pixels, pixels);
    });

    testWidgets('another tab and back leaves the scroll where it is', (
      tester,
    ) async {
      await pumpLong(tester);
      tester.pagePosition.jumpTo(1500);
      await tester.settle();
      await tester.tap(find.text(pt.navDashboard).last);
      await tester.settle();
      expect(tester.appLocation.path, '/dashboard');
      await tester.tap(find.text(pt.navTransactions).last);
      await tester.settle();
      expect(tester.pagePosition.pixels, 1500);
    });

    testWidgets('the search keeps its text while the list scrolls', (
      tester,
    ) async {
      await pumpLong(tester, count: 120);
      final field = find.descendant(
        of: find.byType(TransactionsPage),
        matching: find.byType(EditableText),
      );
      await tester.enterText(field, 'compra');
      await tester.pump(TransactionsPage.searchDelay);
      await tester.settle();
      await tester.scrollToEnd();
      tester.pagePosition.jumpTo(0);
      await tester.settle();
      expect(tester.widget<EditableText>(field).controller.text, 'compra');
    });

    testWidgets('Tab goes on past the rows built so far', (tester) async {
      await pumpLong(tester);
      final last = find.byType(TransactionRow, skipOffstage: false).last;
      final id = tester.widget<TransactionRow>(last).transaction.id;
      final seen = <String>{};
      for (var i = 0; i < 80; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final row = primaryFocus?.context
            ?.findAncestorWidgetOfExactType<TransactionRow>();
        if (row != null) seen.add(row.transaction.id);
      }
      expect(seen, contains(id));
      expect(seen.length, greaterThan(30));
      expect(tester.pagePosition.pixels, greaterThan(0));
      await tester.settle();
    });
  });

  testWidgets('an empty month offers a new transaction', (tester) async {
    await pumpTransactions(
      tester,
      location: '/transactions?month=2027-03',
      server: ProfileServer(recurrences: []),
    );
    expect(find.text(pt.transactionsEmptyTitle('Março de 2027')), findsOne);
    // The sidebar's, the header's and the empty state's.
    expect(find.text(pt.shellNewTransaction), findsNWidgets(3));
  });

  testWidgets('filters that leave nothing offer to clear them', (tester) async {
    await pumpTransactions(tester, location: '/transactions?tag=viagem');
    expect(find.text(pt.transactionsNoMatchTitle), findsOneWidget);
    await tester.tap(find.text(pt.transactionsFiltersClear).last);
    await tester.settle();
    expect(tester.appLocation.toString(), '/transactions');
    expect(find.text('Supermercado'), findsOneWidget);
  });

  testWidgets('without accounts it asks for one first', (tester) async {
    await pumpTransactions(
      tester,
      server: ProfileServer(accounts: [], transactions: []),
    );
    expect(find.text(pt.transactionsNoAccountsTitle), findsOneWidget);
    expect(find.text(pt.accountsCreateFirst), findsOneWidget);
    expect(find.text(pt.transactionsFilters), findsNothing);
  });

  testWidgets('a failed read offers to try again', (tester) async {
    final server = ProfileServer()
      ..fail('/api/v1/transactions', Reply.problem(500, 'internal'));
    await pumpTransactions(tester, server: server);
    expect(find.text(pt.transactionsLoadError), findsOneWidget);

    await tester.tapLabel(pt.appRetry);
    expect(find.text('Supermercado'), findsOneWidget);
  });

  testWidgets('another month keeps the list, dimmed, while it loads', (
    tester,
  ) async {
    final server = await pumpTransactions(tester);
    final gate = server.transactions.holdList();
    await tester.tap(find.bySemanticsLabel(pt.dashboardPreviousMonth));
    await tester.pump();
    await tester.pump(Duration.zero);
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.bySemanticsLabel(pt.transactionsLoading), findsOneWidget);

    gate.complete();
    await tester.settle();
    expect(find.text('Farmácia'), findsOneWidget);
    expect(find.bySemanticsLabel(pt.transactionsLoading), findsNothing);
  });

  testWidgets("the dashboard's categories open their transactions", (
    tester,
  ) async {
    await pumpTransactions(tester, location: '/');
    final row = find.text('Moradia').first;
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.settle();
    expect(tester.appLocation.toString(), '/transactions?category=cat-housing');
    expect(find.text('Aluguel'), findsOneWidget);
    expect(find.text('Supermercado'), findsNothing);
    expect(
      find.bySemanticsLabel(pt.transactionsFilterRemove('Moradia')),
      findsOneWidget,
    );
  });

  testWidgets('a phone shows the (+) in the bar, between the entries', (
    tester,
  ) async {
    await pumpTransactions(tester, size: phone);
    final plus = find.bySemanticsLabel(pt.shellNewTransaction);
    expect(plus, findsOneWidget);
    final x = tester.getCenter(plus).dx;
    expect(x, closeTo(phone.width / 2, 1));
    expect(
      tester.getCenter(find.text(pt.navTransactions).last).dx,
      lessThan(x),
    );
    expect(tester.getCenter(find.text(pt.navAccounts)).dx, greaterThan(x));

    await tester.tap(plus);
    await tester.settle();
    expect(find.text(pt.transactionFormCreate), findsOneWidget);
  });

  testWidgets('a desktop opens the form from the sidebar too', (tester) async {
    await pumpTransactions(tester, location: '/accounts');
    await tester.tap(find.text(pt.shellNewTransaction));
    await tester.settle();
    expect(find.text(pt.transactionFormCreate), findsOneWidget);
  });

  group('projected occurrences', () {
    /// The rows marked "Projected" holding [text] (the whole of a title, or
    /// a part of the details with [partial]).
    Finder projectedRow(String text, {bool partial = false}) => find.descendant(
      of: find.ancestor(
        of: find.text(pt.recurrencesProjected),
        matching: find.byType(TransactionRow),
      ),
      matching: partial ? find.textContaining(text) : find.text(text),
    );

    testWidgets('a later month lists what the recurrences will record', (
      tester,
    ) async {
      final server = await pumpTransactions(
        tester,
        location: '/transactions?month=2026-12',
        size: const Size(1280, 2400),
      );
      expect(
        sentTo(server, 'GET', '/api/v1/recurrences/upcoming').single.query,
        {'from': '2026-12-01', 'to': '2026-12-31', 'asOf': '2026-11-23'},
      );
      expect(projectedRow('Salário'), findsOneWidget);
      expect(projectedRow('Aluguel'), findsOneWidget);
      expect(projectedRow('Curso de inglês'), findsOneWidget);
      // The four Fridays' transfers to savings.
      expect(
        projectedRow('Banco Azul → Reserva', partial: true),
        findsNWidgets(4),
      );
      // Newest day first, like the recorded ones.
      expect(
        tester.getTopLeft(find.text('Aluguel')).dy,
        lessThan(tester.getTopLeft(find.text('Salário')).dy),
      );
    });

    testWidgets('they follow the search, asking the server nothing more', (
      tester,
    ) async {
      final server = await pumpTransactions(
        tester,
        location: '/transactions?month=2026-12&q=ALUG',
      );
      expect(projectedRow('Aluguel'), findsOneWidget);
      expect(find.text('Salário'), findsNothing);
      expect(
        sentTo(server, 'GET', '/api/v1/recurrences/upcoming'),
        hasLength(1),
      );
    });

    testWidgets('they follow the account on either leg', (tester) async {
      await pumpTransactions(
        tester,
        location: '/transactions?month=2026-12&account=acc-savings',
        size: const Size(1280, 2400),
      );
      expect(
        projectedRow('Banco Azul → Reserva', partial: true),
        findsNWidgets(4),
      );
      expect(find.text('Aluguel'), findsNothing);
    });

    testWidgets('a month already over asks for none', (tester) async {
      final server = await pumpTransactions(
        tester,
        location: '/transactions?month=2026-10',
      );
      expect(find.text('Farmácia'), findsOneWidget);
      expect(sentTo(server, 'GET', '/api/v1/recurrences/upcoming'), isEmpty);
      expect(find.text(pt.recurrencesProjected), findsNothing);
    });

    testWidgets('a month with only projected ones is not empty', (
      tester,
    ) async {
      await pumpTransactions(
        tester,
        location: '/transactions?month=2027-03',
        size: tall,
      );
      expect(
        find.text(pt.transactionsEmptyTitle('Março de 2027')),
        findsNothing,
      );
      expect(projectedRow('Salário'), findsOneWidget);
    });

    testWidgets('a projected row opens its recurrence', (tester) async {
      await pumpTransactions(
        tester,
        location: '/transactions?month=2026-12',
        size: tall,
      );
      await tester.ensureVisible(find.text('Aluguel'));
      await tester.settle();
      await tester.tap(find.text('Aluguel'));
      await tester.settle();
      expect(tester.appLocation.toString(), '/recurrences/r-rent');
    });

    testWidgets('a failed projection offers to try again', (tester) async {
      final server = ProfileServer()
        ..fail('/api/v1/recurrences/upcoming', Reply.problem(500, 'internal'));
      await pumpTransactions(
        tester,
        location: '/transactions?month=2026-12',
        server: server,
        size: tall,
      );
      expect(find.text(pt.transactionsLoadError), findsOneWidget);

      await tester.tapLabel(pt.appRetry);
      expect(projectedRow('Salário'), findsOneWidget);
    });
  });
}
