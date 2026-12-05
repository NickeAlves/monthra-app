import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/forms/validators.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/presentation/category_icon_picker.dart';
import 'package:monthra/features/categories/presentation/category_labels.dart';
import 'package:monthra/features/categories/presentation/category_reassign_form.dart';
import 'package:monthra/features/categories/presentation/widgets/color_swatches.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How the category form closed with a write: [CategorySaved] or
/// [CategoryDeleted]. Null when it was closed without one.
sealed class CategoryFormOutcome {
  const new();
}

/// The category as the server saved it (created or changed).
final class CategorySaved extends CategoryFormOutcome {
  const new(this.category);

  final Category category;
}

/// The category was deleted (its records moved to another one first, if
/// it had any).
final class CategoryDeleted extends CategoryFormOutcome {
  const new();
}

/// Opens the category form over the page: a new category, or [category]'s
/// changes and its deletion. Answers what was written (and shows a toast),
/// or null when the form was closed.
Future<CategoryFormOutcome?> showCategoryForm(
  BuildContext context, {
  Category? category,
}) async {
  final l10n = context.l10n;
  final outcome = await showMonthraFormSheet<CategoryFormOutcome>(
    context,
    barrierLabel: l10n.appClose,
    builder: (_) => CategoryForm(category: category),
  );
  if (outcome != null && context.mounted) {
    showMonthraToast(
      context,
      title: switch (outcome) {
        CategoryDeleted() => l10n.categoryDeletedToast,
        CategorySaved() when category == null => l10n.categoryFormCreated,
        CategorySaved() => l10n.categoryFormSaved,
      },
      closeLabel: l10n.appClose,
    );
  }
  return outcome;
}

/// The fields of a category (`POST /categories`, `PATCH /categories/{id}`):
/// its name, its kind (fixed once created), its icon and its color, with a
/// preview of the row lists show. Editing, it also deletes the category,
/// asking where its records go when it has any. The server stays the
/// judge: its field errors show under the fields.
class CategoryForm extends ConsumerStatefulWidget {
  const new({this.category, super.key});

  /// The category being changed; null for a new one.
  final Category? category;

  @override
  ConsumerState<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryForm> {
  /// What a new category starts with.
  static const _newIcon = 'tag';
  static final String _newColor = CategoryColor.forest.hex;

  final _form = GlobalKey<ShadFormState>();
  late final Category? _before = widget.category;
  late final TextEditingController _name = TextEditingController(
    text: _before?.name ?? '',
  );
  late CategoryKind _kind = _before?.kind ?? CategoryKind.expense;
  late String _icon = _before?.icon ?? _newIcon;
  late String _color = (_before?.color ?? _newColor).toUpperCase();

  // What the form held when it opened, to tell a change.
  late final _Snapshot _opened = _snapshot();

  bool _busy = false;

  /// Whether the running request is the delete (its button spins), not
  /// the save.
  bool _deleting = false;
  ApiException? _error;

  bool get _editing => _before != null;

  _Snapshot _snapshot() =>
      (name: _name.text.trim(), kind: _kind, icon: _icon, color: _color);

  bool get _dirty => _snapshot() != _opened;

  ApiProblem? get _problem => switch (_error) {
    ApiProblemException(:final problem) => problem,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _name.addListener(_changed);
  }

  @override
  void dispose() {
    _name
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  String? _validateName(String value) {
    final l10n = context.l10n;
    final name = value.trim();
    if (name.isEmpty) return l10n.fieldError(FieldCode.required);
    if (name.runes.length > CategoryLimits.maxName) {
      return l10n.fieldError(FieldCode.tooLong, max: CategoryLimits.maxName);
    }
    return null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final before = _before;
    final writes = ref.read(categoryWritesProvider);
    final navigator = Navigator.of(context);
    final name = _name.text.trim();
    setState(() => _busy = true);
    try {
      final Category saved;
      if (before == null) {
        saved = await writes.create(
          CategoryDraft(name: name, kind: _kind, icon: _icon, color: _color),
        );
      } else {
        final changes = CategoryChanges.between(
          before: before,
          name: name,
          icon: _icon,
          color: _color,
        );
        saved = changes.isEmpty
            ? before
            : await writes.update(before.id, changes);
      }
      if (mounted) setState(() => _busy = false);
      navigator.pop(CategorySaved(saved));
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e;
        });
      }
    }
  }

  Future<void> _delete() async {
    final before = _before;
    if (before == null || _busy) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.categoryDeleteTitle,
      description: l10n.categoryDeleteMessage,
      confirmLabel: l10n.categoryDeleteConfirm,
      cancelLabel: l10n.appCancel,
      barrierLabel: l10n.appClose,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = _deleting = true;
      _error = null;
    });
    try {
      await ref.read(categoryWritesProvider).delete(before.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = _deleting = false);
      if (e case ApiProblemException(
        code: ProblemCode.categoryInUse || ProblemCode.usedByRecurrence,
      )) {
        // Records point at it: ask which category takes them.
        final deleted = await showCategoryReassignForm(
          context,
          category: before,
        );
        if (deleted && navigator.mounted) {
          navigator.pop(const CategoryDeleted());
        }
      } else {
        setState(() => _error = e);
      }
      return;
    }
    if (mounted) setState(() => _busy = _deleting = false);
    navigator.pop(const CategoryDeleted());
  }

  Future<void> _pickIcon() async {
    final picked = await showCategoryIconPicker(context, selected: _icon);
    if (picked == null || !mounted) return;
    setState(() {
      _icon = picked;
      if (_fieldError('icon') != null) _error = null;
    });
  }

  /// The server's word on [field], until the field changes.
  String? _fieldError(String field, {int? max}) {
    final problem = _problem;
    if (problem == null) return null;
    return context.l10n.serverFieldError(problem, field, max: max);
  }

  static const List<String> _fields = ['name', 'kind', 'icon', 'color'];

  Widget? _alert(AppLocalizations l10n) {
    final error = _error;
    if (error == null) return null;
    if (error case ApiProblemException(code: ProblemCode.limitReached)) {
      return FormAlert(
        message: l10n.categoriesLimitReached(CategoryLimits.maxCategories),
        destructive: true,
        icon: LucideIcons.circleAlert300,
      );
    }
    final problem = _problem;
    // Errors the fields below show need no alert.
    if (problem != null &&
        problem.errors.isNotEmpty &&
        problem.errors.every((e) => _fields.contains(e.field))) {
      return null;
    }
    return FormAlert.error(l10n.apiError(error));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final muted = theme.textTheme.muted.copyWith(
      color: theme.colorScheme.mutedForeground,
    );
    final alert = _alert(l10n);
    const gap = SizedBox(height: MonthraSpacing.x4);
    final before = _before;
    return MonthraFormSheet(
      title: _editing ? l10n.categoryFormEditTitle : l10n.categoriesNew,
      description: _editing ? null : l10n.categoryFormNewDescription,
      labels: (
        close: l10n.appClose,
        discardTitle: l10n.formDiscardTitle,
        discard: l10n.formDiscard,
        keepEditing: l10n.formKeepEditing,
      ),
      dirty: _dirty,
      busy: _busy,
      actions: [
        MonthraTapTarget(
          child: ShadButton.outline(
            enabled: !_busy,
            onPressed: () => Navigator.of(context).maybePop(),
            child: ButtonLabel(l10n.appCancel),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton(
            enabled: !_busy,
            onPressed: _submit,
            child: ButtonLabel(
              _editing ? l10n.categoryFormSave : l10n.categoryFormCreate,
              busy: _busy && !_deleting,
            ),
          ),
        ),
      ],
      child: ShadForm(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (alert != null) ...[alert, gap],
            _Preview(
              name: _name.text.trim(),
              placeholder: l10n.categoriesNew,
              icon: _icon,
              color: _color,
            ),
            gap,
            ShadInputFormField(
              id: 'name',
              controller: _name,
              autofocus: !_editing,
              label: Text(l10n.categoryFormName),
              validator: _validateName,
              forceErrorText: _fieldError('name', max: CategoryLimits.maxName),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: CategoryLimits.maxName,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              onChanged: (_) {
                if (_fieldError('name') != null) {
                  setState(() => _error = null);
                }
              },
              onSubmitted: (_) => unawaited(_submit()),
            ),
            if (before?.defaultKey != null) ...[
              const SizedBox(height: MonthraSpacing.x1),
              Text(l10n.categoryFormDefaultHint, style: muted),
            ],
            gap,
            _Label(l10n.categoryFormKind),
            if (before != null)
              _FixedKind(kind: before.kind)
            else
              _KindPicker(
                value: _kind,
                label: l10n.categoryFormKind,
                onChanged: (kind) => setState(() => _kind = kind),
              ),
            if (_fieldError('kind') case final error?) _FieldError(error),
            gap,
            _Label(l10n.categoryFormIcon),
            _IconField(icon: _icon, onChange: _busy ? null : _pickIcon),
            if (_fieldError('icon') case final error?) _FieldError(error),
            gap,
            _Label(l10n.categoryFormColor),
            CategoryColorSwatches(
              value: _color,
              label: l10n.categoryFormColor,
              onChanged: (hex) => setState(() {
                _color = hex;
                if (_fieldError('color') != null) _error = null;
              }),
            ),
            if (_fieldError('color') case final error?) _FieldError(error),
            if (before != null) ...[
              const SizedBox(height: MonthraSpacing.x6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MonthraTapTarget(
                  child: ShadButton.destructive(
                    enabled: !_busy,
                    onPressed: () => unawaited(_delete()),
                    leading: ButtonIcon(LucideIcons.trash2300, busy: _deleting),
                    child: ButtonLabel(l10n.categoryFormDelete),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

typedef _Snapshot = ({
  String name,
  CategoryKind kind,
  String icon,
  String color,
});

/// The row lists will show: the icon, the name and the color. Decorative:
/// the fields below say the same.
class _Preview extends StatelessWidget {
  const new({
    required this.name,
    required this.placeholder,
    required this.icon,
    required this.color,
  });

  final String name;

  /// Shown while the name is empty.
  final String placeholder;
  final String icon;
  final String color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: scheme.border),
          borderRadius: MonthraRadii.mdAll,
        ),
        child: Padding(
          padding: const EdgeInsets.all(MonthraSpacing.x3),
          child: Row(
            children: [
              CategoryIcon(icon: icon, size: CategoryIconSize.lg),
              const SizedBox(width: MonthraSpacing.x3),
              Expanded(
                child: Text(
                  name.isEmpty ? placeholder : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.label.copyWith(
                    color: name.isEmpty
                        ? scheme.mutedForeground
                        : scheme.foreground,
                  ),
                ),
              ),
              const SizedBox(width: MonthraSpacing.x3),
              CategoryDot(color, size: 10),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field's label above a control that has none of its own.
class _Label extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: MonthraSpacing.x2),
        child: Text(
          text,
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.foreground,
          ),
        ),
      ),
    );
  }
}

/// The server's word under a control that is not a form field.
class _FieldError extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MonthraSpacing.x2),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.destructive,
          ),
        ),
      ),
    );
  }
}

/// The kind of a new category: Expense or Income, side by side.
class _KindPicker extends StatelessWidget {
  const new({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final CategoryKind value;
  final String label;
  final ValueChanged<CategoryKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget option(CategoryKind kind) {
      final selected = kind == value;
      void select() {
        if (!selected) onChanged(kind);
      }

      final leading = Icon(categoryKindIcon(kind));
      final child = ButtonLabel(l10n.categoryKindLabel(kind));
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
      child: Wrap(
        children: [option(CategoryKind.expense), option(CategoryKind.income)],
      ),
    );
  }
}

/// A category's kind while it is edited: it never changes.
class _FixedKind extends StatelessWidget {
  const new({required this.kind});

  final CategoryKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return MergeSemantics(
      child: Row(
        children: [
          Icon(
            categoryKindIcon(kind),
            size: 16,
            color: theme.colorScheme.mutedForeground,
          ),
          const SizedBox(width: MonthraSpacing.x2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.categoryKindLabel(kind),
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.foreground,
                  ),
                ),
                Text(
                  l10n.categoryFormKindFixed,
                  style: theme.textTheme.muted.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The icon in use, its name and the way to the picker.
class _IconField extends StatelessWidget {
  const new({required this.icon, required this.onChange});

  final String icon;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        CategoryIcon(icon: icon),
        const SizedBox(width: MonthraSpacing.x3),
        Expanded(
          child: Text(
            l10n.categoryIconLabel(icon),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.foreground,
            ),
          ),
        ),
        const SizedBox(width: MonthraSpacing.x3),
        // Bounded, so the label shortens rather than overflow at large
        // text sizes.
        Flexible(
          child: MonthraTapTarget(
            child: ShadButton.outline(
              enabled: onChange != null,
              onPressed: onChange,
              child: ButtonLabel(l10n.categoryFormChangeIcon),
            ),
          ),
        ),
      ],
    );
  }
}
