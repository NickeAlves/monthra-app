import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../helpers/frame.dart';

void main() {
  Future<void> pumpButtons(
    WidgetTester tester, {
    required bool busy,
    Brightness brightness = Brightness.light,
    bool reduceMotion = true,
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: reduceMotion);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpFrame(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MonthraTapTarget(
            child: ShadButton(
              key: const Key('save'),
              enabled: !busy,
              onPressed: () {},
              child: ButtonLabel('Salvar', busy: busy),
            ),
          ),
          MonthraTapTarget(
            child: ShadButton.destructive(
              key: const Key('delete'),
              enabled: !busy,
              onPressed: () {},
              leading: ButtonIcon(LucideIcons.trash2300, busy: busy),
              child: const ButtonLabel('Excluir'),
            ),
          ),
          MonthraTapTarget(
            child: ShadIconButton.outline(
              key: const Key('refresh'),
              onPressed: busy ? null : () {},
              icon: ButtonIcon(
                LucideIcons.refreshCw300,
                busy: busy,
                semanticLabel: 'Atualizar',
              ),
            ),
          ),
        ],
      ),
      brightness: brightness,
    );
  }

  Size sizeOf(WidgetTester tester, String key) =>
      tester.getSize(find.byKey(Key(key)));

  Finder spinnerIn(String key) => find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(ButtonSpinner),
  );

  testWidgets('a working button keeps its size and shows a spinner', (
    tester,
  ) async {
    await pumpButtons(tester, busy: false);
    final idle = {
      for (final key in ['save', 'delete', 'refresh']) key: sizeOf(tester, key),
    };
    expect(find.byType(ButtonSpinner), findsNothing);

    await pumpButtons(tester, busy: true);
    for (final key in ['save', 'delete', 'refresh']) {
      expect(sizeOf(tester, key), idle[key], reason: key);
      expect(spinnerIn(key), findsOneWidget, reason: key);
    }
    // The icon gives way to the spinner; the labels stay.
    expect(find.byIcon(LucideIcons.trash2300), findsNothing);
    expect(find.byIcon(LucideIcons.refreshCw300), findsNothing);
    expect(find.text('Salvar'), findsOneWidget);
    expect(find.text('Excluir'), findsOneWidget);
  });

  testWidgets('the spinner sits before the label, inside the button', (
    tester,
  ) async {
    await pumpButtons(tester, busy: true);
    final button = tester.getRect(find.byKey(const Key('save')));
    final spinner = tester.getRect(spinnerIn('save'));
    final label = tester.getRect(find.text('Salvar'));
    expect(spinner.right, lessThan(label.left));
    expect(spinner.left, greaterThanOrEqualTo(button.left + 4));
    expect(label.right, lessThanOrEqualTo(button.right - 4));
    expect(spinner.center.dy, moreOrLessEquals(button.center.dy));
    expect(spinner.width, ButtonLabel.busySpinnerSize);
  });

  testWidgets('it turns, unless the platform asks for less motion', (
    tester,
  ) async {
    double turns() => tester
        .widget<RotationTransition>(
          find.descendant(
            of: spinnerIn('save'),
            matching: find.byType(RotationTransition),
          ),
        )
        .turns
        .value;

    await pumpButtons(tester, busy: true, reduceMotion: false);
    final start = turns();
    await tester.pump(ButtonSpinner.period ~/ 4);
    expect(turns(), isNot(start));

    await pumpButtons(tester, busy: true);
    await tester.pump(ButtonSpinner.period ~/ 4);
    expect(turns(), 0);
    // Still: nothing left to settle.
    await tester.pumpAndSettle();
  });

  testWidgets('screen readers hear that the button is working', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpButtons(tester, busy: true);
    expect(
      tester.getSemantics(find.byKey(const Key('save'))),
      matchesSemantics(
        label: 'Salvar\nCarregando',
        isButton: true,
        hasEnabledState: true,
        isLiveRegion: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('refresh'))),
      isSemantics(label: 'Atualizar\nCarregando', isButton: true),
    );

    await pumpButtons(tester, busy: false);
    expect(
      tester.getSemantics(find.byKey(const Key('save'))),
      isSemantics(label: 'Salvar', isEnabled: true, isLiveRegion: false),
    );
    semantics.dispose();
  });

  for (final brightness in Brightness.values) {
    testWidgets('a press deepens the fill (${brightness.name})', (
      tester,
    ) async {
      await pumpButtons(tester, busy: false, brightness: brightness);
      Color? fill() {
        final box = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byKey(const Key('save')),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((b) => (b.decoration as BoxDecoration).color)
            .whereType<Color>();
        return box.isEmpty ? null : box.first;
      }

      final scheme = brightness == Brightness.light
          ? MonthraColorSchemes.light
          : MonthraColorSchemes.dark;
      expect(fill(), scheme.primary);
      final press = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('save'))),
      );
      await tester.pump();
      expect(fill(), scheme.primary.withValues(alpha: primaryPressedAlpha));
      await press.up();
      await tester.pump();
      expect(
        fill(),
        isNot(scheme.primary.withValues(alpha: primaryPressedAlpha)),
      );
    });
  }

  group('pressed fills', () {
    for (final brightness in Brightness.values) {
      final theme = monthraTheme(brightness);
      final scheme = theme.colorScheme;
      test('every variant answers a press (${brightness.name})', () {
        expect(
          theme.primaryButtonTheme.pressedBackgroundColor,
          scheme.primary.withValues(alpha: primaryPressedAlpha),
        );
        for (final variant in [
          theme.secondaryButtonTheme,
          theme.outlineButtonTheme,
          theme.ghostButtonTheme,
        ]) {
          expect(variant.pressedBackgroundColor, scheme.border);
        }
        expect(
          theme.destructiveButtonTheme.pressedBackgroundColor,
          scheme.destructive.withValues(alpha: destructivePressedAlpha),
        );
        expect(theme.linkButtonTheme.pressedForegroundColor, isNotNull);
      });

      test('labels still read on the pressed fills (${brightness.name})', () {
        final surface = scheme.background;
        final pairs = {
          'primary': (
            scheme.primaryForeground,
            Color.alphaBlend(
              scheme.primary.withValues(alpha: primaryPressedAlpha),
              surface,
            ),
          ),
          'secondary': (scheme.secondaryForeground, scheme.border),
          'outline': (scheme.foreground, scheme.border),
          'destructive': (
            scheme.destructive,
            Color.alphaBlend(
              scheme.destructive.withValues(alpha: destructivePressedAlpha),
              surface,
            ),
          ),
        };
        for (final MapEntry(key: name, value: (text, fill)) in pairs.entries) {
          expect(
            contrastRatio(text, fill),
            greaterThanOrEqualTo(4.5),
            reason: name,
          );
        }
      });
    }
  });
}
