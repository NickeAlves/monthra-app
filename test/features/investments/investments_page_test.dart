import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:monthra/features/investments/presentation/investment_detail_page.dart';
import 'package:monthra/features/investments/presentation/investments_page.dart';
import 'package:monthra/features/investments/presentation/widgets/investment_row.dart';
import 'package:monthra/features/investments/presentation/widgets/movement_row.dart';

import '../../helpers/app.dart';
import '../../helpers/profile_server.dart';
import 'investments_test_helpers.dart';

/// A unit price as the app shows it in pt-BR.
String price(String wire) =>
    FixedDecimal.tryParse(wire)!.formatPrice(Currency.brl, ptBR);

void main() {
  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text).first).dy;

  // A type's section heading: the allocation legend names it first.
  double heading(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text).last).dy;

  group('the portfolio', () {
    testWidgets('by currency, then by type, with the figures', (tester) async {
      await pumpInvestments(tester);

      expect(find.byType(InvestmentsPage), findsOneWidget);
      expect(find.byType(InvestmentRow), findsNWidgets(4));
      expect(find.text(pt.currencyBrl), findsOneWidget);
      expect(find.text(pt.currencyUsd), findsOneWidget);
      expect(
        top(tester, pt.currencyBrl),
        lessThan(top(tester, pt.currencyUsd)),
      );
      // BRL: R$ 5.691,06 now, +R$ 3.283,46 (+15,95%).
      expect(findAmount(brl(569106)), findsWidgets);
      expect(findAmount('+${brl(328346)} · +15,95%'), findsOneWidget);
      // Types by value: fixed income, stocks, then crypto.
      expect(
        heading(tester, pt.investmentTypeFixedIncome),
        lessThan(heading(tester, pt.investmentTypeStock)),
      );
      expect(
        heading(tester, pt.investmentTypeStock),
        lessThan(heading(tester, pt.investmentTypeCrypto)),
      );
      expect(findAmount('11 × ${brl(4150)}'), findsOneWidget);
      expect(find.text('Petrobras · PETR4'), findsOneWidget);
      expect(find.text(pt.investmentClosed), findsOneWidget);
      expect(find.text('+8,30%'), findsOneWidget);
      expect(
        find.text(pt.investmentValuedOn('1 de nov. de 2026')),
        findsOneWidget,
      );
    });

    testWidgets('a row opens the investment', (tester) async {
      await pumpInvestments(tester);

      await tester.tapText('Petrobras · PETR4');
      expect(tester.appLocation.toString(), '/investments/inv-petr');
      expect(find.byType(InvestmentDetailPage), findsOneWidget);
      expect(find.byType(MovementRow), findsNWidgets(5));
      expect(find.text(pt.investmentQuantity), findsOneWidget);
      expect(
        findAmount(pt.investmentQuoteOn(brl(4150), '20 de nov. de 2026')),
        findsOneWidget,
      );
      expect(findAmount(price('39.27363636')), findsOneWidget);
      expect(findAmount('10 × ${brl(3842)} · taxas ${brl(490)}'), findsOne);
      expect(find.text('Renda extra'), findsOneWidget);
    });

    testWidgets('empty, it offers the first investment', (tester) async {
      await pumpInvestments(tester, server: ProfileServer());

      expect(find.text(pt.investmentsEmptyTitle), findsOneWidget);
      // Only the empty state's button: the header has none.
      expect(find.text(pt.investmentsNew), findsOneWidget);
    });

    testWidgets('an unknown investment says so', (tester) async {
      await pumpInvestments(tester, location: '/investments/nope');

      expect(find.text(pt.investmentNotFoundTitle), findsWidgets);
      await tester.tapText(pt.investmentsTitle);
      expect(tester.appLocation.toString(), '/investments');
    });

    testWidgets('on a phone the investments are under More', (tester) async {
      await pumpInvestments(tester, location: '/', size: phone);

      await tester.tapLabel(pt.navMore);
      await tester.tapLabel(pt.navInvestments);
      expect(tester.appLocation.toString(), '/investments');
      expect(find.byType(InvestmentRow), findsNWidgets(4));
    });
  });

  group('the investment form', () {
    testWidgets('creates one tracked as its type says and opens it', (
      tester,
    ) async {
      final server = await pumpInvestments(tester, server: ProfileServer());

      await tester.tapText(pt.investmentsNew);
      await tester.type(pt.investmentFormName, 'Itaú');
      await tester.pick(
        selectOf(pt.investmentFormType),
        pt.investmentTypeStock,
      );
      expect(find.text(pt.investmentFormModeUnitsHint), findsOneWidget);
      await tester.type(pt.investmentFormTicker, 'itub4');
      await tester.tapText(pt.investmentFormCreate);

      expect(sentTo(server, 'POST', '/api/v1/investments').single.data, {
        'name': 'Itaú',
        'type': 'stock',
        'mode': 'units',
        'currency': 'BRL',
        'ticker': 'ITUB4',
      });
      expect(tester.appLocation.toString(), '/investments/inv-100');
      expect(find.text(pt.investmentCreatedToast), findsOneWidget);
      expect(find.text(pt.movementsEmpty), findsOneWidget);
    });

    testWidgets('a picked mode stays when the type changes', (tester) async {
      final server = await pumpInvestments(tester, server: ProfileServer());

      await tester.tapText(pt.investmentsNew);
      await tester.type(pt.investmentFormName, 'Fundo X');
      await tester.tapText(pt.investmentModeUnits);
      await tester.pick(selectOf(pt.investmentFormType), pt.investmentTypeFund);
      await tester.tapText(pt.investmentFormCreate);

      final body =
          sentTo(server, 'POST', '/api/v1/investments').single.data!
              as Map<String, Object?>;
      expect(body['mode'], 'units');
      expect(body['type'], 'fund');
    });

    testWidgets('edits and deletes, then goes back to the portfolio', (
      tester,
    ) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-cdb',
      );

      await tester.tapText(pt.investmentEdit);
      expect(find.text(pt.investmentFormEditTitle), findsOneWidget);
      expect(
        find.text(pt.investmentFormFixed(pt.investmentModeValue, 'BRL')),
        findsOneWidget,
      );
      await tester.pick(
        selectOf(pt.investmentFormAccount),
        pt.investmentFormNoAccount,
      );
      await tester.tapText(pt.investmentFormSave);
      expect(
        sentTo(server, 'PATCH', '/api/v1/investments/inv-cdb').single.data,
        {'accountId': ''},
      );

      await tester.tapText(pt.investmentEdit);
      await tester.tapText(pt.investmentFormDelete);
      await tester.tapText(pt.investmentDeleteConfirm);
      expect(tester.appLocation.toString(), '/investments');
      expect(find.text(pt.investmentDeletedToast), findsOneWidget);
      expect(find.byType(InvestmentRow), findsNWidgets(3));
    });
  });

  group('the movement form', () {
    testWidgets('a buy in units is quantity × unit price', (tester) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-petr',
      );

      await tester.openNewMovement();
      expect(find.text(pt.movementFormTotalPending), findsOneWidget);
      await tester.type(pt.movementFormQuantity, '2,5');
      await tester.type(pt.movementFormUnitPrice('BRL'), '41,37');
      expect(findAmount(pt.movementFormTotal(brl(10343))), findsOneWidget);
      await tester.type(pt.movementFormFees, '150');
      expect(
        findAmount(pt.movementFormTotalWithFees(brl(10343), brl(10493))),
        findsOneWidget,
      );
      await tester.tapText(pt.movementFormCreate);

      final sent = sentTo(
        server,
        'POST',
        '/api/v1/investments/inv-petr/movements',
      ).single;
      expect(sent.query, {'asOf': '2026-11-23'});
      expect(sent.data, {
        'type': 'buy',
        'date': '2026-11-23',
        'quantity': '2.5',
        'amount': 10343,
        'fees': 150,
      });
      expect(find.text(pt.movementCreatedToast), findsOneWidget);
      expect(find.byType(MovementRow), findsNWidgets(6));
      // The position read again: 13,5 units.
      expect(findAmount('13,5'), findsOneWidget);
    });

    testWidgets('a sale beyond the position shows under the quantity', (
      tester,
    ) async {
      await pumpInvestments(tester, location: '/investments/inv-petr');

      await tester.openNewMovement();
      await tester.pick(
        selectOf(pt.movementFormType).last,
        pt.movementTypeSell,
      );
      expect(find.text(pt.movementFormHeld('11')), findsOneWidget);
      await tester.type(pt.movementFormQuantity, '12');
      await tester.type(pt.movementFormUnitPrice('BRL'), '41');
      await tester.tapText(pt.movementFormCreate);

      expect(find.text(pt.movementExceedsPosition('11')), findsOneWidget);
      expect(find.byType(FormAlert), findsNothing);
    });

    testWidgets('a payout takes an income category', (tester) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-petr',
      );

      await tester.openNewMovement();
      await tester.pick(
        selectOf(pt.movementFormType).last,
        pt.movementTypeIncome,
      );
      await tester.type(pt.movementFormAmountIncome, '820');
      await tester.tapText(pt.movementFormCreate);
      expect(find.text(pt.errorFieldRequired), findsOneWidget);
      expect(server.investments.movements.length, 10);

      await tester.pick(selectOf(pt.movementFormCategory), 'Renda extra');
      await tester.tapText(pt.movementFormCreate);
      expect(
        sentTo(
          server,
          'POST',
          '/api/v1/investments/inv-petr/movements',
        ).single.data,
        {
          'type': 'income',
          'date': '2026-11-23',
          'amount': 820,
          'categoryId': 'cat-side_income',
        },
      );
    });

    testWidgets('"Update quote" records a valuation', (tester) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-petr',
      );

      await tester.tapText(pt.investmentUpdateQuote);
      expect(find.text(pt.movementHintQuote), findsOneWidget);
      await tester.type(pt.movementFormQuote('BRL'), '43,1');
      await tester.tapText(pt.movementFormCreate);
      expect(
        sentTo(
          server,
          'POST',
          '/api/v1/investments/inv-petr/movements',
        ).single.data,
        {'type': 'valuation', 'date': '2026-11-23', 'price': '43.1'},
      );
    });

    testWidgets('an investment by value is updated with its amount', (
      tester,
    ) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-cdb',
      );

      await tester.tapText(pt.investmentUpdateValue);
      await tester.type(pt.movementFormAmountValuation, '530000');
      await tester.tapText(pt.movementFormCreate);
      expect(
        sentTo(
          server,
          'POST',
          '/api/v1/investments/inv-cdb/movements',
        ).single.data,
        {'type': 'valuation', 'date': '2026-11-23', 'amount': 530000},
      );
    });

    testWidgets('editing sends what changed', (tester) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-petr',
      );

      await tester.tapText('10 × ${brl(3842)} · taxas ${brl(490)}');
      expect(
        find.text(pt.movementFormEditTitle(pt.movementTypeBuy)),
        findsOneWidget,
      );
      await tester.type(pt.movementFormUnitPrice('BRL'), '38,5');
      await tester.tapText(pt.movementFormSave);
      expect(
        sentTo(
          server,
          'PATCH',
          '/api/v1/investments/inv-petr/movements/mov-1',
        ).single.data,
        {'amount': 38500},
      );
    });

    testWidgets('a deletion that uncovers a later sale says why', (
      tester,
    ) async {
      final server = await pumpInvestments(
        tester,
        location: '/investments/inv-btc',
      );

      await tester.tapText(pt.movementTypeBuy);
      await tester.tapText(pt.movementFormDelete);
      await tester.tapText(pt.movementDeleteConfirm);
      expect(find.text(pt.movementDeleteUncovers), findsOneWidget);
      expect(server.investments.movements.length, 10);
    });
  });
}
