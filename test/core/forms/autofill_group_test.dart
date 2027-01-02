import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/forms/autofill_group.dart';
import 'package:monthra/core/forms/fields.dart';
import 'package:monthra/core/forms/second_factor_field.dart';
import 'package:monthra/core/forms/validators.dart';

import '../../helpers/frame.dart';

/// What the web listener does with a value a password manager wrote while
/// the engine was not listening (issue #66). The browser's side is
/// scripts/smoke-autofill.sh.
void main() {
  late TextEditingController email;
  late TextEditingController current;
  late TextEditingController next;
  late List<String> changes;

  setUp(() {
    email = TextEditingController();
    current = TextEditingController();
    next = TextEditingController();
    changes = [];
  });

  tearDown(() {
    email.dispose();
    current.dispose();
    next.dispose();
  });

  Future<void> pumpForm(WidgetTester tester) => tester.pumpFrame(
    MonthraAutofillGroup(
      child: Column(
        children: [
          EmailField(controller: email, onChanged: changes.add),
          PasswordField(controller: current),
          PasswordField(controller: next, id: 'new', isNew: true),
        ],
      ),
    ),
  );

  void fill(WidgetTester tester, String name, String text) => fillField(
    tester.state<AutofillGroupState>(find.byType(AutofillGroup)),
    name,
    text,
  );

  testWidgets('gives each value to its own field, as if typed', (tester) async {
    await pumpForm(tester);
    fill(tester, 'email', 'ana@example.com');
    fill(tester, 'current-password', 'old one');
    fill(tester, 'new-password', 'new one');
    await tester.pump();
    expect(email.text, 'ana@example.com');
    expect(current.text, 'old one');
    expect(next.text, 'new one');
    expect(changes, ['ana@example.com']);

    // The same value again (`input`, then `change`) says nothing new.
    fill(tester, 'email', 'ana@example.com');
    expect(changes, hasLength(1));
  });

  testWidgets('clicking a filled field keeps its value', (tester) async {
    await pumpForm(tester);
    fill(tester, 'email', 'ana@example.com');
    await tester.tap(find.byType(EmailField));
    await tester.pump();
    expect(email.text, 'ana@example.com');
  });

  testWidgets('leaves the focused field to the engine', (tester) async {
    await pumpForm(tester);
    await tester.showKeyboard(find.byType(EditableText).first);
    fill(tester, 'email', 'ana@example.com');
    fill(tester, 'current-password', 'old one');
    expect(email.text, isEmpty);
    expect(current.text, 'old one');
  });

  testWidgets('ignores a name no field has, and keeps the length cap', (
    tester,
  ) async {
    await pumpForm(tester);
    fill(tester, 'cc-number', '4242');
    fill(tester, '', 'nothing');
    expect([email.text, current.text, next.text], everyElement(isEmpty));
    fill(tester, 'current-password', 'a' * (AuthLimits.passwordMax + 5));
    expect(current.text, hasLength(AuthLimits.passwordMax));
  });

  testWidgets('a filled one-time code sends itself', (tester) async {
    final factor = SecondFactorController();
    addTearDown(factor.dispose);
    var sent = 0;
    await tester.pumpFrame(
      MonthraAutofillGroup(
        child: SecondFactorField(
          controller: factor,
          onSubmit: () => sent++,
          autofocus: false,
        ),
      ),
    );
    fill(tester, 'one-time-code', '123456');
    expect(factor.code, '123456');
    expect(sent, 1);
  });
}
