import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrences_view.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

import '../../helpers/recurrence_store.dart';

Recurrence _of(String id) =>
    Recurrence.fromJson(demoRecurrences().firstWhere((r) => r['id'] == id));

void main() {
  group('Recurrence', () {
    test('reads the API shape', () {
      final rent = _of('r-rent');
      expect(rent.kind, TransactionKind.expense);
      expect(rent.currency, Currency.brl);
      expect(rent.frequency, RecurrenceFrequency.monthly);
      expect(rent.interval, 1);
      expect(rent.startDate, DateTime(2026, 6, 10));
      expect(rent.endDate, isNull);
      expect(rent.nextDate, DateTime(2026, 12, 10));
      expect(rent.lastDate, DateTime(2026, 11, 10));
      expect(rent.active, isTrue);
      expect(rent.toString(), isNot(contains('Aluguel')));

      final magazine = _of('r-magazine');
      expect(magazine.active, isFalse);
      expect(magazine.endDate, DateTime(2026, 8, 15));
    });

    test('keeps a frequency newer than the app', () {
      final json = {...demoRecurrences().first, 'frequency': 'hourly'};
      expect(Recurrence.fromJson(json).frequency, RecurrenceFrequency.unknown);
    });

    test('an upcoming occurrence names its recurrence and invoice', () {
      final o = UpcomingOccurrence.fromJson({
        'recurrenceId': 'r-course',
        'date': '2026-12-01',
        'kind': 'expense',
        'accountId': 'acc-card',
        'currency': 'BRL',
        'categoryId': 'cat-leisure',
        'toAccountId': null,
        'toCurrency': null,
        'amount': 19000,
        'toAmount': null,
        'description': 'Curso de inglês',
        'tags': <String>[],
        'invoiceMonth': '2027-01',
        'toInvoiceMonth': null,
      });
      expect(o.date, DateTime(2026, 12));
      expect(o.invoiceMonth.toString(), '2027-01');
      expect(o.isTransfer, isFalse);
    });
  });

  group('RecurrenceDraft', () {
    test('an expense sends its category, the rule and an end day', () {
      final draft = RecurrenceDraft(
        kind: TransactionKind.expense,
        accountId: 'acc-checking',
        amount: 250000,
        startDate: DateTime(2026, 12, 10),
        frequency: RecurrenceFrequency.monthly,
        categoryId: 'cat-housing',
        toAccountId: 'acc-savings',
        description: 'Aluguel',
        tags: const ['casa'],
        endDate: DateTime(2027, 12, 10),
      );
      expect(draft.toJson(), {
        'kind': 'expense',
        'accountId': 'acc-checking',
        'amount': 250000,
        'categoryId': 'cat-housing',
        'description': 'Aluguel',
        'tags': ['casa'],
        'frequency': 'monthly',
        'interval': 1,
        'startDate': '2026-12-10',
        'endDate': '2027-12-10',
      });
    });

    test('a transfer sends where it goes, a count and no category', () {
      final draft = RecurrenceDraft(
        kind: TransactionKind.transfer,
        accountId: 'acc-usd',
        amount: 20000,
        startDate: DateTime(2026, 11, 27),
        frequency: RecurrenceFrequency.weekly,
        interval: 2,
        categoryId: 'cat-housing',
        toAccountId: 'acc-checking',
        toAmount: 104000,
        count: 6,
      );
      expect(draft.toJson(), {
        'kind': 'transfer',
        'accountId': 'acc-usd',
        'amount': 20000,
        'toAccountId': 'acc-checking',
        'toAmount': 104000,
        'frequency': 'weekly',
        'interval': 2,
        'startDate': '2026-11-27',
        'count': 6,
      });
    });
  });

  group('RecurrenceChanges', () {
    RecurrenceDraft draftOf(
      Recurrence r, {
      int? amount,
      RecurrenceFrequency? frequency,
      DateTime? endDate,
      bool keepEnd = true,
    }) => RecurrenceDraft(
      kind: r.kind,
      accountId: r.accountId,
      amount: amount ?? r.amount,
      startDate: r.startDate,
      frequency: frequency ?? r.frequency,
      interval: r.interval,
      categoryId: r.categoryId,
      toAccountId: r.toAccountId,
      toAmount: r.toAmount,
      description: r.description,
      tags: r.tags,
      endDate: endDate ?? (keepEnd ? r.endDate : null),
    );

    test('nothing changed sends nothing', () {
      final rent = _of('r-rent');
      expect(
        RecurrenceChanges.between(before: rent, after: draftOf(rent)).isEmpty,
        isTrue,
      );
    });

    test('only what changed goes out', () {
      final rent = _of('r-rent');
      final changes = RecurrenceChanges.between(
        before: rent,
        after: draftOf(
          rent,
          amount: 270000,
          frequency: RecurrenceFrequency.yearly,
          endDate: DateTime(2027, 6, 10),
        ),
      );
      expect(changes.toJson(), {
        'amount': 270000,
        'frequency': 'yearly',
        'endDate': '2027-06-10',
      });
    });

    test('a removed end is an empty endDate', () {
      final course = _of('r-course');
      final changes = RecurrenceChanges.between(
        before: course,
        after: draftOf(course, keepEnd: false),
      );
      expect(changes.toJson(), {'endDate': ''});
    });

    test('the start goes out only when a next day was picked', () {
      final rent = _of('r-rent');
      expect(
        RecurrenceChanges.between(
          before: rent,
          after: draftOf(rent),
          startDate: DateTime(2026, 12, 15),
        ).toJson(),
        {'startDate': '2026-12-15'},
      );
      expect(
        RecurrenceChanges.between(
          before: rent,
          after: draftOf(rent),
          startDate: rent.startDate,
        ).isEmpty,
        isTrue,
      );
    });

    test(
      'a transfer never sends a category, an expense never where it goes',
      () {
        final savings = _of('r-savings');
        final changes = RecurrenceChanges.between(
          before: savings,
          after: RecurrenceDraft(
            kind: savings.kind,
            accountId: savings.accountId,
            amount: savings.amount,
            startDate: savings.startDate,
            frequency: savings.frequency,
            categoryId: 'cat-housing',
            toAccountId: 'acc-usd',
          ),
        );
        expect(changes.toJson(), {'toAccountId': 'acc-usd'});
      },
    );
  });

  group('monthlyEquivalent', () {
    Recurrence every(String frequency, int interval, int amount) =>
        Recurrence.fromJson({
          ...demoRecurrences().first,
          'frequency': frequency,
          'interval': interval,
          'amount': amount,
        });

    test('weighs each frequency over an average month', () {
      expect(monthlyEquivalent(every('monthly', 1, 10000)), 10000);
      expect(monthlyEquivalent(every('monthly', 2, 10000)), 5000);
      expect(monthlyEquivalent(every('yearly', 1, 120000)), 10000);
      // 365.2425 / 12 / 7 weeks a month.
      expect(monthlyEquivalent(every('weekly', 1, 10000)), 43481);
      expect(monthlyEquivalent(every('weekly', 2, 10000)), 21741);
      expect(monthlyEquivalent(every('daily', 1, 100)), 3044);
      expect(monthlyEquivalent(every('hourly', 1, 100)), 0);
    });
  });

  group('RecurrencesView', () {
    final all = [for (final r in demoRecurrences()) Recurrence.fromJson(r)];

    test('splits the active ones by kind, by next day, the ended apart', () {
      final view = RecurrencesView.build(all, preferred: Currency.brl);
      expect(view.expense.map((r) => r.id), [
        'r-course',
        'r-rent',
        'r-stream',
        'r-cloud',
      ]);
      expect(view.income.map((r) => r.id), ['r-salary']);
      expect(view.transfer.map((r) => r.id), ['r-savings']);
      expect(view.ended.map((r) => r.id), ['r-magazine']);
      expect(view.total, 7);
      expect(view.canCreate, isTrue);
    });

    test('adds the monthly totals per currency, the preferred first', () {
      final view = RecurrencesView.build(all, preferred: Currency.usd);
      expect(view.totals.map((t) => t.currency), [Currency.usd, Currency.brl]);
      final brl = view.totals.last;
      expect(brl.expense, 19000 + 250000 + 3990);
      expect(brl.income, 850000);
      expect(view.totals.first.expense, 1500);
      expect(view.totals.first.income, 0);
    });

    test('the cap counts the ended ones', () {
      final many = [
        for (var i = 0; i < RecurrenceLimits.maxRecurrences; i++)
          all.last.copyWith(id: 'r-$i'),
      ];
      final view = RecurrencesView.build(many);
      expect(view.canCreate, isFalse);
      expect(view.totals, isEmpty);
    });
  });
}
