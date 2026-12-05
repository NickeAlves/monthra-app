import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/components/button_label.dart';
import 'package:monthra/core/design_system/components/tap_target.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One option of a [SegmentedChoice].
typedef SegmentedOption<T> = ({T value, String label, IconData? icon});

/// One of a few [options] side by side (wrapping when they do not fit):
/// the selected one filled (secondary), the others ghost. Assistive
/// technologies read [label] as the group and each option as a selected
/// or unselected button of a mutually exclusive group.
class SegmentedChoice<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final List<SegmentedOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    Widget option(SegmentedOption<T> option) {
      final selected = option.value == value;
      void select() {
        if (!selected) onChanged(option.value);
      }

      final icon = option.icon;
      final leading = icon == null ? null : Icon(icon);
      final child = ButtonLabel(option.label);
      // One node per option, its selected state inside (shadcn splits a
      // button's flags, label and tap across nodes).
      return MonthraTapTarget(
        child: Semantics(
          selected: selected,
          inMutuallyExclusiveGroup: true,
          child: selected
              ? ShadButton.secondary(
                  onPressed: select,
                  leading: leading,
                  child: child,
                )
              : ShadButton.ghost(
                  onPressed: select,
                  leading: leading,
                  child: child,
                ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: label,
      child: Wrap(children: [for (final o in options) option(o)]),
    );
  }
}
