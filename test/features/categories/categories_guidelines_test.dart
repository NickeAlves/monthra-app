import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/profile_server.dart';
import '../accounts/accounts_test_helpers.dart';
import '../settings/security_test_helpers.dart' show expectGuidelines;
import 'categories_test_helpers.dart';

const tablet = Size(800, 1100);

/// The tap target, label and contrast guidelines on the categories page,
/// the form, the icon picker and the reassign form at the three sizes in
/// both themes, and twice the text size without an overflow.
void main() {
  const sizes = [('phone', phone), ('tablet', tablet), ('desktop', desktop)];

  /// Opens "Restaurantes", which has transactions, and asks to delete it.
  Future<void> openReassign(WidgetTester tester, ProfileServer server) async {
    server.categoriesInUse = {'cat-dining'};
    await open(tester, 'Restaurantes');
    await askToDelete(tester);
    expect(find.text(pt.categoryReassignTitle), findsOneWidget);
  }

  for (final brightness in Brightness.values) {
    for (final (name, size) in sizes) {
      group('${brightness.name} $name', () {
        testWidgets('the list', (tester) async {
          await pumpCategories(tester, size: size, brightness: brightness);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets("a default category's form", (tester) async {
          await pumpCategories(tester, size: size, brightness: brightness);
          await open(tester, 'Mercado');
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the icon picker', (tester) async {
          await pumpCategories(tester, size: size, brightness: brightness);
          await tester.tapLabel(pt.categoriesNew);
          await tester.tapLabel(pt.categoryFormChangeIcon);
          await expectGuidelines(tester, phone: name == 'phone');
        });

        testWidgets('the reassign form', (tester) async {
          final server = await pumpCategories(
            tester,
            size: size,
            brightness: brightness,
          );
          await openReassign(tester, server);
          await expectGuidelines(tester, phone: name == 'phone');
        });
      });
    }
  }

  for (final (name, size) in sizes) {
    testWidgets('copes with twice the text size on a $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final server = await pumpCategories(tester, size: size);
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.categoriesNew);
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.categoryFormChangeIcon);
      expect(tester.takeException(), isNull);
      await tester.tapLabel(pt.categoryIconName('pizza'));
      await tester.tapLabel(pt.appCancel);
      await tester.tap(find.text(pt.formDiscard));
      await tester.settle();
      await openReassign(tester, server);
      expect(tester.takeException(), isNull);
    });
  }
}
