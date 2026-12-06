import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One choice of a [SelectField]: the id it stands for and how it shows.
typedef SelectChoice = ({String id, Widget child});

/// A select of ids that fills its form's width, labeled for assistive
/// technologies (shadcn's label is text above it). [none], when given, is
/// the choice of nothing (a filter's "Any account"), answered as null;
/// otherwise [placeholder] shows until something is picked. The field
/// reads [value] when it first builds: give it a key that changes with a
/// value set from outside.
class SelectField extends StatelessWidget {
  const new({
    required this.id,
    required this.label,
    required this.choices,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.none,
    this.description,
    this.serverError,
    this.validator,
    this.enabled = true,
    super.key,
  });

  /// The field's id in its `ShadForm`.
  final String id;
  final String label;
  final List<SelectChoice> choices;
  final String? value;
  final ValueChanged<String?> onChanged;
  final Widget? placeholder;
  final Widget? none;
  final String? description;
  final String? serverError;
  final String? Function(String? id)? validator;
  final bool enabled;

  // The id of [none]: no real id is empty.
  static const String _none = '';

  @override
  Widget build(BuildContext context) {
    final none = this.none;
    final known = choices.any((c) => c.id == value);
    final initial = known ? value : (none != null ? _none : null);
    return LayoutBuilder(
      // The form field loosens the width it gets: fill the form.
      builder: (context, constraints) => Semantics(
        container: true,
        button: true,
        label: label,
        child: ShadSelectFormField<String>(
          id: id,
          label: ExcludeSemantics(child: Text(label)),
          description: switch (description) {
            final text? => Text(text),
            null => null,
          },
          initialValue: initial,
          minWidth: constraints.maxWidth,
          enabled: enabled,
          forceErrorText: serverError,
          placeholder: placeholder,
          validator: validator == null
              ? null
              : (id) => validator!(id == _none ? null : id),
          options: [
            if (none != null) ShadOption(value: _none, child: none),
            for (final choice in choices)
              ShadOption(value: choice.id, child: choice.child),
          ],
          selectedOptionBuilder: (context, id) {
            if (id == _none && none != null) return none;
            for (final choice in choices) {
              if (choice.id == id) return choice.child;
            }
            return placeholder ?? const SizedBox.shrink();
          },
          onChanged: (id) => onChanged(id == null || id == _none ? null : id),
        ),
      ),
    );
  }
}

/// A choice's row: its [icon] (a plain glyph, like a date field's
/// calendar, so the field keeps its height on a desktop), the name on one
/// line, and an optional muted [trailing] (a currency code).
class SelectChoiceRow extends StatelessWidget {
  const new({required this.icon, required this.text, this.trailing, super.key});

  final IconData icon;
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final trailing = this.trailing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 16, color: theme.colorScheme.mutedForeground),
        ),
        const SizedBox(width: MonthraSpacing.x2),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (trailing != null) ...[
          const SizedBox(width: MonthraSpacing.x2),
          Text(
            trailing,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}
