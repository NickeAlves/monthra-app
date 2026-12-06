import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';

import '../../helpers/golden.dart';
import '../accounts/accounts_test_helpers.dart';
import 'categories_test_helpers.dart';

/// What a golden shows on top of the page.
enum _Scene { page, form, picker }

/// Goldens (pt-BR, motion off) of the categories page on a desktop and a
/// phone, and of a default category's form and the icon picker on a
/// phone, in both themes.
void main() {
  const scenes = [
    ('categories_desktop', Size(1280, 1000), _Scene.page),
    ('categories_phone', Size(390, 1300), _Scene.page),
    ('category_form_phone', Size(390, 1100), _Scene.form),
    ('category_icon_picker_phone', Size(390, 1100), _Scene.picker),
  ];

  for (final (name, size, scene) in scenes) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets(brightness.name, tags: ['golden'], (tester) async {
          await pumpCategories(tester, size: size, brightness: brightness);
          switch (scene) {
            case _Scene.page:
              break;
            case _Scene.form:
              await open(tester, 'Mercado');
            case _Scene.picker:
              await open(tester, 'Mercado');
              await tester.tapLabel(pt.categoryFormChangeIcon);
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
