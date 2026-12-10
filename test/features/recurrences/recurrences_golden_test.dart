import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/golden.dart';
import 'recurrences_test_helpers.dart';

/// What a golden shows on top of the page.
enum _Scene { page, detail, repeat, edit }

/// Goldens (pt-BR, motion off) of the recurrences page and a recurrence's
/// page on a desktop and a phone, the new transaction form with "Repeat"
/// on (a sheet) and a recurrence's form (a dialog), in both themes.
void main() {
  const scenes = [
    ('recurrences_desktop', Size(1280, 1500), _Scene.page),
    ('recurrences_phone', Size(390, 2700), _Scene.page),
    ('recurrence_detail_desktop', Size(1280, 1100), _Scene.detail),
    ('recurrence_detail_phone', Size(390, 1200), _Scene.detail),
    ('transaction_form_repeat_phone', Size(390, 1500), _Scene.repeat),
    ('recurrence_form_desktop', Size(1280, 1300), _Scene.edit),
  ];

  for (final (name, size, scene) in scenes) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets(brightness.name, tags: ['golden'], (tester) async {
          await pumpRecurrences(
            tester,
            size: size,
            brightness: brightness,
            location: switch (scene) {
              _Scene.page => '/recurrences',
              _Scene.detail || _Scene.edit => '/recurrences/r-stream',
              _Scene.repeat => '/transactions',
            },
          );
          switch (scene) {
            case _Scene.page || _Scene.detail:
              break;
            case _Scene.repeat:
              await tester.openNewTransaction();
              await tester.type(pt.transactionFormAmount, '4990');
              await tester.type(pt.transactionFormDescription, 'Academia');
              await tester.pick(selectOf(pt.transactionFormCategory), 'Saúde');
              final toggle = find.byType(ShadSwitch);
              await tester.ensureVisible(toggle);
              await tester.tap(toggle);
              await tester.pumpAndSettle();
              await tester.pick(
                selectOf(pt.transactionFormEnds),
                pt.transactionFormEnd('afterCount'),
              );
              await tester.type(pt.transactionFormCount, '12');
            case _Scene.edit:
              await tester.tap(find.text(pt.recurrenceEdit));
              await tester.settle();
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
