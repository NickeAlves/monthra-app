import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/golden.dart';
import '../../helpers/profile_server.dart';
import 'investments_test_helpers.dart';

/// What a golden shows.
enum _Scene { page, empty, detail, investmentForm, movementForm }

/// Goldens (pt-BR, motion off) of the portfolio on a desktop and a phone,
/// the empty page, an investment's page, the investment form (a dialog)
/// and a units buy (a sheet), in both themes.
void main() {
  const scenes = [
    ('investments_desktop', Size(1280, 1200), _Scene.page),
    ('investments_phone', Size(390, 1600), _Scene.page),
    ('investments_empty_phone', Size(390, 844), _Scene.empty),
    ('investment_detail_desktop', Size(1280, 1300), _Scene.detail),
    ('investment_detail_phone', Size(390, 1700), _Scene.detail),
    ('investment_form_desktop', Size(1280, 1000), _Scene.investmentForm),
    ('movement_form_phone', Size(390, 1000), _Scene.movementForm),
  ];

  for (final (name, size, scene) in scenes) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets(brightness.name, tags: ['golden'], (tester) async {
          await pumpInvestments(
            tester,
            size: size,
            brightness: brightness,
            server: scene == _Scene.empty
                ? ProfileServer(me: meJson(theme: brightness.name))
                : null,
            location: switch (scene) {
              _Scene.page || _Scene.empty => '/investments',
              _ => '/investments/inv-petr',
            },
          );
          switch (scene) {
            case _Scene.page || _Scene.empty || _Scene.detail:
              break;
            case _Scene.investmentForm:
              await tester.tapText(pt.investmentEdit);
            case _Scene.movementForm:
              await tester.openNewMovement();
              await tester.type(pt.movementFormQuantity, '2,5');
              await tester.type(pt.movementFormUnitPrice('BRL'), '41,37');
              await tester.type(pt.movementFormFees, '150');
          }
          // No caret or focus ring blinking in the image.
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.settle();
          expect(tester.takeException(), isNull);

          if (!goldensRunHere) {
            markTestSkipped('image comparison runs on Linux only (see README)');
            return;
          }
          await expectLater(
            find.byType(MonthraApp),
            matchesGoldenFile('goldens/${name}_${brightness.name}.png'),
          );
        });
      }
    });
  }
}
