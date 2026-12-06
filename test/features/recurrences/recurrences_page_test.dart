import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/recurrences/presentation/widgets/recurrence_rows.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/app.dart';
import '../../helpers/auth_fixtures.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import 'recurrences_test_helpers.dart';

void main() {
  group('the recurrences page', () {
    testWidgets('lists the active ones by kind, the ended last', (
      tester,
    ) async {
      await pumpRecurrences(tester);

      final headings = [
        pt.recurrencesUpcomingTitle(30),
        pt.recurrencesSection('expense'),
        pt.recurrencesSection('income'),
        pt.recurrencesSection('transfer'),
        pt.recurrencesEndedSection,
      ];
      final tops = [
        for (final h in headings) tester.getTopLeft(find.text(h).last).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));

      List<String> titles(Iterable<RecurrenceRow> rows) => [
        for (final row in rows) row.recurrence.id,
      ];
      expect(
        titles(tester.widgetList<RecurrenceRow>(find.byType(RecurrenceRow))),
        [
          'r-course',
          'r-rent',
          'r-stream',
          'r-cloud',
          'r-salary',
          'r-savings',
          'r-magazine',
        ],
      );
      // Its row and its four Fridays ahead.
      expect(find.text('Transferência para Reserva'), findsNWidgets(5));
      expect(
        find.text(
          'Todo mês · dia 10 · Banco Azul · '
          '${pt.recurrencesNext('10 de dez.')}',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(pt.recurrencesEndedOn('15 de ago.')),
        findsOneWidget,
      );
    });

    testWidgets('adds up a month of each currency', (tester) async {
      await pumpRecurrences(tester);

      expect(
        findAmount(pt.recurrencesPerMonth(brl(19000 + 250000 + 3990))),
        findsOneWidget,
      );
      expect(findAmount(pt.recurrencesPerMonth(brl(850000))), findsOneWidget);
      expect(
        findAmount(pt.recurrencesPerMonth(brl(1500, Currency.usd))),
        findsOneWidget,
      );
      expect(find.text(pt.recurrencesTotalsHint), findsOneWidget);
    });

    testWidgets('lists the next 30 days, ten until asked for all', (
      tester,
    ) async {
      final server = ProfileServer(
        me: meJson(),
        recurrences: [
          ...demoRecurrences(),
          recurrenceJson(
            id: 'r-coffee',
            kind: 'expense',
            accountId: 'acc-checking',
            categoryId: 'cat-dining',
            amount: 800,
            description: 'Café',
            frequency: 'daily',
            interval: 3,
            startDate: '2026-11-24',
            nextDate: '2026-11-24',
          ),
        ],
      );
      await pumpRecurrences(tester, server: server);

      expect(find.byType(UpcomingRow), findsNWidgets(10));
      expect(find.text(pt.recurrencesProjected), findsNWidgets(10));
      expect(find.text(pt.dayTomorrow), findsOneWidget);
      // 9 of the demo's and 10 coffees, every third day.
      await tester.tapLabel(pt.recurrencesUpcomingShowAll(19));
      expect(find.byType(UpcomingRow), findsNWidgets(19));
      expect(
        find.textContaining(pt.recurrencesUpcomingShowAll(19)),
        findsNothing,
      );

      final upcoming = sentTo(server, 'GET', '/api/v1/recurrences/upcoming');
      expect(upcoming.single.query, {'to': '2026-12-23', 'asOf': '2026-11-23'});
    });

    testWidgets('a row opens its recurrence, an occurrence too', (
      tester,
    ) async {
      await pumpRecurrences(tester);

      await tester.ensureVisible(find.text('Revista'));
      await tester.tap(find.text('Revista'));
      await tester.settle();
      expect(tester.appLocation.path, '/recurrences/r-magazine');

      await tester.tapLabel(pt.recurrencesTitle);
      final first = find.byType(UpcomingRow).first;
      await tester.ensureVisible(first);
      expect(
        tester.widget<UpcomingRow>(first).occurrence.recurrenceId,
        'r-savings',
      );
      await tester.tap(first);
      await tester.settle();
      expect(tester.appLocation.path, '/recurrences/r-savings');
    });

    testWidgets('"New recurring" opens the form with Repeat on', (
      tester,
    ) async {
      await pumpRecurrences(tester);

      await tester.tap(find.text(pt.recurrencesNew));
      await tester.settle();

      expect(find.text(pt.transactionFormCreateRecurrence), findsOneWidget);
      expect(find.text(pt.transactionFormStartsOn), findsOneWidget);
      expect(find.text(pt.transactionFormFrequency), findsOneWidget);
      expect(find.text(pt.transactionFormInstallments), findsNothing);
    });

    testWidgets('empty, it offers the first one', (tester) async {
      await pumpRecurrences(
        tester,
        server: ProfileServer(me: meJson(), recurrences: []),
      );

      expect(find.text(pt.recurrencesEmptyTitle), findsOneWidget);
      expect(find.text(pt.recurrencesEmptyMessage), findsOneWidget);
      await tester.tap(find.text(pt.recurrencesNew));
      await tester.settle();
      expect(find.text(pt.transactionFormCreateRecurrence), findsOneWidget);
    });

    testWidgets('without an account, it asks for one first', (tester) async {
      await pumpRecurrences(
        tester,
        server: ProfileServer(me: meJson(), accounts: [], recurrences: []),
      );

      expect(find.text(pt.transactionsNoAccountsTitle), findsOneWidget);
      expect(find.text(pt.accountsCreateFirst), findsOneWidget);
      expect(find.text(pt.recurrencesNew), findsNothing);
    });

    testWidgets('at the cap, "New recurring" is off and says why', (
      tester,
    ) async {
      await pumpRecurrences(
        tester,
        server: ProfileServer(me: meJson(), recurrences: endedRecurrences(200)),
      );
      // Past 50 KB dio decodes in an isolate, on the real clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.settle();

      expect(find.text(pt.recurrencesLimitReached(200)), findsOneWidget);
      expect(enabled(tester, pt.recurrencesNew), isFalse);
    });

    testWidgets('a failed read offers to try again', (tester) async {
      final server = ProfileServer(me: meJson())
        ..fail('/api/v1/recurrences', Reply.problem(500, 'internal'));
      await pumpRecurrences(tester, server: server);

      expect(find.text(pt.recurrencesLoadError), findsOneWidget);
      await tester.tap(find.text(pt.appRetry));
      await tester.settle();
      expect(find.byType(RecurrenceRow), findsNWidgets(7));
    });

    testWidgets('shows a skeleton while it reads', (tester) async {
      final server = ProfileServer(me: meJson());
      final gate = server.recurrences.holdList();
      await pumpRecurrences(tester, server: server);

      expect(find.byType(TransactionListSkeleton), findsWidgets);
      expect(find.byType(RecurrenceRow), findsNothing);
      gate.complete();
      await tester.settle();
      expect(find.byType(RecurrenceRow), findsNWidgets(7));
    });
  });
}

/// Whether the button labeled [label] takes taps.
bool enabled(WidgetTester tester, String label) => tester
    .widget<ShadButton>(
      find.ancestor(of: find.text(label), matching: find.byType(ShadButton)),
    )
    .enabled;
