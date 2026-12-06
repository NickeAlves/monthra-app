import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/app.dart';
import '../../helpers/auth_fixtures.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/transaction_store.dart';
import 'recurrences_test_helpers.dart';

/// The button labeled [label], if any.
Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(ShadButton));

void main() {
  group('a recurrence page', () {
    testWidgets('sums it up, with the next days and what it recorded', (
      tester,
    ) async {
      await pumpRecurrences(tester, location: '/recurrences/r-stream');

      expect(find.text('Streaming'), findsWidgets);
      expect(find.text('Todo mês · dia 12'), findsWidgets);
      expect(find.text('Banco Azul'), findsOneWidget);
      expect(find.text('Assinaturas'), findsWidgets);
      expect(find.text('12 de set. de 2026'), findsOneWidget);
      expect(find.text(pt.recurrenceDetailNoEnd), findsOneWidget);
      expect(find.text('Sáb., 12 de dez.'), findsWidgets);

      // The next five, within a year.
      expect(find.text(pt.recurrenceDetailUpcoming), findsOneWidget);
      for (final day in [
        'Ter., 12 de jan. de 2027',
        'Sex., 12 de mar. de 2027',
      ]) {
        expect(find.text(day), findsOneWidget);
      }
      expect(find.text('Seg., 12 de abr. de 2027'), findsOneWidget);
      expect(find.text('Qua., 12 de mai. de 2027'), findsNothing);

      // What it recorded: the demo's November occurrence.
      expect(find.byType(TransactionRow), findsOneWidget);
      expect(
        tester
            .widget<TransactionRow>(find.byType(TransactionRow))
            .transaction
            .id,
        't-stream',
      );
    });

    testWidgets('reads what it recorded in pages', (tester) async {
      final server = ProfileServer(
        me: meJson(),
        transactions: [
          for (var i = 0; i < 60; i++)
            transactionJson(
              id: 't-rent-${i.toString().padLeft(2, '0')}',
              kind: 'expense',
              accountId: 'acc-checking',
              categoryId: 'cat-housing',
              amount: 250000,
              date: civilDate(const YearMonth(2021, 12).addMonths(i).day(10)),
              description: 'Aluguel',
              recurrence: {'id': 'r-rent', 'occurrenceDate': '2026-01-10'},
            ),
        ],
      );
      await pumpRecurrences(
        tester,
        server: server,
        location: '/recurrences/r-rent',
      );

      expect(find.byType(TransactionRow), findsNWidgets(50));
      final page = find
          .ancestor(
            of: find.byType(TransactionRow).first,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(page, const Offset(0, -20000));
      await tester.settle();
      expect(find.byType(TransactionRow), findsNWidgets(60));
      final reads = sentTo(server, 'GET', '/api/v1/transactions');
      expect(reads.first.query, {
        'recurrenceId': 'r-rent',
        'asOf': '2026-11-23',
      });
      expect(reads.last.query['cursor'], '50');
    });

    testWidgets('ends it today after asking', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );

      await tester.tap(find.text(pt.recurrenceStop));
      await tester.settle();
      expect(find.text(pt.recurrenceStopTitle), findsOneWidget);
      await tester.tap(find.text(pt.recurrenceStop).last);
      await tester.settle();

      expect(
        sentTo(server, 'PATCH', '/api/v1/recurrences/r-rent').single.data,
        {'endDate': '2026-11-23'},
      );
      expect(find.text(pt.recurrenceStoppedToast), findsOneWidget);
      expect(
        find.text(pt.recurrencesEndedOn('23 de nov. de 2026')),
        findsOneWidget,
      );
      // Ended: nothing to end any more.
      expect(_button(pt.recurrenceStop), findsNothing);
    });

    testWidgets('a refused end says so and stays', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );
      server.fail(
        '/api/v1/recurrences/r-rent',
        Reply.problem(
          422,
          'validation_failed',
          errors: [
            {'field': 'endDate', 'code': 'invalid'},
          ],
        ),
      );

      await tester.tap(find.text(pt.recurrenceStop));
      await tester.settle();
      await tester.tap(find.text(pt.recurrenceStop).last);
      await tester.settle();

      expect(find.text(pt.recurrenceActionFailed), findsOneWidget);
      expect(find.text(pt.recurrenceStoppedToast), findsNothing);
      expect(tester.appLocation.path, '/recurrences/r-rent');
      // Read again, in case it changed elsewhere.
      expect(sentTo(server, 'GET', '/api/v1/recurrences'), hasLength(2));
    });

    testWidgets('one that has not started cannot end', (tester) async {
      await pumpRecurrences(tester, location: '/recurrences/r-course');

      expect(_button(pt.recurrenceEdit), findsOneWidget);
      expect(_button(pt.recurrenceStop), findsNothing);
      expect(_button(pt.recurrenceDelete), findsOneWidget);
      expect(find.text(pt.recurrenceDetailCreatedEmpty), findsOneWidget);
      // On the card: each next one names its invoice.
      expect(
        find.text('${pt.transactionFormInvoice} · dez. de 2026'),
        findsOneWidget,
      );
    });

    testWidgets('cancelling the question sends nothing', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );

      await tester.tap(find.text(pt.recurrenceDelete));
      await tester.settle();
      await tester.tap(find.text(pt.appCancel));
      await tester.settle();

      expect(sentTo(server, 'DELETE', '/api/v1/recurrences/r-rent'), isEmpty);
      expect(tester.appLocation.path, '/recurrences/r-rent');
    });

    testWidgets('deletes it, keeping what it recorded', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-stream',
      );

      await tester.tap(find.text(pt.recurrenceDelete));
      await tester.settle();
      expect(find.text(pt.recurrenceDeleteTitle), findsOneWidget);
      await tester.tap(find.text(pt.recurrenceDelete).last);
      await tester.settle();

      expect(
        sentTo(server, 'DELETE', '/api/v1/recurrences/r-stream'),
        hasLength(1),
      );
      expect(tester.appLocation.path, '/recurrences');
      expect(find.text(pt.recurrenceDeletedToast), findsOneWidget);
      expect(
        server.transactions.items.map((t) => t['id']),
        contains('t-stream'),
      );
    });

    testWidgets('"Edit" opens its form', (tester) async {
      await pumpRecurrences(tester, location: '/recurrences/r-rent');

      await tester.tap(find.text(pt.recurrenceEdit));
      await tester.settle();

      expect(find.text(pt.transactionFormEditRecurrence), findsOneWidget);
      expect(find.text(pt.transactionFormNextOccurrence), findsOneWidget);
    });

    testWidgets('an occurrence opens its form, which leads back', (
      tester,
    ) async {
      await pumpRecurrences(tester, location: '/recurrences/r-stream');

      await tester.ensureVisible(find.byType(TransactionRow));
      await tester.tap(find.byType(TransactionRow));
      await tester.settle();
      expect(find.text(pt.transactionFormEditTitle), findsOneWidget);
      expect(find.text(pt.transactionFormSeeRecurrence), findsOneWidget);
      await tester.tap(find.text(pt.transactionFormSeeRecurrence));
      await tester.settle();
      expect(find.text(pt.transactionFormEditTitle), findsNothing);
      expect(tester.appLocation.path, '/recurrences/r-stream');
    });

    testWidgets('one that is gone says so', (tester) async {
      await pumpRecurrences(tester, location: '/recurrences/r-gone');

      expect(find.text(pt.recurrenceNotFoundTitle), findsWidgets);
      await tester.tap(find.text(pt.recurrencesTitle).last);
      await tester.settle();
      expect(tester.appLocation.path, '/recurrences');
    });
  });
}
