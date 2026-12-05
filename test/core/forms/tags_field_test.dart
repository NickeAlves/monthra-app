import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/forms/tags_field.dart';
import 'package:monthra/l10n/generated/app_localizations_pt.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/frame.dart';

final _pt = AppLocalizationsPt();

/// A [TagsField] that keeps what it is told, starting at [initial].
Future<List<String> Function()> _pump(
  WidgetTester tester, {
  List<String> initial = const [],
  List<String> suggestions = const [],
}) async {
  var tags = initial;
  await tester.pumpFrame(
    StatefulBuilder(
      builder: (context, setState) => ShadForm(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TagsField(
            value: tags,
            suggestions: suggestions,
            onChanged: (next) => setState(() => tags = next),
          ),
        ),
      ),
    ),
  );
  return () => tags;
}

Finder get _input => find.byType(EditableText);

void main() {
  testWidgets('Enter adds the tag, trimmed and in lower case, once', (
    tester,
  ) async {
    final tags = await _pump(tester);
    await tester.enterText(_input, '  Viagem ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(tags(), ['viagem']);
    expect(tester.widget<EditableText>(_input).controller.text, isEmpty);

    await tester.enterText(_input, 'VIAGEM');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(tags(), ['viagem']);
  });

  testWidgets('a comma adds what comes before it', (tester) async {
    final tags = await _pump(tester);
    await tester.enterText(_input, 'casa, mercado,fe');
    await tester.pump();
    expect(tags(), ['casa', 'mercado']);
    expect(tester.widget<EditableText>(_input).controller.text, 'fe');
  });

  testWidgets('two commas within one frame both count', (tester) async {
    final tags = await _pump(tester);
    await tester.showKeyboard(_input);
    // A browser can deliver several keys before the next frame.
    for (final key in 'casa, mercado,'.split('')) {
      final text = tester.widget<EditableText>(_input).controller.text + key;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
    }
    await tester.pump();
    expect(tags(), ['casa', 'mercado']);
  });

  testWidgets('a tag is a button that removes it', (tester) async {
    final tags = await _pump(tester, initial: ['casa', 'mercado']);
    await tester.tap(find.bySemanticsLabel(_pt.tagsRemove('casa')));
    await tester.pump();
    expect(tags(), ['mercado']);
  });

  testWidgets('Backspace in the empty input removes the last tag', (
    tester,
  ) async {
    final tags = await _pump(tester, initial: ['casa', 'mercado']);
    await tester.showKeyboard(_input);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(tags(), ['casa']);
  });

  testWidgets('stops at the cap', (tester) async {
    final tags = await _pump(
      tester,
      initial: [for (var i = 0; i < TagLimits.max - 1; i++) 't$i'],
    );
    await tester.enterText(_input, 'a,b,c,');
    await tester.pump();
    expect(tags(), hasLength(TagLimits.max));
    expect(tags().last, 'a');
    expect(find.text(_pt.tagsFull(TagLimits.max)), findsOneWidget);
    expect(
      tester
          .widget<ShadInputFormField>(find.byType(ShadInputFormField))
          .enabled,
      isFalse,
    );
  });

  testWidgets('suggests the tags in use that match what is typed', (
    tester,
  ) async {
    final tags = await _pump(
      tester,
      initial: ['casa'],
      suggestions: ['casa', 'mercado', 'manutenção', 'trabalho', 'viagem'],
    );
    // Nothing typed: the most used, without the ones chosen.
    for (final tag in ['mercado', 'manutenção', 'trabalho', 'viagem']) {
      expect(find.bySemanticsLabel(_pt.tagsAdd(tag)), findsOneWidget);
    }
    expect(find.bySemanticsLabel(_pt.tagsAdd('casa')), findsNothing);

    await tester.enterText(_input, 'M');
    await tester.pump();
    expect(find.bySemanticsLabel(_pt.tagsAdd('mercado')), findsOneWidget);
    expect(find.bySemanticsLabel(_pt.tagsAdd('trabalho')), findsNothing);

    await tester.tap(find.bySemanticsLabel(_pt.tagsAdd('manutenção')));
    await tester.pump();
    expect(tags(), ['casa', 'manutenção']);
    expect(tester.widget<EditableText>(_input).controller.text, isEmpty);
  });
}
