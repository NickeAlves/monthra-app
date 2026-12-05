import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/categories/presentation/category_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Picks a category's color from the palette ([CategoryColor]), one
/// swatch per color painted as lists paint it ([CategoryDot.colorOf]), so
/// what is picked is what shows. A color outside the palette (another
/// client may store any `#RRGGBB`) comes first, selected, until another
/// one is picked. Each swatch reads its color's name and whether it is the
/// one selected.
class CategoryColorSwatches extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  /// The selected color, `#RRGGBB` in any case.
  final String value;

  /// Answers the color picked, `#RRGGBB` in upper case.
  final ValueChanged<String> onChanged;

  /// Names the group for assistive technologies ("Color").
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = value.toUpperCase();
    final hexes = [
      if (CategoryColor.of(current) == null) current,
      for (final color in CategoryColor.values) color.hex,
    ];
    return Semantics(
      container: true,
      label: label,
      child: Wrap(
        spacing: MonthraSpacing.x1,
        runSpacing: MonthraSpacing.x1,
        children: [
          for (final hex in hexes)
            _Swatch(
              hex: hex,
              selected: hex == current,
              label: l10n.categoryColorLabel(hex),
              onPressed: () {
                if (hex != current) onChanged(hex);
              },
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const new({
    required this.hex,
    required this.selected,
    required this.label,
    required this.onPressed,
  });

  final String hex;
  final bool selected;
  final String label;
  final VoidCallback onPressed;

  /// The dot's side; selected, a ring goes around it.
  static const double _dot = 20;
  static const double _ring = 2;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final dot = SizedBox.square(
      dimension: _dot,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: CategoryDot.colorOf(theme, hex),
          shape: BoxShape.circle,
        ),
      ),
    );
    // The ring (in the text color, apart from the dot by a gap) tells the
    // selected swatch by its shape, not by color alone.
    final mark = Container(
      width: _dot + 4 * _ring,
      height: _dot + 4 * _ring,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? scheme.foreground : const Color(0x00000000),
          width: _ring,
        ),
      ),
      child: dot,
    );
    // One node per swatch: its name, a button, selected or not.
    return MonthraTapTarget(
      child: Semantics(
        label: label,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: ShadIconButton.ghost(
          width: MonthraLayout.controlHeight,
          height: MonthraLayout.controlHeight,
          padding: EdgeInsets.zero,
          icon: ExcludeSemantics(child: mark),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
