import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';

import '../../helpers/transaction_store.dart';

Transaction _t(
  String id,
  String date, {
  String kind = 'expense',
  String accountId = 'a',
  int amount = 100,
  String? toAccountId,
  String? categoryId = 'cat-food',
  String? invoiceMonth,
  String? toInvoiceMonth,
  String description = '',
  List<String> tags = const [],
}) => Transaction.fromJson(
  transactionJson(
    id: id,
    kind: kind,
    accountId: accountId,
    amount: amount,
    date: date,
    toAccountId: toAccountId,
    toCurrency: toAccountId == null ? null : 'BRL',
    toAmount: toAccountId == null ? null : amount,
    categoryId: kind == 'transfer' ? null : categoryId,
    invoiceMonth: invoiceMonth,
    toInvoiceMonth: toInvoiceMonth,
    description: description,
    tags: tags,
  ),
);

void main() {
  final today = DateTime(2026, 11, 23);
  const november = YearMonth(2026, 11);

  group('UpcomingOccurrence.asTransaction', () {
    test('is the transaction its recurrence will record', () {
      final o = UpcomingOccurrence.fromJson({
        'recurrenceId': 'r-savings',
        'date': '2026-11-27',
        'kind': 'transfer',
        'accountId': 'acc-checking',
        'currency': 'BRL',
        'categoryId': null,
        'toAccountId': 'acc-card',
        'toCurrency': 'BRL',
        'amount': 50000,
        'toAmount': 50000,
        'description': 'Fatura',
        'tags': ['casa'],
        'invoiceMonth': null,
        'toInvoiceMonth': '2026-11',
      });
      final t = o.asTransaction();
      expect(t.id, 'upcoming:r-savings:2026-11-27');
      expect(t.kind, TransactionKind.transfer);
      expect(t.date, DateTime(2026, 11, 27));
      expect(t.toAccountId, 'acc-card');
      expect(t.toInvoiceMonth, november);
      expect(t.tags, ['casa']);
      expect(t.recurrence?.id, 'r-savings');
      expect(t.recurrence?.occurrenceDate, DateTime(2026, 11, 27));
      expect(t.installment, isNull);
      expect(t.source, TransactionSource.manual);
      expect(t.signedFor('acc-checking'), -50000);
      expect(t.signedFor('acc-card'), 50000);
    });
  });

  group('TransactionsQuery.matches', () {
    final rent = _t(
      'rent',
      '2026-11-28',
      categoryId: 'cat-housing',
      description: 'Aluguel do apartamento',
      tags: ['casa'],
    );
    final transfer = _t(
      'savings',
      '2026-11-27',
      kind: 'transfer',
      toAccountId: 'b',
    );

    test('with no filter everything matches', () {
      const query = TransactionsQuery(month: november);
      expect(query.matches(rent), isTrue);
      expect(query.matches(transfer), isTrue);
    });

    test('the account matches either leg', () {
      expect(
        const TransactionsQuery(
          month: november,
          accountId: 'b',
        ).matches(transfer),
        isTrue,
      );
      expect(
        const TransactionsQuery(month: november, accountId: 'b').matches(rent),
        isFalse,
      );
    });

    test('category, kind and tag', () {
      expect(
        const TransactionsQuery(
          month: november,
          categoryId: 'cat-housing',
        ).matches(rent),
        isTrue,
      );
      expect(
        const TransactionsQuery(
          month: november,
          categoryId: 'cat-food',
        ).matches(rent),
        isFalse,
      );
      expect(
        const TransactionsQuery(
          month: november,
          kind: TransactionKind.transfer,
        ).matches(rent),
        isFalse,
      );
      expect(
        const TransactionsQuery(month: november, tag: 'casa').matches(rent),
        isTrue,
      );
      expect(
        const TransactionsQuery(month: november, tag: 'cas').matches(rent),
        isFalse,
      );
    });

    test('the search finds folded text anywhere in the description', () {
      bool search(String q) =>
          TransactionsQuery(month: november, search: q).matches(rent);
      expect(search('APARTA'), isTrue);
      expect(search('alug'), isTrue);
      expect(search('apártamento'), isTrue);
      expect(search('casa'), isFalse);
    });

    test("an invoice keeps the card's leg or the payment of it", () {
      const query = TransactionsQuery(
        month: YearMonth(2026, 12),
        accountId: 'card',
        invoice: YearMonth(2026, 12),
      );
      expect(
        query.matches(
          _t(
            'stream',
            '2026-11-28',
            accountId: 'card',
            invoiceMonth: '2026-12',
          ),
        ),
        isTrue,
      );
      expect(
        query.matches(
          _t(
            'stream',
            '2026-12-28',
            accountId: 'card',
            invoiceMonth: '2027-01',
          ),
        ),
        isFalse,
      );
      expect(
        query.matches(
          _t(
            'pay',
            '2027-01-08',
            kind: 'transfer',
            toAccountId: 'card',
            toInvoiceMonth: '2026-12',
          ),
        ),
        isTrue,
      );
      expect(
        query.matches(
          _t(
            'pay',
            '2026-12-08',
            kind: 'transfer',
            toAccountId: 'card',
            toInvoiceMonth: '2026-11',
          ),
        ),
        isFalse,
      );
    });
  });

  group('TransactionsQuery.scheduledWindow', () {
    ({DateTime from, DateTime to})? window(TransactionsQuery q) =>
        q.scheduledWindow(today, horizonDays: 366);

    test('this month: from tomorrow to its end', () {
      expect(window(const TransactionsQuery(month: november)), (
        from: DateTime(2026, 11, 24),
        to: DateTime(2026, 11, 30),
      ));
    });

    test('a later month: all of it', () {
      expect(window(const TransactionsQuery(month: YearMonth(2027, 2))), (
        from: DateTime(2027, 2),
        to: DateTime(2027, 2, 28),
      ));
    });

    test('none for a month already over, or past the horizon', () {
      expect(window(const TransactionsQuery(month: YearMonth(2026, 10))), null);
      expect(window(const TransactionsQuery(month: YearMonth(2027, 12))), null);
    });

    test('the month the horizon cuts ends on it', () {
      expect(window(const TransactionsQuery(month: YearMonth(2027, 11))), (
        from: DateTime(2027, 11),
        to: DateTime(2027, 11, 24),
      ));
    });

    test("a card's invoice spans two months before it to the next", () {
      expect(
        window(
          const TransactionsQuery(
            month: YearMonth(2027, 3),
            accountId: 'card',
            invoice: YearMonth(2027, 3),
          ),
        ),
        (from: DateTime(2027), to: DateTime(2027, 4, 30)),
      );
      // The open invoice starts tomorrow.
      expect(
        window(
          const TransactionsQuery(
            month: YearMonth(2026, 12),
            accountId: 'card',
            invoice: YearMonth(2026, 12),
          ),
        ),
        (from: DateTime(2026, 11, 24), to: DateTime(2027, 1, 31)),
      );
    });

    test("none for a recurrence's own list", () {
      expect(
        window(const TransactionsQuery(month: november, recurrenceId: 'r-1')),
        null,
      );
    });
  });

  group('mergeScheduled', () {
    // Newest first, as the API pages them.
    final recorded = [
      _t('t-28', '2026-11-28'),
      _t('t-20', '2026-11-20'),
      _t('t-10', '2026-11-10'),
    ];
    final projected = [
      _t('p-30', '2026-11-30'),
      _t('p-28', '2026-11-28'),
      _t('p-25', '2026-11-25'),
    ];

    String label(ListEntry e) => '${e.transaction.id}${e.projected ? '*' : ''}';

    test('by day, newest first, the recorded first within a day', () {
      expect(mergeScheduled(recorded, projected, complete: true).map(label), [
        'p-30*',
        't-28',
        'p-28*',
        'p-25*',
        't-20',
        't-10',
      ]);
    });

    test('while pages remain, none older than the oldest read', () {
      expect(
        mergeScheduled(
          recorded.take(1).toList(),
          projected,
          complete: false,
        ).map(label),
        ['p-30*', 't-28', 'p-28*'],
      );
      expect(mergeScheduled(const [], projected, complete: false).map(label), [
        'p-30*',
        'p-28*',
        'p-25*',
      ]);
    });

    test("they count in each day's balance", () {
      final entries = mergeScheduled(recorded, projected, complete: true);
      expect(
        endOfDayBalances(
          [for (final e in entries) e.transaction],
          accountId: 'a',
          closing: 10000,
        ),
        {
          DateTime(2026, 11, 30): 10000,
          DateTime(2026, 11, 28): 10100,
          DateTime(2026, 11, 25): 10300,
          DateTime(2026, 11, 20): 10400,
          DateTime(2026, 11, 10): 10500,
        },
      );
    });
  });

  test('chronological: the earliest day first, the recorded first', () {
    final entries = chronological(
      [_t('t-30', '2026-11-30'), _t('t-25', '2026-11-25')],
      [_t('p-25', '2026-11-25'), _t('p-27', '2026-11-27')],
    );
    expect(
      [for (final e in entries) '${e.transaction.id}${e.projected ? '*' : ''}'],
      ['t-25', 'p-25*', 'p-27*', 't-30'],
    );
  });

  test('projectedCharges sums what falls on the invoice, not payments', () {
    const december = YearMonth(2026, 12);
    final projected = [
      _t(
        'a',
        '2026-11-28',
        accountId: 'card',
        amount: 3990,
        invoiceMonth: '2026-12',
      ),
      _t(
        'b',
        '2026-12-05',
        accountId: 'card',
        amount: 19000,
        invoiceMonth: '2026-12',
      ),
      _t(
        'c',
        '2026-12-28',
        accountId: 'card',
        amount: 19000,
        invoiceMonth: '2027-01',
      ),
      _t('d', '2026-11-30', accountId: 'other', amount: 500),
      _t(
        'e',
        '2026-12-08',
        kind: 'transfer',
        accountId: 'bank',
        toAccountId: 'card',
        amount: 80000,
        toInvoiceMonth: '2026-12',
      ),
    ];
    expect(projectedCharges(projected, 'card', december), 3990 + 19000);
    expect(projectedCharges(const [], 'card', december), 0);
  });
}
