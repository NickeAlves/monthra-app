import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/router.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/fields.dart';
import 'package:monthra/core/forms/money_field.dart';
import 'package:monthra/core/forms/second_factor_field.dart';
import 'package:monthra/core/forms/tags_field.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/presentation/widgets/decimal_field.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../features/transactions/transactions_test_helpers.dart';
import '../../helpers/app.dart';
import '../../helpers/frame.dart';

const _tablet = Size(820, 1180);
const _wide = Size(1440, 900);
const _tall = Size(390, 1400);

/// Every text, icon and cursor line of every input on screen sits in the
/// middle of its box (issue #66: a taller `minHeight` left them on top).
void expectCentered(WidgetTester tester) {
  final inputs = find.byType(ShadInput);
  expect(inputs, findsWidgets);
  for (final input in inputs.evaluate()) {
    final inside = find.byElementPredicate((e) => e == input);
    final box = tester.getRect(inside);
    for (final type in [EditableText, Icon, Text]) {
      for (final part
          in find
              .descendant(of: inside, matching: find.byType(type))
              .evaluate()) {
        final rect = tester.getRect(find.byElementPredicate((e) => e == part));
        expect(
          rect.center.dy,
          moreOrLessEquals(box.center.dy, epsilon: 1),
          reason: '$type of ${input.widget} at $rect in $box',
        );
        expect(rect.top, greaterThanOrEqualTo(box.top));
        expect(rect.bottom, lessThanOrEqualTo(box.bottom));
      }
    }
  }
}

void main() {
  /// Every kind of field of the app, holding [text] or showing its hint.
  Widget fields({required bool filled}) {
    TextEditingController text(String value) {
      final controller = TextEditingController(text: filled ? value : null);
      addTearDown(controller.dispose);
      return controller;
    }

    final amount = MoneyController(minor: filled ? 123456 : null);
    addTearDown(amount.dispose);
    final totp = SecondFactorController();
    final recovery = SecondFactorController()..toggle();
    addTearDown(totp.dispose);
    addTearDown(recovery.dispose);
    if (filled) {
      totp.totp.text = '12345';
      recovery.recovery.text = 'abcd-efgh';
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          EmailField(controller: text('ana@example.com')),
          PasswordField(controller: text('a password')),
          SecondFactorField(
            controller: totp,
            onSubmit: () {},
            autofocus: false,
          ),
          SecondFactorField(
            controller: recovery,
            onSubmit: () {},
            autofocus: false,
          ),
          MoneyField(
            id: 'amount',
            controller: amount,
            currency: Currency.brl,
            label: 'Valor',
          ),
          DecimalField(
            id: 'quantity',
            controller: text('1,5'),
            label: 'Quantidade',
            placeholder: '0',
          ),
          TagsField(value: const [], onChanged: (_) {}),
        ],
      ),
    );
  }

  double heightOf(WidgetTester tester, Type field) => tester
      .getSize(
        find
            .descendant(
              of: find.byType(field),
              matching: find.byType(ShadInput),
            )
            .first,
      )
      .height;

  for (final size in [_tall, _tablet, _wide]) {
    final width = size.width.toInt();
    for (final brightness in Brightness.values) {
      for (final filled in [true, false]) {
        testWidgets('$width px, ${brightness.name}, '
            '${filled ? 'filled' : 'empty'}: centered at the '
            "layout's heights", (tester) async {
          await tester.pumpFrame(
            fields(filled: filled),
            size: size,
            brightness: brightness,
          );
          expectCentered(tester);
          for (final type in [EmailField, PasswordField, SecondFactorField]) {
            expect(
              heightOf(tester, type),
              MonthraLayout.fieldWithButtonHeight,
              reason: '$type',
            );
          }
          final height = MonthraDensity.forWidth(size.width).fieldHeight;
          for (final type in [MoneyField, DecimalField, TagsField]) {
            expect(heightOf(tester, type), height, reason: '$type');
          }
        });
      }

      for (final location in [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.forgotPassword,
      ]) {
        testWidgets('$location at $width px, ${brightness.name}', (
          tester,
        ) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          await tester.pumpMonthraApp(location: location);
          await tester.pumpAndSettle();
          expectCentered(tester);
        });
      }
    }

    testWidgets('$width px, twice the text: fields grow and stay centered', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpFrame(fields(filled: true), size: size);
      expect(tester.takeException(), isNull);
      expectCentered(tester);
      expect(
        heightOf(tester, EmailField),
        greaterThan(MonthraLayout.fieldWithButtonHeight),
      );
    });

    testWidgets('$width px: the search keeps its height when it can be '
        'cleared', (tester) async {
      await pumpTransactions(tester, size: size);
      final search = find.byType(ShadInput).first;
      expectCentered(tester);
      final empty = tester.getSize(search).height;
      await tester.enterText(search, 'mercado');
      await tester.settle();
      expectCentered(tester);
      expect(tester.getSize(search).height, empty);
    });
  }
}
