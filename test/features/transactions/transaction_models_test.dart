import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';

import '../../helpers/finance_fixtures.dart';
import '../../helpers/transaction_store.dart';

Transaction _demo(String id) =>
    Transaction.fromJson(demoTransactions().firstWhere((t) => t['id'] == id));

void main() {
  group('Transaction', () {
    test('reads every field of the API', () {
      final tv = _demo('t-tv-2');
      expect(tv.kind, TransactionKind.expense);
      expect(tv.currency, Currency.brl);
      expect(tv.date, DateTime(2026, 11, 23));
      expect(tv.invoiceMonth, const YearMonth(2026, 12));
      expect(
        tv.installment,
        const Installment(groupId: 'g-tv', number: 2, count: 3),
      );
      expect(tv.inSeries, isTrue);
      expect(tv.imported, isFalse);

      final exchange = _demo('t-exchange');
      expect(exchange.isTransfer, isTrue);
      expect(exchange.toCurrency, Currency.brl);
      expect(exchange.toAmount, 104000);
      expect(exchange.categoryId, isNull);

      final stream = _demo('t-stream');
      expect(stream.recurrence?.id, 'r-stream');
      expect(stream.recurrence?.occurrenceDate, DateTime(2026, 11, 12));
    });

    test("signs each leg from an account's side", () {
      final salary = _demo('t-salary');
      expect(salary.signedFor('acc-checking'), 850000);
      expect(salary.signedFor('acc-savings'), 0);
      expect(_demo('t-rent').signedFor('acc-checking'), -250000);

      final savings = _demo('t-savings');
      expect(savings.signedFor('acc-checking'), -100000);
      expect(savings.signedFor('acc-savings'), 100000);

      // Between currencies each side counts its own leg.
      final exchange = _demo('t-exchange');
      expect(exchange.signedFor('acc-usd'), -20000);
      expect(exchange.currencyFor('acc-usd'), Currency.usd);
      expect(exchange.signedFor('acc-checking'), 104000);
      expect(exchange.currencyFor('acc-checking'), Currency.brl);
      expect(exchange.signedFor('acc-card'), 0);

      final unknown = Transaction.fromJson(
        transactionJson(
          id: 't1',
          kind: 'adjustment',
          accountId: 'a',
          amount: 1,
          date: '2026-11-01',
        ),
      );
      expect(unknown.signedFor('a'), 0);
    });

    test('an unknown kind or source still reads; no description in logs', () {
      final t = Transaction.fromJson({
        ...transactionJson(
          id: 't1',
          kind: 'adjustment',
          accountId: 'a',
          amount: 1,
          date: '2026-11-01',
          description: 'Secret',
        ),
        'source': 'import',
      });
      expect(t.kind, TransactionKind.unknown);
      expect(t.source, TransactionSource.unknown);
      expect(t.toString(), isNot(contains('Secret')));
    });
  });

  group('TransactionDraft', () {
    test('an expense sends its category, never transfer fields', () {
      final draft = TransactionDraft(
        kind: TransactionKind.expense,
        accountId: 'acc-card',
        amount: 36000,
        date: DateTime(2026, 11, 23),
        categoryId: 'cat-leisure',
        toAccountId: 'acc-savings',
        toAmount: 1,
        toInvoiceMonth: const YearMonth(2026, 12),
        description: 'TV',
        tags: const ['casa'],
        installments: 3,
      );
      expect(draft.toJson(), {
        'kind': 'expense',
        'accountId': 'acc-card',
        'amount': 36000,
        'date': '2026-11-23',
        'categoryId': 'cat-leisure',
        'description': 'TV',
        'tags': ['casa'],
        'installments': 3,
      });
    });

    test('installments go only on an expense, from two', () {
      Map<String, Object?> json(TransactionKind kind, int n) =>
          TransactionDraft(
            kind: kind,
            accountId: 'a',
            amount: 100,
            date: DateTime(2026, 11),
            categoryId: 'c',
            installments: n,
          ).toJson();
      expect(json(TransactionKind.expense, 1), isNot(contains('installments')));
      expect(json(TransactionKind.income, 3), isNot(contains('installments')));
    });

    test('a transfer sends where it goes, never a category', () {
      final draft = TransactionDraft(
        kind: TransactionKind.transfer,
        accountId: 'acc-checking',
        amount: 50000,
        date: DateTime(2026, 11, 23),
        categoryId: 'cat-housing',
        toAccountId: 'acc-card',
        toAmount: 50000,
        toInvoiceMonth: const YearMonth(2026, 11),
      );
      expect(draft.toJson(), {
        'kind': 'transfer',
        'accountId': 'acc-checking',
        'amount': 50000,
        'date': '2026-11-23',
        'toAccountId': 'acc-card',
        'toAmount': 50000,
        'toInvoiceMonth': '2026-11',
      });
    });

    test('an invoice goes only when picked', () {
      final draft = TransactionDraft(
        kind: TransactionKind.expense,
        accountId: 'acc-card',
        amount: 100,
        date: DateTime(2026, 11, 23),
        categoryId: 'c',
        invoiceMonth: const YearMonth(2027, 1),
      );
      expect(draft.toJson()['invoiceMonth'], '2027-01');
    });
  });

  group('TransactionChanges.between', () {
    final dinner = _demo('t-dinner');
    TransactionDraft same({
      int? amount,
      String? accountId,
      DateTime? date,
      YearMonth? invoice,
      List<String>? tags,
      String? description,
    }) => TransactionDraft(
      kind: dinner.kind,
      accountId: accountId ?? dinner.accountId,
      amount: amount ?? dinner.amount,
      date: date ?? dinner.date,
      categoryId: dinner.categoryId,
      invoiceMonth: invoice,
      description: description ?? dinner.description,
      tags: tags ?? dinner.tags,
    );

    test('nothing changed sends nothing', () {
      expect(
        TransactionChanges.between(before: dinner, after: same()).isEmpty,
        isTrue,
      );
    });

    test('sends only what changed', () {
      final changes = TransactionChanges.between(
        before: dinner,
        after: same(
          amount: 15000,
          date: DateTime(2026, 11, 22),
          tags: const ['jantar'],
          description: 'Jantar fora',
        ),
      );
      expect(changes.toJson(), {
        'amount': 15000,
        'date': '2026-11-22',
        'description': 'Jantar fora',
        'tags': ['jantar'],
      });
    });

    test('an invoice goes only when picked and different', () {
      expect(
        TransactionChanges.between(
          before: dinner,
          after: same(invoice: const YearMonth(2026, 12)),
        ).isEmpty,
        isTrue,
      );
      expect(
        TransactionChanges.between(
          before: dinner,
          after: same(invoice: const YearMonth(2027, 1)),
        ).toJson(),
        {'invoiceMonth': '2027-01'},
      );
    });

    test('an expense never sends transfer fields', () {
      final changes = TransactionChanges.between(
        before: dinner,
        after: TransactionDraft(
          kind: TransactionKind.expense,
          accountId: dinner.accountId,
          amount: dinner.amount,
          date: dinner.date,
          categoryId: dinner.categoryId,
          toAccountId: 'acc-savings',
          toAmount: 5,
          description: dinner.description,
        ),
      );
      expect(changes.isEmpty, isTrue);
    });
  });

  group('TransactionsQuery', () {
    test('reads the address, dropping what the API would refuse', () {
      final query = TransactionsQuery.fromUri(
        Uri.parse(
          '/transactions?month=2026-10&account=acc-card&category=cat-dining'
          '&kind=expense&tag=%20Casa%20&q=%20jantar%20',
        ),
        testMonth,
      );
      expect(
        query,
        const TransactionsQuery(
          month: YearMonth(2026, 10),
          accountId: 'acc-card',
          categoryId: 'cat-dining',
          kind: TransactionKind.expense,
          tag: 'casa',
          search: 'jantar',
        ),
      );
      expect(query.filterCount, 5);

      final bad = TransactionsQuery.fromUri(
        Uri.parse('/transactions?month=2026-13&kind=adjustment&q=%20&tag='),
        testMonth,
      );
      expect(bad, const TransactionsQuery(month: testMonth));
      expect(bad.hasFilters, isFalse);
    });

    test('writes its address, without the current month', () {
      const query = TransactionsQuery(
        month: testMonth,
        kind: TransactionKind.income,
        search: 'salário',
      );
      expect(
        query.location(testMonth),
        '/transactions?kind=income&q=sal%C3%A1rio',
      );
      expect(
        query.copyWith(month: const YearMonth(2026, 10)).location(testMonth),
        '/transactions?month=2026-10&kind=income&q=sal%C3%A1rio',
      );
      expect(query.cleared.location(testMonth), '/transactions');
      expect(
        TransactionsQuery.fromUri(
          Uri.parse(query.location(testMonth)),
          testMonth,
        ),
        query,
      );
    });

    test('takes an invoice only with its card', () {
      final query = TransactionsQuery.fromUri(
        Uri.parse(
          '/transactions?account=acc-card&invoice=2026-12&month=2026-10',
        ),
        testMonth,
      );
      expect(query.invoice, const YearMonth(2026, 12));
      expect(query.filterCount, 2);
      // The invoice stands for the month in the address.
      expect(
        query.location(testMonth),
        '/transactions?account=acc-card&invoice=2026-12',
      );
      expect(
        TransactionsQuery.fromUri(
          Uri.parse(query.location(testMonth)),
          testMonth,
        ),
        query.copyWith(month: testMonth),
      );
      expect(query.toApi(), {'invoice': '2026-12', 'accountId': 'acc-card'});
      expect(
        query.cleared,
        const TransactionsQuery(month: YearMonth(2026, 12)),
      );

      expect(
        TransactionsQuery.fromUri(
          Uri.parse('/transactions?invoice=2026-12'),
          testMonth,
        ).invoice,
        isNull,
      );
      expect(
        TransactionsQuery.fromUri(
          Uri.parse('/transactions?account=acc-card&invoice=2026-13'),
          testMonth,
        ).invoice,
        isNull,
      );
    });

    test("asks the API for the month's days", () {
      const query = TransactionsQuery(
        month: YearMonth(2027, 2),
        accountId: 'acc-card',
        tag: 'casa',
      );
      expect(query.toApi(), {
        'from': '2027-02-01',
        'to': '2027-02-28',
        'accountId': 'acc-card',
        'tag': 'casa',
      });
    });
  });

  group('InstallmentPlan', () {
    test('the first installment takes the leftover cents', () {
      final plan = InstallmentPlan.split(10000, 3, DateTime(2026, 11, 23))!;
      expect(plan.amounts, [3334, 3333, 3333]);
      expect(plan.amounts.reduce((a, b) => a + b), 10000);
      expect(plan.first, 3334);
      expect(plan.each, 3333);
      expect(plan.dates, [
        DateTime(2026, 11, 23),
        DateTime(2026, 12, 23),
        DateTime(2027, 1, 23),
      ]);
    });

    test('a day past the end of a shorter month is its last day', () {
      final plan = InstallmentPlan.split(400, 4, DateTime(2026, 11, 30))!;
      expect(plan.amounts, [100, 100, 100, 100]);
      expect(plan.dates, [
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 30),
        DateTime(2027, 1, 30),
        DateTime(2027, 2, 28),
      ]);
    });

    test('none the server would refuse', () {
      final day = DateTime(2026, 11);
      expect(InstallmentPlan.split(2, 3, day), isNull);
      expect(InstallmentPlan.split(1000, 1, day), isNull);
      expect(InstallmentPlan.split(1000, 49, day), isNull);
      expect(InstallmentPlan.split(48, 48, day), isNotNull);
    });
  });

  group('allowedScopes', () {
    const every = [
      TransactionScope.only,
      TransactionScope.future,
      TransactionScope.all,
    ];
    test('outside a series, that one alone', () {
      expect(
        allowedScopes(_demo('t-dinner'), const TransactionChanges(amount: 1)),
        [TransactionScope.only],
      );
    });

    test('an installment moved to another account takes the purchase', () {
      final tv = _demo('t-tv-2');
      expect(allowedScopes(tv, const TransactionChanges(amount: 1)), every);
      expect(
        allowedScopes(tv, TransactionChanges(date: DateTime(2026, 11, 20))),
        every,
      );
      expect(
        allowedScopes(tv, const TransactionChanges(accountId: 'acc-checking')),
        [TransactionScope.all],
      );
    });

    test("an occurrence's day and invoice are its own", () {
      final stream = _demo('t-stream');
      expect(
        allowedScopes(stream, const TransactionChanges(amount: 4990)),
        every,
      );
      expect(
        allowedScopes(stream, TransactionChanges(date: DateTime(2026, 11, 13))),
        [TransactionScope.only],
      );
      expect(
        allowedScopes(
          stream,
          const TransactionChanges(invoiceMonth: YearMonth(2026, 12)),
        ),
        [TransactionScope.only],
      );
      expect(
        allowedScopes(
          stream,
          const TransactionChanges(
            accountId: 'acc-card',
            invoiceMonth: YearMonth(2026, 12),
          ),
        ),
        every,
      );
    });
  });

  group('endOfDayBalances', () {
    Transaction t(
      String id,
      String date,
      int amount, {
      String kind = 'expense',
    }) => Transaction.fromJson(
      transactionJson(
        id: id,
        kind: kind,
        accountId: 'a',
        amount: amount,
        date: date,
      ),
    );

    // Newest first, as the API lists them; two on the 10th.
    final items = [
      t('t4', '2026-11-20', 500),
      t('t3', '2026-11-10', 200),
      t('t2', '2026-11-10', 1000, kind: 'income'),
      t('t1', '2026-11-02', 300),
    ];

    test("each day's balance is the closing less the later days", () {
      expect(endOfDayBalances(items, accountId: 'a', closing: 10000), {
        DateTime(2026, 11, 20): 10000,
        DateTime(2026, 11, 10): 10500,
        DateTime(2026, 11, 2): 9700,
      });
    });

    test('a day cut by the page end is already right', () {
      expect(
        endOfDayBalances(
          items.take(2).toList(),
          accountId: 'a',
          closing: 10000,
        ),
        {DateTime(2026, 11, 20): 10000, DateTime(2026, 11, 10): 10500},
      );
    });
  });

  test('groupEntriesByDay keeps the order and splits by civil day', () {
    List<ListEntry> entries(Iterable<String> ids) => [
      for (final id in ids) (transaction: _demo(id), projected: false),
    ];
    final days = groupEntriesByDay(
      entries(['t-tv-2', 't-market', 't-dinner', 't-exchange']),
    );
    expect(days.map((d) => d.day), [
      DateTime(2026, 11, 23),
      DateTime(2026, 11, 22),
      DateTime(2026, 11, 21),
      DateTime(2026, 11, 18),
    ]);
    expect(days.map((d) => d.items.length), [1, 1, 1, 1]);
    expect(
      groupEntriesByDay(entries(['t-tv-2', 't-tv-2'])).single.items,
      hasLength(2),
    );
  });
}
