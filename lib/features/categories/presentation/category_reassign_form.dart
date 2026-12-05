import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/domain/categories_view.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Asks which category takes [category]'s transactions, recurrences and
/// investment income (the server refused to delete it while they point at
/// it), then deletes it with `?reassignTo=`. True once deleted; false when
/// closed, or when no other category of its kind exists.
Future<bool> showCategoryReassignForm(
  BuildContext context, {
  required Category category,
}) async {
  final deleted = await showMonthraFormSheet<bool>(
    context,
    barrierLabel: context.l10n.appClose,
    builder: (_) => CategoryReassignForm(category: category),
  );
  return deleted ?? false;
}

/// The question of [showCategoryReassignForm]: the other categories of the
/// same kind in a select, and "Move and delete".
class CategoryReassignForm extends ConsumerStatefulWidget {
  const new({required this.category, super.key});

  final Category category;

  @override
  ConsumerState<CategoryReassignForm> createState() =>
      _CategoryReassignFormState();
}

class _CategoryReassignFormState extends ConsumerState<CategoryReassignForm> {
  final _form = GlobalKey<ShadFormState>();
  String? _target;

  /// Counts the selects shown: a new one replaces the old after the chosen
  /// category turned out to be gone (a select keeps its first value).
  int _attempt = 0;
  bool _busy = false;
  ApiException? _error;

  /// Whether the server refused the target (`reassignTo`): deleted
  /// elsewhere meanwhile, since the select only offers the same kind.
  bool _targetRefused(ApiException error) => switch (error) {
    ApiProblemException(:final problem) =>
      problem.codesOf('reassignTo').isNotEmpty,
    _ => false,
  };

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final target = _target;
    if (target == null) return;
    final writes = ref.read(categoryWritesProvider);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await writes.delete(widget.category.id, reassignTo: target);
      if (mounted) setState(() => _busy = false);
      navigator.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      final refused = _targetRefused(e);
      // The list shows the categories as they are now.
      if (refused) ref.invalidate(categoriesProvider);
      setState(() {
        _busy = false;
        _error = e;
        if (refused) {
          _target = null;
          _attempt++;
        }
      });
    }
  }

  Widget? _alert(AppLocalizations l10n) {
    final error = _error;
    if (error == null) return null;
    if (_targetRefused(error)) {
      return FormAlert(
        message: l10n.categoryReassignGone,
        destructive: true,
        icon: LucideIcons.circleAlert300,
      );
    }
    return FormAlert.error(l10n.apiError(error));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = widget.category;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final targets = CategoriesView.build(categories).reassignTargets(category);
    final labels = (
      close: l10n.appClose,
      discardTitle: l10n.formDiscardTitle,
      discard: l10n.formDiscard,
      keepEditing: l10n.formKeepEditing,
    );
    if (targets.isEmpty) {
      return MonthraFormSheet(
        title: l10n.categoryReassignTitle,
        labels: labels,
        actions: [
          MonthraTapTarget(
            child: ShadButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: ButtonLabel(l10n.appClose),
            ),
          ),
        ],
        child: FormAlert(
          message: l10n.categoryReassignNoTarget(category.kind.name),
        ),
      );
    }
    final alert = _alert(l10n);
    return MonthraFormSheet(
      title: l10n.categoryReassignTitle,
      description: l10n.categoryReassignMessage(category.name),
      labels: labels,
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
          child: ShadButton.destructive(
            enabled: !_busy,
            onPressed: _submit,
            child: ButtonLabel(l10n.categoryReassignConfirm, busy: _busy),
          ),
        ),
      ],
      child: ShadForm(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (alert != null) ...[
              alert,
              const SizedBox(height: MonthraSpacing.x4),
            ],
            // The form field loosens the width it gets: fill the form.
            LayoutBuilder(
              builder: (context, constraints) => Semantics(
                container: true,
                button: true,
                label: l10n.categoryReassignTarget,
                child: ShadSelectFormField<String>(
                  key: ValueKey(_attempt),
                  id: 'reassignTo',
                  label: Text(l10n.categoryReassignTarget),
                  initialValue: _target,
                  minWidth: constraints.maxWidth,
                  placeholder: Text(l10n.categoryReassignPlaceholder),
                  validator: (id) =>
                      id == null ? l10n.fieldError(FieldCode.required) : null,
                  options: [
                    for (final target in targets)
                      ShadOption(
                        value: target.id,
                        child: _TargetOption(category: target),
                      ),
                  ],
                  selectedOptionBuilder: (_, id) {
                    for (final target in targets) {
                      if (target.id == id) {
                        return _TargetOption(category: target);
                      }
                    }
                    return Text(l10n.categoryReassignPlaceholder);
                  },
                  onChanged: (id) => setState(() => _target = id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A category in the select: its icon and name.
class _TargetOption extends StatelessWidget {
  const new({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CategoryIcon(icon: category.icon, size: CategoryIconSize.sm),
      const SizedBox(width: MonthraSpacing.x2),
      Flexible(
        child: Text(
          category.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
