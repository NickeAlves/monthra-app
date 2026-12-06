import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/categories/presentation/category_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Opens the icon picker over the form (a dialog, a bottom sheet on a
/// phone): the curated Lucide icons by theme ([CategoryIcons.groups]),
/// [selected] marked. Answers the name picked, or null when closed.
Future<String?> showCategoryIconPicker(
  BuildContext context, {
  required String selected,
}) => showMonthraFormSheet<String>(
  context,
  barrierLabel: context.l10n.appClose,
  builder: (_) => CategoryIconPicker(selected: selected),
);

/// The icons a category may take, in titled groups; a tap picks one and
/// closes. Each button reads the icon's name and whether it is the one in
/// use.
class CategoryIconPicker extends StatelessWidget {
  const new({required this.selected, super.key});

  /// The icon in use (kebab-case), which may be outside the set.
  final String selected;

  /// The side the icon buttons are drawn at.
  static const double buttonSide = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return MonthraFormSheet(
      title: l10n.categoryIconPickerTitle,
      labels: (
        close: l10n.appClose,
        discardTitle: l10n.formDiscardTitle,
        discard: l10n.formDiscard,
        keepEditing: l10n.formKeepEditing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, MapEntry(key: group, value: names))
              in CategoryIcons.groups.entries.indexed) ...[
            if (i > 0) const SizedBox(height: MonthraSpacing.x4),
            Semantics(
              header: true,
              child: Text(
                l10n.categoryIconGroup(group.name),
                style: theme.textTheme.small.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
            const SizedBox(height: MonthraSpacing.x2),
            Wrap(
              spacing: MonthraSpacing.x1,
              runSpacing: MonthraSpacing.x1,
              children: [
                for (final name in names)
                  _IconOption(
                    name: name,
                    label: l10n.categoryIconLabel(name),
                    selected: name == selected,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  const new({required this.name, required this.label, required this.selected});

  final String name;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    void pick() => Navigator.of(context).pop(name);
    final icon = Icon(
      CategoryIcons.resolve(name),
      size: 20,
      semanticLabel: label,
    );
    // One node per icon (shadcn splits a button's flags and label), with
    // the selected state in it. The one in use is filled in ink and takes
    // the focus, so the keyboard starts from it.
    return MonthraTapTarget(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: selected
            ? ShadIconButton(
                width: CategoryIconPicker.buttonSide,
                height: CategoryIconPicker.buttonSide,
                autofocus: true,
                icon: icon,
                onPressed: pick,
              )
            : ShadIconButton.ghost(
                width: CategoryIconPicker.buttonSide,
                height: CategoryIconPicker.buttonSide,
                icon: icon,
                onPressed: pick,
              ),
      ),
    );
  }
}
