import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/currency_select.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/core/forms/validators.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/investments/application/investments_providers.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How the investment form closed with a write. Null when it was closed
/// without one.
sealed class InvestmentFormOutcome {
  const new();
}

final class InvestmentSaved extends InvestmentFormOutcome {
  const new(this.investment);

  final Investment investment;
}

final class InvestmentDeleted extends InvestmentFormOutcome {
  const new();
}

/// The investment was deleted elsewhere while the form was open.
final class InvestmentGone extends InvestmentFormOutcome {
  const new();
}

/// Opens the investment form: a new investment, or [investment]'s name,
/// type, ticker and account and its deletion. A new one opens its page
/// once saved; a deleted one goes back to the portfolio. Shows a toast and
/// answers what was written.
Future<InvestmentFormOutcome?> showInvestmentForm(
  BuildContext context, {
  Investment? investment,
}) async {
  final l10n = context.l10n;
  final router = GoRouter.of(context);
  final outcome = await showMonthraFormSheet<InvestmentFormOutcome>(
    context,
    barrierLabel: l10n.appClose,
    builder: (_) => InvestmentForm(investment: investment),
  );
  if (outcome == null || !context.mounted) return outcome;
  showMonthraToast(
    context,
    title: switch (outcome) {
      InvestmentDeleted() => l10n.investmentDeletedToast,
      InvestmentGone() => l10n.investmentGone,
      InvestmentSaved() when investment == null => l10n.investmentCreatedToast,
      InvestmentSaved() => l10n.investmentSavedToast,
    },
    closeLabel: l10n.appClose,
  );
  switch (outcome) {
    case InvestmentSaved(investment: final saved) when investment == null:
      router.go(AppRoutes.investment(saved.id));
    case InvestmentDeleted() || InvestmentGone():
      router.go(AppRoutes.investments);
    case InvestmentSaved():
      break;
  }
  return outcome;
}

/// The fields of an investment (`POST /investments`,
/// `PATCH /investments/{id}`): name, type, on create how it is tracked
/// (units or value, the type's default first) and its currency, a ticker,
/// and an account to group it under (same currency, never a card;
/// movements never touch its balance). The mode and the currency never
/// change after creation (the server has no field for them).
class InvestmentForm extends ConsumerStatefulWidget {
  const new({this.investment, super.key});

  /// The investment being changed; null for a new one.
  final Investment? investment;

  @override
  ConsumerState<InvestmentForm> createState() => _InvestmentFormState();
}

class _InvestmentFormState extends ConsumerState<InvestmentForm> {
  final _form = GlobalKey<ShadFormState>();
  late final Investment? _before = widget.investment;
  late final TextEditingController _name = TextEditingController(
    text: _before?.name ?? '',
  );
  late final TextEditingController _ticker = TextEditingController(
    text: _before?.ticker ?? '',
  );
  late InvestmentType? _type = _before?.type;
  late InvestmentMode _mode = _before?.mode ?? InvestmentMode.value;

  /// The mode was picked by hand: a type change no longer moves it.
  bool _modePicked = false;
  late Currency _currency = _before?.currency ?? _preferredCurrency;
  late String? _accountId = _before?.accountId;

  /// Bumped when the account must start over (another currency).
  int _accountResets = 0;

  late final _Snapshot _opened = _snapshot();

  bool _busy = false;
  bool _deleting = false;
  ApiException? _error;

  bool get _editing => _before != null;

  Currency get _preferredCurrency =>
      switch (ref.read(authControllerProvider)) {
        SignedIn(:final me) => me.preferences.currencyValue,
        _ => null,
      } ??
      Currency.brl;

  _Snapshot _snapshot() => (
    name: _name.text.trim(),
    ticker: _ticker.text.trim(),
    type: _type,
    mode: _mode,
    currency: _currency,
    accountId: _accountId,
  );

  bool get _dirty => _snapshot() != _opened;

  ApiProblem? get _problem => switch (_error) {
    ApiProblemException(:final problem) => problem,
    _ => null,
  };

  @override
  void dispose() {
    _name.dispose();
    _ticker.dispose();
    super.dispose();
  }

  /// The accounts an investment can sit under: same currency, not a card,
  /// open (the linked one stays listed even if archived since).
  List<Account> _accounts() {
    final all = ref.watch(accountsProvider).value ?? const <Account>[];
    return [
      for (final a in all)
        if (a.currency == _currency &&
            a.type != AccountType.creditCard &&
            (!a.archived || a.id == _before?.accountId))
          a,
    ];
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final type = _type;
    if (type == null) return;
    final before = _before;
    final name = _name.text.trim();
    final ticker = _ticker.text.trim().toUpperCase();
    final writes = ref.read(investmentWritesProvider);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final Investment saved;
      if (before == null) {
        saved = await writes.create(
          InvestmentDraft(
            name: name,
            type: type,
            mode: _mode,
            currency: _currency,
            ticker: ticker,
            accountId: _accountId,
          ),
        );
      } else {
        final changes = InvestmentChanges.between(
          before: before,
          name: name,
          type: type,
          ticker: ticker,
          accountId: _accountId,
        );
        saved = changes.isEmpty
            ? before
            : await writes.update(before.id, changes);
      }
      if (mounted) setState(() => _busy = false);
      navigator.pop(InvestmentSaved(saved));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _refused(e, writes, navigator);
    }
  }

  void _refused(ApiException e, InvestmentWrites writes, NavigatorState nav) {
    if (e case ApiProblemException(code: ProblemCode.notFound) when _editing) {
      writes.refresh();
      nav.pop(const InvestmentGone());
      return;
    }
    setState(() => _error = e);
  }

  Future<void> _delete() async {
    final before = _before;
    if (before == null || _busy) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final writes = ref.read(investmentWritesProvider);
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.investmentDeleteTitle,
      description: l10n.investmentDeleteMessage,
      confirmLabel: l10n.investmentDeleteConfirm,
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
      await writes.delete(before.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = _deleting = false);
      _refused(e, writes, navigator);
      return;
    }
    if (mounted) setState(() => _busy = _deleting = false);
    navigator.pop(const InvestmentDeleted());
  }

  String? _fieldError(String field, {int? max}) {
    final problem = _problem;
    if (problem == null) return null;
    final l10n = context.l10n;
    return switch (problem.codesOf(field).firstOrNull) {
      'currency_mismatch' => l10n.investmentAccountCurrencyMismatch,
      _ => l10n.serverFieldError(problem, field, max: max),
    };
  }

  static const List<String> _fields = [
    'name',
    'type',
    'mode',
    'currency',
    'ticker',
    'accountId',
  ];

  Widget? _alert(AppLocalizations l10n) {
    final error = _error;
    if (error == null) return null;
    if (error case ApiProblemException(code: ProblemCode.limitReached)) {
      return FormAlert(
        message: l10n.investmentsLimitReached,
        destructive: true,
        icon: LucideIcons.circleAlert300,
      );
    }
    final problem = _problem;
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

  String? _validateTicker(String value) {
    final ticker = value.trim().toUpperCase();
    if (ticker.isEmpty) return null;
    final l10n = context.l10n;
    if (ticker.length > InvestmentLimits.maxTicker) {
      return l10n.fieldError(
        FieldCode.tooLong,
        max: InvestmentLimits.maxTicker,
      );
    }
    if (!InvestmentLimits.ticker.hasMatch(ticker)) {
      return l10n.investmentTickerInvalid;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final alert = _alert(l10n);
    const gap = SizedBox(height: MonthraSpacing.x4);
    final before = _before;
    final accounts = _accounts();
    final showTicker =
        _mode == InvestmentMode.units || _ticker.text.trim().isNotEmpty;
    return MonthraFormSheet(
      title: _editing ? l10n.investmentFormEditTitle : l10n.investmentsNew,
      description: _editing ? null : l10n.investmentFormDescription,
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
              _editing ? l10n.investmentFormSave : l10n.investmentFormCreate,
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
            ShadInputFormField(
              id: 'name',
              controller: _name,
              autofocus: !_editing,
              label: Text(l10n.investmentFormName),
              placeholder: Text(l10n.investmentFormNamePlaceholder),
              validator: l10n.validateName,
              forceErrorText: _fieldError(
                'name',
                max: InvestmentLimits.maxName,
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: InvestmentLimits.maxName,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              onChanged: (_) => setState(() => _clearError('name')),
            ),
            gap,
            SelectField(
              id: 'type',
              label: l10n.investmentFormType,
              placeholder: Text(l10n.investmentFormTypePlaceholder),
              choices: [
                for (final type in InvestmentType.creatable)
                  (
                    id: type.wire,
                    child: SelectChoiceRow(
                      icon: investmentTypeIcon(type),
                      text: investmentTypeLabel(l10n, type),
                    ),
                  ),
              ],
              value: _type?.wire,
              validator: (id) =>
                  id == null ? l10n.fieldError(FieldCode.required) : null,
              serverError: _fieldError('type'),
              onChanged: (id) => setState(() {
                _type = InvestmentType.creatable
                    .where((t) => t.wire == id)
                    .firstOrNull;
                if (!_editing && !_modePicked && _type != null) {
                  _mode = _type!.defaultMode;
                }
                _clearError('type');
              }),
            ),
            gap,
            if (before == null) ...[
              SegmentedChoice<InvestmentMode>(
                label: l10n.investmentFormMode,
                options: [
                  for (final mode in const [
                    InvestmentMode.units,
                    InvestmentMode.value,
                  ])
                    (
                      value: mode,
                      label: investmentModeLabel(l10n, mode),
                      icon: null,
                    ),
                ],
                value: _mode,
                onChanged: (mode) => setState(() {
                  _mode = mode;
                  _modePicked = true;
                }),
              ),
              const SizedBox(height: MonthraSpacing.x1),
              _Hint(
                _mode == InvestmentMode.units
                    ? l10n.investmentFormModeUnitsHint
                    : l10n.investmentFormModeValueHint,
              ),
              gap,
              _Label(l10n.investmentFormCurrency),
              CurrencySelect(
                value: _currency,
                label: l10n.investmentFormCurrency,
                onChanged: (currency) => setState(() {
                  if (currency != _currency) {
                    _currency = currency;
                    _accountId = null;
                    _accountResets++;
                  }
                  _clearError('currency');
                }),
              ),
              const SizedBox(height: MonthraSpacing.x1),
              _Hint(l10n.investmentFormFixedHint),
              gap,
            ] else ...[
              _Hint(
                l10n.investmentFormFixed(
                  investmentModeLabel(l10n, before.mode),
                  before.currency.code,
                ),
              ),
              gap,
            ],
            if (showTicker) ...[
              ShadInputFormField(
                id: 'ticker',
                controller: _ticker,
                label: Text(l10n.investmentFormTicker),
                placeholder: Text(l10n.investmentFormTickerPlaceholder),
                description: Text(l10n.investmentFormTickerHint),
                validator: _validateTicker,
                forceErrorText: _fieldError(
                  'ticker',
                  max: InvestmentLimits.maxTicker,
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                maxLength: InvestmentLimits.maxTicker,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                onChanged: (_) => setState(() => _clearError('ticker')),
              ),
              gap,
            ],
            SelectField(
              key: ValueKey(('account', _accountResets)),
              id: 'accountId',
              label: l10n.investmentFormAccount,
              description: l10n.investmentFormAccountHint,
              none: Text(l10n.investmentFormNoAccount),
              choices: accountChoices(l10n, accounts),
              value: _accountId,
              serverError: _fieldError('accountId'),
              onChanged: (id) => setState(() {
                _accountId = id;
                _clearError('accountId');
              }),
            ),
            if (before != null) ...[
              const SizedBox(height: MonthraSpacing.x6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MonthraTapTarget(
                  child: ShadButton.destructive(
                    enabled: !_busy,
                    onPressed: () => unawaited(_delete()),
                    leading: ButtonIcon(LucideIcons.trash2300, busy: _deleting),
                    child: ButtonLabel(l10n.investmentFormDelete),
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
  String ticker,
  InvestmentType? type,
  InvestmentMode mode,
  Currency currency,
  String? accountId,
});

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
