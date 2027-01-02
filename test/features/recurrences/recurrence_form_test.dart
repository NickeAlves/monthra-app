import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import 'recurrences_test_helpers.dart';

const _path = '/api/v1/recurrences';

extension on WidgetTester {
  /// Turns "Repeat" on in the open form.
  Future<void> repeat() async {
    final toggle = find.byType(ShadSwitch);
    await ensureVisible(toggle);
    await tap(toggle);
    await pumpAndSettle();
  }

  /// A new expense of R$ 49,90 for "Saúde" with "Repeat" on.
  Future<void> newRecurringExpense() async {
    await openNewTransaction();
    await type(pt.transactionFormAmount, '4990');
    await pick(selectOf(pt.transactionFormCategory), 'Saúde');
    await repeat();
  }

  Future<void> submit(String label) async {
    final button = find.text(label).last;
    await ensureVisible(button);
    await tap(button);
    await settle();
  }

  /// Opens recurrence [id]'s form from its page.
  Future<void> editRecurrence(String id) async {
    await tap(find.text(pt.recurrenceEdit));
    await settle();
    expect(find.text(pt.transactionFormEditRecurrence), findsOneWidget);
  }
}

void main() {
  group('Repeat in a new transaction', () {
    testWidgets('leaves the installments and invoices out', (tester) async {
      await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.pick(selectOf(pt.transactionFormAccount), 'Cartão Roxo');
      expect(find.text(pt.transactionFormInstallments), findsOneWidget);
      expect(find.text(pt.transactionFormInvoice), findsOneWidget);

      await tester.repeat();

      expect(find.text(pt.recurrencesNew), findsOneWidget);
      expect(find.text(pt.transactionFormStartsOn), findsOneWidget);
      expect(find.text(pt.transactionFormInstallments), findsNothing);
      expect(find.text(pt.transactionFormInvoice), findsNothing);
      expect(find.text(pt.transactionFormFrequency), findsOneWidget);
      expect(find.text(pt.transactionFormCreateRecurrence), findsOneWidget);
      // Monthly from today by default.
      expect(
        find.textContaining(
          pt.transactionFormRulePreview(
            '23 de nov., 23 de dez., 23 de jan. de 2027',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('creates one with no end', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.newRecurringExpense();
      await tester.submit(pt.transactionFormCreateRecurrence);

      final sent = sentTo(server, 'POST', _path).single;
      expect(sent.query, {'asOf': '2026-11-23'});
      expect(sent.data, {
        'kind': 'expense',
        'accountId': 'acc-checking',
        'amount': 4990,
        'categoryId': 'cat-health',
        'frequency': 'monthly',
        'interval': 1,
        'startDate': '2026-11-23',
      });
      expect(find.text(pt.recurrenceCreatedToast), findsOneWidget);
      expect(sentTo(server, 'POST', '/api/v1/transactions'), isEmpty);
    });

    testWidgets('one ending after a number of times records its past', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await tester.newRecurringExpense();
      await tester.type(pt.transactionFormDescription, 'Academia');
      // From Monday the 9th, every week, six times.
      await tester.ensureVisible(find.byType(ShadDatePicker).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ShadDatePicker).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('9').last);
      await tester.pumpAndSettle();
      await tester.pick(
        selectOf(pt.transactionFormFrequency),
        pt.recurrenceFrequency('weekly'),
      );
      await tester.pick(
        selectOf(pt.transactionFormEnds),
        pt.transactionFormEnd('afterCount'),
      );
      await tester.type(pt.transactionFormCount, '6');
      expect(
        find.textContaining(pt.transactionFormRuleLast('14 de dez.')),
        findsOneWidget,
      );
      await tester.submit(pt.transactionFormCreateRecurrence);

      expect(sentTo(server, 'POST', _path).single.data, {
        'kind': 'expense',
        'accountId': 'acc-checking',
        'amount': 4990,
        'categoryId': 'cat-health',
        'description': 'Academia',
        'frequency': 'weekly',
        'interval': 1,
        'startDate': '2026-11-09',
        'count': 6,
      });
      // The three due by today were recorded, and the month's list read
      // again (beside the demo's own gym fee), with the next one, still to
      // come, as projected.
      expect(
        [
          for (final t in server.transactions.items)
            if ((t['recurrence'] as Map?)?['id'] == 'r-new-1') t['date'],
        ],
        ['2026-11-09', '2026-11-16', '2026-11-23'],
      );
      tester.view.physicalSize = tall;
      await tester.settle();
      expect(find.text('Academia'), findsNWidgets(5));
    });

    testWidgets('one ending on a day, every other month', (tester) async {
      final server = await pumpTransactions(tester);
      await tester.newRecurringExpense();
      await tester.type(pt.transactionFormEvery, '2');
      expect(find.text(pt.recurrenceUnitMonths(2)), findsOneWidget);
      await tester.pick(
        selectOf(pt.transactionFormEnds),
        pt.transactionFormEnd('onDay'),
      );
      expect(find.text(pt.transactionFormEndDate), findsOneWidget);
      await tester.submit(pt.transactionFormCreateRecurrence);

      final body = sentTo(server, 'POST', _path).single.data! as Map;
      expect(body['interval'], 2);
      expect(body['endDate'], '2027-11-23');
      expect(body.containsKey('count'), isFalse);
    });

    testWidgets('a transfer between currencies sends what arrives', (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      await tester.openNewTransaction();
      await tester.tap(find.text(pt.transactionKind('transfer')).last);
      await tester.pump();
      await tester.pick(
        selectOf(pt.transactionFormFromAccount),
        'Conta em dólar',
      );
      await tester.pick(selectOf(pt.transactionFormToAccount), 'Banco Azul');
      await tester.type(pt.transactionFormAmount, '10000');
      await tester.type(pt.transactionFormToAmount, '52000');
      await tester.repeat();
      await tester.submit(pt.transactionFormCreateRecurrence);

      expect(sentTo(server, 'POST', _path).single.data, {
        'kind': 'transfer',
        'accountId': 'acc-usd',
        'amount': 10000,
        'toAccountId': 'acc-checking',
        'toAmount': 52000,
        'frequency': 'monthly',
        'interval': 1,
        'startDate': '2026-11-23',
      });
    });

    testWidgets("the server's field errors show under the rule's fields", (
      tester,
    ) async {
      final server = await pumpTransactions(tester);
      server.fail(
        _path,
        Reply.problem(
          422,
          'validation_failed',
          errors: [
            {'field': 'interval', 'code': 'out_of_range'},
            {'field': 'startDate', 'code': 'out_of_range'},
          ],
        ),
      );
      await tester.newRecurringExpense();
      await tester.submit(pt.transactionFormCreateRecurrence);

      expect(find.text(pt.errorFieldOutOfRange), findsNWidgets(2));
      expect(find.byType(FormAlert), findsNothing);
      expect(find.text(pt.recurrencesNew), findsOneWidget);
    });

    testWidgets('the cap shows in the alert', (tester) async {
      final server = await pumpTransactions(
        tester,
        server: ProfileServer(me: meJson())..recurrences.max = 7,
      );
      await tester.newRecurringExpense();
      await tester.submit(pt.transactionFormCreateRecurrence);

      expect(find.byType(FormAlert), findsOneWidget);
      expect(sentTo(server, 'POST', _path), hasLength(1));
    });

    testWidgets('only the button whose request runs spins', (tester) async {
      final server = await pumpTransactions(tester);
      final gate = server.hold('POST');
      await tester.newRecurringExpense();
      final create = find.text(pt.transactionFormCreateRecurrence);
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pump();

      expect(find.byType(ButtonSpinner), findsOneWidget);
      expect(
        tester
            .widget<ShadButton>(
              find.ancestor(
                of: find.text(pt.appCancel),
                matching: find.byType(ShadButton),
              ),
            )
            .enabled,
        isFalse,
      );
      gate.complete();
      await tester.settle();
      expect(find.text(pt.recurrenceCreatedToast), findsOneWidget);
    });
  });

  group("a recurrence's form", () {
    testWidgets('sends only what changed', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );
      await tester.editRecurrence('r-rent');
      expect(find.text(pt.transactionFormRecurrenceHint), findsOneWidget);
      expect(find.text(pt.transactionFormEnd('afterCount')), findsNothing);
      await tester.type(pt.transactionFormAmount, '270000');
      await tester.submit(pt.transactionFormSave);

      expect(sentTo(server, 'PATCH', '$_path/r-rent').single.data, {
        'amount': 270000,
      });
      expect(find.text(pt.recurrenceSavedToast), findsOneWidget);
    });

    testWidgets('closes without a request when nothing changed', (
      tester,
    ) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );
      await tester.editRecurrence('r-rent');
      await tester.submit(pt.transactionFormSave);

      expect(sentTo(server, 'PATCH', '$_path/r-rent'), isEmpty);
      expect(find.text(pt.transactionFormEditRecurrence), findsNothing);
    });

    testWidgets('a new rule moves the next day, with no start sent', (
      tester,
    ) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );
      await tester.editRecurrence('r-rent');
      await tester.pick(
        selectOf(pt.transactionFormFrequency),
        pt.recurrenceFrequency('weekly'),
      );
      // From Wednesday the 10th of June every week: the first after the
      // last one recorded (the 10th of November).
      expect(find.text('11 de nov. de 2026'), findsOneWidget);
      await tester.submit(pt.transactionFormSave);

      expect(sentTo(server, 'PATCH', '$_path/r-rent').single.data, {
        'frequency': 'weekly',
      });
    });

    testWidgets('a picked next day goes out as the start', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );
      await tester.editRecurrence('r-rent');
      expect(find.text(pt.transactionFormNextOccurrence), findsOneWidget);
      await tester.tap(find.byType(ShadDatePicker).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('15').last);
      await tester.pumpAndSettle();
      await tester.submit(pt.transactionFormSave);

      expect(sentTo(server, 'PATCH', '$_path/r-rent').single.data, {
        'startDate': '2026-12-15',
      });
    });

    testWidgets('a start the server refuses names the last day recorded', (
      tester,
    ) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-rent',
      );
      server.fail(
        '$_path/r-rent',
        Reply.problem(
          422,
          'validation_failed',
          errors: [
            {'field': 'startDate', 'code': 'out_of_range'},
          ],
        ),
      );
      await tester.editRecurrence('r-rent');
      await tester.type(pt.transactionFormAmount, '270000');
      await tester.submit(pt.transactionFormSave);

      expect(
        find.text(pt.transactionFormAfterLast('10 de nov. de 2026')),
        findsOneWidget,
      );
    });

    testWidgets('dropping the end sends an empty one', (tester) async {
      final server = await pumpRecurrences(
        tester,
        location: '/recurrences/r-course',
      );
      await tester.editRecurrence('r-course');
      await tester.pick(
        selectOf(pt.transactionFormEnds),
        pt.transactionFormEnd('never'),
      );
      await tester.submit(pt.transactionFormSave);

      expect(sentTo(server, 'PATCH', '$_path/r-course').single.data, {
        'endDate': '',
      });
    });

    testWidgets('an ended one comes back by its end, on an open account', (
      tester,
    ) async {
      final server = await pumpRecurrences(
        tester,
        server: ProfileServer(
          me: meJson(),
          recurrences: [
            {...demoRecurrence('r-magazine'), 'accountId': 'acc-old'},
          ],
        ),
        location: '/recurrences/r-magazine',
      );
      await tester.editRecurrence('r-magazine');
      expect(find.text(pt.transactionFormRecurrenceEnded), findsOneWidget);
      expect(find.text(pt.transactionFormNextOccurrence), findsNothing);
      await tester.pick(
        selectOf(pt.transactionFormEnds),
        pt.transactionFormEnd('never'),
      );
      await tester.submit(pt.transactionFormSave);

      expect(sentTo(server, 'PATCH', '$_path/r-magazine').single.data, {
        'endDate': '',
      });
      expect(find.text(pt.errorFieldArchived), findsOneWidget);
    });
  });
}
