import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/currency_select.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/forms/money_field.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/core/forms/validators.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/budgets/application/budgets_providers.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:monthra/features/budgets/domain/budgets_view.dart';
import 'package:monthra/features/budgets/presentation/budget_labels.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/presentation/widgets/category_choices.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How the budget form closed with a write: [BudgetSaved], [BudgetDeleted]
/// or [BudgetGone]. Null when it was closed without one.
sealed class BudgetFormOutcome {
  const new();
}

/// The budget as the server saved it (created or changed).
final class BudgetSaved extends BudgetFormOutcome {
  const new(this.budget);

  final Budget budget;
}

/// The budget was deleted.
final class BudgetDeleted extends BudgetFormOutcome {
  const new();
}

/// The budget was deleted elsewhere while the form was open.
final class BudgetGone extends BudgetFormOutcome {
  const new();
}

/// Opens the budget form over the page: a new budget for [month], or
/// [budget]'s limit and warning share and its deletion. Answers what was
/// written (and shows a toast), or null when the form was closed.
/// [current] is the reader's month: it decides what a change reaches.
Future<BudgetFormOutcome?> showBudgetForm(
  BuildContext context, {
  required YearMonth month,
  required YearMonth current,
  Budget? budget,
  Category? category,
}) async {
  final l10n = context.l10n;
  final outcome = await showMonthraFormSheet<BudgetFormOutcome>(
    context,
    barrierLabel: l10n.appClose,
    builder: (_) => BudgetForm(
      month: month,
      current: current,
      budget: budget,
      category: category,
    ),
  );
  if (outcome != null && context.mounted) {
    showMonthraToast(
      context,
      title: switch (outcome) {
        BudgetDeleted() => l10n.budgetDeletedToast,
        BudgetGone() => l10n.budgetGone,
        BudgetSaved() when budget == null => l10n.budgetCreatedToast,
        BudgetSaved() => l10n.budgetSavedToast,
      },
      closeLabel: l10n.appClose,
    );
  }
  return outcome;
}

/// The fields of a budget (`POST /budgets`, `PATCH /budgets/{id}`): on
/// create its expense category (one without a budget in the month), its
/// currency (only expenses in it count) and limit; then and when editing,
/// the limit and the warning share. Editing shows what was spent, leads to
/// the month's entries of the category and deletes. The server stays the
/// judge: its field errors show under the fields.
class BudgetForm extends ConsumerStatefulWidget {
  const new({
    required this.month,
    required this.current,
    this.budget,
    this.category,
    super.key,
  });

  final YearMonth month;
  final YearMonth current;

  /// The budget being changed; null for a new one.
  final Budget? budget;

  /// [budget]'s category; null when it is not in the list.
  final Category? category;

  @override
  ConsumerState<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<BudgetForm> {
  final _form = GlobalKey<ShadFormState>();
  late final Budget? _before = widget.budget;
  String? _categoryId;
  late Currency _currency = _before?.currency ?? _preferredCurrency;
  late final MoneyController _limit = MoneyController(minor: _before?.limit);
  late int _warnAt = _before?.warnAt ?? BudgetLimits.defaultWarnAt;

  /// Bumped when the category must start over (it took a budget
  /// meanwhile): the select reads its value when it first builds.
  int _categoryResets = 0;

  // What the form held when it opened, to tell a change.
  late final _Snapshot _opened = _snapshot();

  bool _busy = false;

  /// Whether the running request is the delete (its button spins), not
  /// the save.
  bool _deleting = false;
  ApiException? _error;

  bool get _editing => _before != null;

  BudgetMonthKind get _kind =>
      widget.month < widget.current ? BudgetMonthKind.past : .current;

  Currency get _preferredCurrency =>
      switch (ref.read(authControllerProvider)) {
        SignedIn(:final me) => me.preferences.currencyValue,
        _ => null,
      } ??
      Currency.brl;

  _Snapshot _snapshot() => (
    categoryId: _categoryId,
    currency: _currency,
    limit: _limit.minor,
    warnAt: _warnAt,
  );

  bool get _dirty => _snapshot() != _opened;

  ApiProblem? get _problem => switch (_error) {
    ApiProblemException(:final problem) => problem,
    _ => null,
  };

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  /// The expense categories with no budget in the month, from the lists
  /// the page reads (they follow a budget taken elsewhere).
  List<Category> _available() {
    final month = ref.watch(budgetMonthProvider(widget.month)).value;
    final categories = ref.watch(categoriesProvider).value;
    if (month == null || categories == null) return const [];
    return BudgetsView.build(
      month: month,
      categories: categories,
      current: widget.current,
    ).available;
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final before = _before;
    final limit = _limit.minor;
    final categoryId = _categoryId;
    if (limit == null || (before == null && categoryId == null)) return;
    final writes = ref.read(budgetWritesProvider);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final Budget saved;
      if (before == null) {
        saved = await writes.create(
          BudgetDraft(
            categoryId: categoryId!,
            month: widget.month,
            currency: _currency,
            limit: limit,
            warnAt: _warnAt,
          ),
        );
      } else {
        final changes = BudgetChanges.between(
          before: before,
          limit: limit,
          warnAt: _warnAt,
        );
        saved = changes.isEmpty
            ? before
            : await writes.update(before.id!, changes);
      }
      if (mounted) setState(() => _busy = false);
      navigator.pop(BudgetSaved(saved));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _refused(e, writes, navigator);
    }
  }

  void _refused(ApiException e, BudgetWrites writes, NavigatorState nav) {
    if (e case ApiProblemException(code: ProblemCode.notFound) when _editing) {
      // Deleted elsewhere: the lists read again, and the form goes.
      writes.refresh();
      nav.pop(const BudgetGone());
      return;
    }
    if (e case ApiProblemException(code: ProblemCode.budgetExists)) {
      // The category took a budget meanwhile: pick another.
      writes.refresh();
      setState(() {
        _categoryId = null;
        _categoryResets++;
      });
    }
    setState(() => _error = e);
  }

  Future<void> _delete() async {
    final before = _before;
    if (before == null || _busy) return;
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final navigator = Navigator.of(context);
    final writes = ref.read(budgetWritesProvider);
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.budgetDeleteTitle,
      description: switch (_kind) {
        BudgetMonthKind.past => l10n.budgetDeleteMessagePast(
          format.monthInline(widget.month),
        ),
        _ => l10n.budgetDeleteMessageCurrent,
      },
      confirmLabel: l10n.budgetDeleteConfirm,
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
      await writes.delete(before.id!);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = _deleting = false);
      _refused(e, writes, navigator);
      return;
    }
    if (mounted) setState(() => _busy = _deleting = false);
    navigator.pop(const BudgetDeleted());
  }

  /// Closes the form and opens the month's entries of the category.
  void _seeTransactions() {
    final before = _before;
    if (before == null) return;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(
      TransactionsQuery(
        month: before.month,
        categoryId: before.categoryId,
      ).location(widget.current),
    );
  }

  /// The server's word on [field], until the field changes.
  String? _fieldError(String field) {
    final problem = _problem;
    if (problem == null) return null;
    return context.l10n.serverFieldError(problem, field);
  }

  static const List<String> _fields = [
    'categoryId',
    'currency',
    'limit',
    'warnAt',
  ];

  Widget? _alert(AppLocalizations l10n) {
    final error = _error;
    if (error == null) return null;
    if (error case ApiProblemException(code: ProblemCode.budgetExists)) {
      return FormAlert(
        message: l10n.budgetExists,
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

  void _clearError(String field) {
    if (_fieldError(field) != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final alert = _alert(l10n);
    const gap = SizedBox(height: MonthraSpacing.x4);
    final before = _before;
    final description = [
      l10n.budgetFormMonth(format.monthInline(widget.month)),
      budgetScopeLine(
        context,
        _kind,
        month: widget.month,
        current: widget.current,
      ),
    ].join(' ');
    final available = before == null ? _available() : const <Category>[];
    return MonthraFormSheet(
      title: _editing ? l10n.budgetFormEditTitle : l10n.budgetsNew,
      description: description,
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
              _editing ? l10n.budgetFormSave : l10n.budgetFormCreate,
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
            if (before != null) ...[
              _Header(budget: before, category: widget.category),
              gap,
            ] else ...[
              SelectField(
                key: ValueKey(('category', _categoryResets)),
                id: 'categoryId',
                label: l10n.budgetFormCategory,
                placeholder: Text(l10n.budgetFormCategoryPlaceholder),
                choices: categoryChoices(available),
                value: _categoryId,
                validator: (id) =>
                    id == null ? l10n.fieldError(FieldCode.required) : null,
                serverError: _fieldError('categoryId'),
                onChanged: (id) => setState(() {
                  _categoryId = id;
                  _clearError('categoryId');
                }),
              ),
              gap,
              _Label(l10n.budgetFormCurrency),
              CurrencySelect(
                value: _currency,
                label: l10n.budgetFormCurrency,
                onChanged: (currency) => setState(() {
                  _currency = currency;
                  _clearError('currency');
                }),
              ),
              if (_fieldError('currency') case final error?) _FieldError(error),
              const SizedBox(height: MonthraSpacing.x1),
              _Hint(l10n.budgetFormCurrencyHint),
              gap,
            ],
            MoneyField(
              id: 'limit',
              controller: _limit,
              currency: _currency,
              label: l10n.budgetFormLimit,
              autofocus: _editing,
              validator: (minor) => minor == null || minor == 0
                  ? l10n.fieldError(FieldCode.required)
                  : null,
              serverError: _fieldError('limit'),
              onChanged: (_) => setState(() => _clearError('limit')),
              onSubmitted: (_) => unawaited(_submit()),
            ),
            gap,
            SelectField(
              id: 'warnAt',
              label: l10n.budgetFormWarnAt,
              description: l10n.budgetFormWarnAtHint,
              choices: [
                for (final share in BudgetLimits.warnAtChoicesWith(_warnAt))
                  (
                    id: '$share',
                    child: Text(
                      l10n.budgetFormWarnAtOption(format.percent(share / 100)),
                    ),
                  ),
              ],
              value: '$_warnAt',
              serverError: _fieldError('warnAt'),
              onChanged: (id) => setState(() {
                _warnAt = int.tryParse(id ?? '') ?? _warnAt;
                _clearError('warnAt');
              }),
            ),
            if (before != null) ...[
              const SizedBox(height: MonthraSpacing.x6),
              Wrap(
                spacing: MonthraSpacing.x3,
                runSpacing: MonthraSpacing.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  MonthraTapTarget(
                    child: ShadButton.destructive(
                      enabled: !_busy,
                      onPressed: () => unawaited(_delete()),
                      leading: ButtonIcon(
                        LucideIcons.trash2300,
                        busy: _deleting,
                      ),
                      child: ButtonLabel(l10n.budgetFormDelete),
                    ),
                  ),
                  MonthraTapTarget(
                    child: ShadButton.link(
                      enabled: !_busy,
                      onPressed: _seeTransactions,
                      child: ButtonLabel(l10n.budgetSeeTransactions),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

typedef _Snapshot = ({
  String? categoryId,
  Currency currency,
  int? limit,
  int warnAt,
});

/// The budget being edited: its category, its currency (both fixed) and
/// what the month's expenses took of it so far.
class _Header extends StatelessWidget {
  const new({required this.budget, required this.category});

  final Budget budget;
  final Category? category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final format = DisplayFormat.of(context);
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: scheme.border),
          borderRadius: MonthraRadii.mdAll,
        ),
        child: Padding(
          padding: const EdgeInsets.all(MonthraSpacing.x3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CategoryIcon(icon: category?.icon ?? 'tag'),
                  const SizedBox(width: MonthraSpacing.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category?.name ?? l10n.budgetsCategoryGone,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.label.copyWith(
                            color: scheme.foreground,
                          ),
                        ),
                        Text(
                          l10n.budgetsSpentOf(
                            format.money(budget.spent, budget.currency),
                            format.money(budget.limit, budget.currency),
                          ),
                          style: theme.textTheme.small.copyWith(
                            color: scheme.mutedForeground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: MonthraSpacing.x3),
                  Text(
                    budget.currency.code,
                    style: theme.textTheme.small.copyWith(
                      color: scheme.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MonthraSpacing.x3),
              UsageBar(
                used: budget.usage,
                scheduled: budget.scheduledShare,
                marker: budget.warnAt / 100,
                color: budgetStatusColor(scheme, budget.status),
              ),
              const SizedBox(height: MonthraSpacing.x1),
              BudgetStatusBadge(budget.status),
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

/// A muted sentence under a control.
class _Hint extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Text(
      text,
      style: theme.textTheme.muted.copyWith(
        color: theme.colorScheme.mutedForeground,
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
