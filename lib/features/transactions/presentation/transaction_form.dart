import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/date_field.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/forms/money_field.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/core/forms/tags_field.dart';
import 'package:monthra/core/forms/validators.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/domain/card_cycle.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/presentation/widgets/category_choices.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What a transaction form did before it closed.
enum TransactionFormResult { created, saved, deleted }

/// What a new transaction starts with ("Pay invoice": a transfer to the
/// card of the invoice's remaining amount). With a [toAccountId], [amount]
/// is in that account's currency, and [toInvoiceMonth] stays when the day
/// changes.
@immutable
final class TransactionPreset {
  const new({
    this.kind = TransactionKind.expense,
    this.accountId,
    this.toAccountId,
    this.amount,
    this.toInvoiceMonth,
  });

  final TransactionKind kind;
  final String? accountId;
  final String? toAccountId;
  final int? amount;
  final YearMonth? toInvoiceMonth;
}

/// Opens the transaction form over the page: a new transaction (from
/// [preset]), or [transaction]'s changes. Shows a toast for what was done
/// and answers it, or null when the form was closed.
Future<TransactionFormResult?> showTransactionForm(
  BuildContext context, {
  Transaction? transaction,
  TransactionPreset preset = const TransactionPreset(),
}) async {
  final l10n = context.l10n;
  var installments = 0;
  final result = await showMonthraFormSheet<TransactionFormResult>(
    context,
    barrierLabel: l10n.appClose,
    builder: (_) => TransactionForm(
      transaction: transaction,
      preset: preset,
      onInstallments: (n) => installments = n,
    ),
  );
  if (result != null && context.mounted) {
    showMonthraToast(
      context,
      title: switch (result) {
        TransactionFormResult.created when installments >= 2 =>
          l10n.transactionCreatedInstallments(installments),
        TransactionFormResult.created => l10n.transactionCreated,
        TransactionFormResult.saved => l10n.transactionSaved,
        TransactionFormResult.deleted => l10n.transactionDeleted,
      },
      closeLabel: l10n.appClose,
    );
  }
  return result;
}

/// Asks how far a change ([deleting]: a deletion) to [transaction], part
/// of a series, goes, among [scopes]. Null when cancelled.
Future<TransactionScope?> showTransactionScope(
  BuildContext context, {
  required Transaction transaction,
  required List<TransactionScope> scopes,
  bool deleting = false,
}) {
  final l10n = context.l10n;
  final installment = transaction.installment;
  final about = switch (installment) {
    final i? => l10n.transactionScopeInstallment(i.number, i.count),
    null => l10n.transactionScopeRecurring,
  };
  final onlyAll = !deleting && scopes.length == 1;
  return showMonthraChoice<TransactionScope>(
    context,
    title: deleting
        ? l10n.transactionScopeDeleteTitle
        : l10n.transactionScopeEditTitle,
    description: onlyAll
        ? '$about ${l10n.transactionScopeAccountMoves}'
        : about,
    destructive: deleting,
    cancelLabel: l10n.appCancel,
    barrierLabel: l10n.appClose,
    options: [
      for (final scope in scopes)
        (value: scope, label: transactionScopeLabel(l10n, scope)),
    ],
  );
}

/// The fields of a transaction (`POST /transactions`,
/// `PATCH /transactions/{id}`): its type (fixed once created), amount,
/// description, category, account (and, for a transfer, where it goes and,
/// between currencies, what arrived), day, the card invoice it falls in,
/// the installments of a new purchase and the tags. A change to an
/// installment or an occurrence asks how far it goes. The server stays the
/// judge: its field errors show under the fields.
class TransactionForm extends ConsumerStatefulWidget {
  const new({
    this.transaction,
    this.preset = const TransactionPreset(),
    this.onInstallments,
    super.key,
  });

  /// The transaction being changed; null for a new one.
  final Transaction? transaction;
  final TransactionPreset preset;

  /// Told the installments of a purchase created, for the toast.
  final ValueChanged<int>? onInstallments;

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

typedef _Snapshot = ({
  TransactionKind kind,
  int? amount,
  int? toAmount,
  String description,
  String? categoryId,
  String? accountId,
  String? toAccountId,
  DateTime date,
  int installments,
  YearMonth? invoice,
  YearMonth? toInvoice,
  List<String> tags,
});

class _TransactionFormState extends ConsumerState<TransactionForm> {
  final _form = GlobalKey<ShadFormState>();
  late final Transaction? _before = widget.transaction;

  late TransactionKind _kind = _before?.kind ?? widget.preset.kind;
  late final MoneyController _amount = MoneyController(
    minor: _before?.amount ?? (_presetArrives ? null : widget.preset.amount),
  );
  late final MoneyController _toAmount = MoneyController(
    minor: _before?.toAmount ?? (_presetArrives ? widget.preset.amount : null),
  );
  late final TextEditingController _description = TextEditingController(
    text: _before?.description ?? '',
  );
  late String? _categoryId = _before?.categoryId;
  late String? _accountId = _before?.accountId ?? _defaultAccount();
  late String? _toAccountId = _before?.toAccountId ?? widget.preset.toAccountId;
  late DateTime _date = _before?.date ?? _today;

  /// 1 for a purchase paid at once.
  int _installments = 1;

  /// The invoices the person picked; null follows the day.
  YearMonth? _invoice;
  late YearMonth? _toInvoice = widget.preset.toInvoiceMonth;

  /// [_toInvoice] is the preset's: the invoice being paid, which a change
  /// of day keeps.
  late bool _toInvoiceFromPreset = _toInvoice != null;
  late List<String> _tags = [...?_before?.tags];

  late final _Snapshot _opened = _snapshot();

  bool _saving = false;
  bool _deleting = false;
  ApiException? _error;

  bool get _busy => _saving || _deleting;
  bool get _editing => _before != null;
  bool get _transfer => _kind == TransactionKind.transfer;
  bool get _imported => _before?.imported ?? false;

  DateTime get _today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _description.addListener(_changed);
  }

  @override
  void dispose() {
    _description
      ..removeListener(_changed)
      ..dispose();
    _amount.dispose();
    _toAmount.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  List<Account> get _allAccounts =>
      ref.read(accountsProvider).value ?? const [];

  /// The preset's account, else the last one used, else the first one
  /// open; never the preset's destination. Paying into an account ("Pay
  /// invoice"), the last one used or the first open one counts only when
  /// it is not a card, in the destination's currency first.
  String? _defaultAccount() {
    final preset = widget.preset;
    final open = [
      for (final a in _allAccounts)
        if (!a.archived && a.id != preset.toAccountId) a,
    ];
    Account? openOne(String? id) => open.where((a) => a.id == id).firstOrNull;
    if (openOne(preset.accountId) case final chosen?) return chosen.id;
    final last = openOne(ref.read(lastTransactionAccountProvider));
    final to = _accountOf(preset.toAccountId);
    if (to == null) return (last ?? open.firstOrNull)?.id;
    for (final sameCurrency in [true, false]) {
      bool fits(Account a) =>
          !a.isCard && (!sameCurrency || a.currency == to.currency);
      if (last != null && fits(last)) return last.id;
      if (open.where(fits).firstOrNull case final first?) return first.id;
    }
    return open.firstOrNull?.id;
  }

  /// A preset's amount with a destination is in the destination's
  /// currency (an invoice's remaining): from an account in another
  /// currency it is what arrives, and what leaves starts empty.
  bool get _presetArrives {
    final preset = widget.preset;
    if (_before != null ||
        preset.amount == null ||
        preset.kind != TransactionKind.transfer) {
      return false;
    }
    final from = _accountOf(_accountId);
    final to = _accountOf(preset.toAccountId);
    return from != null && to != null && from.currency != to.currency;
  }

  Account? _accountOf(String? id) {
    for (final a in _allAccounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  Currency get _preferredCurrency =>
      switch (ref.read(authControllerProvider)) {
        SignedIn(:final me) => me.preferences.currencyValue,
        _ => null,
      } ??
      Currency.brl;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// The invoice the account leg falls in: the one picked, else (while
  /// editing, with the day and account as they were) the stored one, else
  /// the one the day gives.
  YearMonth? _shownInvoice(Account? account) {
    final card = account?.card;
    if (account == null || !account.isCard || card == null) return null;
    final before = _before;
    if (_invoice case final picked?) return picked;
    if (before != null &&
        before.accountId == account.id &&
        _sameDay(before.date, _date) &&
        before.invoiceMonth != null) {
      return before.invoiceMonth;
    }
    return card.invoiceFor(_date);
  }

  /// The invoice a transfer to a card pays: the one picked, else the
  /// stored one, else the last one closed by the day.
  YearMonth? _shownToInvoice(Account? to) {
    final card = to?.card;
    if (!_transfer || to == null || !to.isCard || card == null) return null;
    final before = _before;
    if (_toInvoice case final picked?) return picked;
    if (before != null &&
        before.toAccountId == to.id &&
        _sameDay(before.date, _date) &&
        before.toInvoiceMonth != null) {
      return before.toInvoiceMonth;
    }
    return card.paymentInvoice(_date);
  }

  bool get _crossCurrency {
    final from = _accountOf(_accountId);
    final to = _accountOf(_toAccountId);
    return _transfer &&
        from != null &&
        to != null &&
        from.currency != to.currency;
  }

  _Snapshot _snapshot() => (
    kind: _kind,
    amount: _amount.minor,
    toAmount: _toAmount.minor,
    description: _description.text.trim(),
    categoryId: _categoryId,
    accountId: _accountId,
    toAccountId: _toAccountId,
    date: _date,
    installments: _installments,
    invoice: _invoice,
    toInvoice: _toInvoice,
    tags: _tags,
  );

  bool get _dirty {
    final now = _snapshot();
    final opened = _opened;
    return now.kind != opened.kind ||
        now.amount != opened.amount ||
        now.toAmount != opened.toAmount ||
        now.description != opened.description ||
        now.categoryId != opened.categoryId ||
        now.accountId != opened.accountId ||
        now.toAccountId != opened.toAccountId ||
        !_sameDay(now.date, opened.date) ||
        now.installments != opened.installments ||
        now.invoice != opened.invoice ||
        now.toInvoice != opened.toInvoice ||
        now.tags.join('\n') != opened.tags.join('\n');
  }

  TransactionDraft _draft() => TransactionDraft(
    kind: _kind,
    accountId: _accountId!,
    amount: _amount.minor ?? 0,
    date: _date,
    categoryId: _transfer ? null : _categoryId,
    toAccountId: _transfer ? _toAccountId : null,
    toAmount: _crossCurrency ? _toAmount.minor : null,
    invoiceMonth: _invoice,
    toInvoiceMonth: _transfer ? _toInvoice : null,
    description: _description.text.trim(),
    tags: _tags,
    installments: _kind == TransactionKind.expense && !_editing
        ? _installments
        : null,
  );

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final before = _before;
    final writes = ref.read(transactionWritesProvider);
    final navigator = Navigator.of(context);
    final draft = _draft();
    var scope = TransactionScope.only;
    TransactionChanges? changes;
    if (before != null) {
      changes = TransactionChanges.between(before: before, after: draft);
      if (changes.isEmpty) {
        navigator.pop();
        return;
      }
      final scopes = allowedScopes(before, changes);
      if (scopes.length > 1 || scopes.single != TransactionScope.only) {
        // The question comes before the spinner.
        final picked = await showTransactionScope(
          context,
          transaction: before,
          scopes: scopes,
        );
        if (picked == null || !mounted) return;
        scope = picked;
      }
    }
    setState(() => _saving = true);
    try {
      if (before == null) {
        await writes.create(draft);
        widget.onInstallments?.call(draft.installments ?? 1);
      } else {
        await writes.update(before.id, changes!, scope: scope);
      }
      if (mounted) setState(() => _saving = false);
      navigator.pop(
        before == null
            ? TransactionFormResult.created
            : TransactionFormResult.saved,
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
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
    var scope = TransactionScope.only;
    if (before.inSeries) {
      final picked = await showTransactionScope(
        context,
        transaction: before,
        scopes: TransactionScope.values,
        deleting: true,
      );
      if (picked == null) return;
      scope = picked;
    } else {
      final confirmed = await showMonthraConfirm(
        context,
        title: l10n.transactionDeleteTitle,
        description: l10n.transactionDeleteMessage,
        confirmLabel: l10n.transactionDeleteConfirm,
        cancelLabel: l10n.appCancel,
        barrierLabel: l10n.appClose,
        destructive: true,
      );
      if (!confirmed) return;
    }
    if (!mounted) return;
    setState(() {
      _error = null;
      _deleting = true;
    });
    try {
      await ref.read(transactionWritesProvider).delete(before.id, scope: scope);
      if (mounted) setState(() => _deleting = false);
      navigator.pop(TransactionFormResult.deleted);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _deleting = false;
          _error = e;
        });
      }
    }
  }

  ApiProblem? get _problem => switch (_error) {
    ApiProblemException(:final problem) => problem,
    _ => null,
  };

  /// The server's word on [field], until the form sends again.
  String? _fieldError(String field, {int? max}) {
    final problem = _problem;
    if (problem == null) return null;
    return context.l10n.serverFieldError(problem, field, max: max);
  }

  static const List<String> _fields = [
    'amount',
    'toAmount',
    'description',
    'categoryId',
    'accountId',
    'toAccountId',
    'date',
    'invoiceMonth',
    'toInvoiceMonth',
    'installments',
    'tags',
  ];

  Widget? _alert(AppLocalizations l10n) {
    final error = _error;
    if (error == null) return null;
    final problem = _problem;
    // Errors the fields below show need no alert.
    if (problem != null &&
        problem.errors.isNotEmpty &&
        problem.errors.every((e) => _fields.contains(e.field))) {
      return null;
    }
    return FormAlert.error(l10n.apiError(error));
  }

  /// Leaves the form for [path], where what it lacks is made (an
  /// account, a category).
  VoidCallback _goTo(String path) => () {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(path);
  };

  void _kindChanged(TransactionKind kind) => setState(() {
    _kind = kind;
    _categoryId = null;
    _installments = 1;
  });

  void _accountChanged(String? id) => setState(() {
    _accountId = id;
    _invoice = null;
  });

  void _toAccountChanged(String? id) => setState(() {
    _toAccountId = id;
    _toInvoice = null;
    _toInvoiceFromPreset = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final before = _before;
    final alert = _alert(l10n);
    const gap = SizedBox(height: MonthraSpacing.x4);

    final loaded = ref.watch(accountsProvider).value;
    final accounts = loaded ?? const <Account>[];
    final open = [
      for (final a in accounts)
        if (!a.archived || a.id == before?.accountId) a,
    ];
    final toOpen = [
      for (final a in accounts)
        if ((!a.archived || a.id == before?.toAccountId) && a.id != _accountId)
          a,
    ];
    final account = _accountOf(_accountId);
    final to = _accountOf(_toAccountId);
    final currency = account?.currency ?? _preferredCurrency;
    final kindCategories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (c.kind.name == _kind.name) c,
    ];
    final tagSuggestions = [
      for (final use
          in ref.watch(transactionTagsProvider).value ?? const <TagUse>[])
        use.tag,
    ];
    final invoice = _shownInvoice(account);
    final toInvoice = _shownToInvoice(to);
    final split = _kind == TransactionKind.expense && !_editing;
    final plan = split && _installments >= 2
        ? InstallmentPlan.split(_amount.minor ?? 0, _installments, _date)
        : null;

    final installment = before?.installment;
    final Widget? banner = switch (before) {
      null => null,
      _ when _imported => FormAlert(message: l10n.transactionFormImported),
      _ when installment != null => FormAlert(
        icon: LucideIcons.layers300,
        message: [
          l10n.transactionFormInstallmentOf(
            installment.number,
            installment.count,
          ),
          l10n.transactionFormInstallmentHint,
        ].join('. '),
      ),
      _ when before.recurrence != null => FormAlert(
        icon: LucideIcons.repeat300,
        message:
            '${l10n.transactionFormRecurring}. '
            '${l10n.transactionFormRecurringHint}',
      ),
      _ => null,
    };

    if (loaded != null && open.isEmpty && !_editing) {
      return _NoAccounts(onCreate: _goTo(AppRoutes.accounts));
    }

    return MonthraFormSheet(
      title: _editing
          ? l10n.transactionFormEditTitle
          : l10n.shellNewTransaction,
      labels: (
        close: l10n.appClose,
        discardTitle: l10n.formDiscardTitle,
        discard: l10n.formDiscard,
        keepEditing: l10n.formKeepEditing,
      ),
      dirty: _dirty,
      busy: _busy,
      actions: [
        if (_editing)
          MonthraTapTarget(
            child: ShadButton.destructive(
              enabled: !_busy,
              onPressed: _delete,
              leading: ButtonIcon(LucideIcons.trash2300, busy: _deleting),
              child: ButtonLabel(l10n.transactionFormDelete),
            ),
          )
        else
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
              _editing ? l10n.transactionFormSave : l10n.transactionFormCreate,
              busy: _saving,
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
            if (banner != null) ...[banner, gap],
            if (_editing)
              _FixedKind(kind: _kind)
            else ...[
              _Label(l10n.transactionFormKind),
              SegmentedChoice<TransactionKind>(
                label: l10n.transactionFormKind,
                value: _kind,
                onChanged: _kindChanged,
                options: [
                  for (final kind in const [
                    TransactionKind.expense,
                    TransactionKind.income,
                    TransactionKind.transfer,
                  ])
                    (
                      value: kind,
                      label: transactionKindLabel(l10n, kind),
                      icon: transactionKindIcon(kind),
                    ),
                ],
              ),
            ],
            gap,
            MoneyField(
              id: 'amount',
              controller: _amount,
              currency: currency,
              autofocus: !_editing,
              enabled: !_imported,
              label: split && _installments >= 2
                  ? l10n.transactionFormTotal
                  : l10n.transactionFormAmount,
              validator: (minor) => minor == null || minor == 0
                  ? l10n.fieldError(FieldCode.required)
                  : null,
              serverError: _fieldError('amount'),
              onChanged: (_) => setState(() {}),
            ),
            gap,
            ShadInputFormField(
              id: 'description',
              controller: _description,
              label: Text(l10n.transactionFormDescription),
              description: Text(l10n.transactionFormDescriptionHint),
              forceErrorText: _fieldError(
                'description',
                max: TransactionLimits.maxDescription,
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: TransactionLimits.maxDescription,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
            ),
            gap,
            if (!_transfer) ...[
              if (kindCategories.isEmpty)
                _NoCategories(onManage: _goTo(AppRoutes.categories))
              else
                SelectField(
                  key: ValueKey(('category', _kind)),
                  id: 'categoryId',
                  label: l10n.transactionFormCategory,
                  value: _categoryId,
                  placeholder: Text(l10n.transactionFormCategoryPlaceholder),
                  choices: categoryChoices(kindCategories),
                  serverError: _fieldError('categoryId'),
                  validator: (id) =>
                      id == null ? l10n.fieldError(FieldCode.required) : null,
                  onChanged: (id) => setState(() => _categoryId = id),
                ),
              gap,
            ],
            SelectField(
              id: 'accountId',
              label: _transfer
                  ? l10n.transactionFormFromAccount
                  : l10n.transactionFormAccount,
              value: _accountId,
              placeholder: Text(l10n.transactionFormAccountPlaceholder),
              choices: accountChoices(l10n, open),
              serverError: _fieldError('accountId'),
              validator: (id) =>
                  id == null ? l10n.fieldError(FieldCode.required) : null,
              onChanged: _accountChanged,
            ),
            if (_transfer) ...[
              gap,
              SelectField(
                key: ValueKey(('to', _accountId)),
                id: 'toAccountId',
                label: l10n.transactionFormToAccount,
                value: _toAccountId == _accountId ? null : _toAccountId,
                placeholder: Text(l10n.transactionFormAccountPlaceholder),
                choices: accountChoices(l10n, toOpen),
                serverError: _fieldError('toAccountId'),
                validator: (id) => switch (id) {
                  null => l10n.fieldError(FieldCode.required),
                  final id when id == _accountId =>
                    l10n.transactionFormSameAccount,
                  _ => null,
                },
                onChanged: _toAccountChanged,
              ),
              if (_crossCurrency && to != null) ...[
                gap,
                MoneyField(
                  id: 'toAmount',
                  controller: _toAmount,
                  currency: to.currency,
                  enabled: !_imported,
                  label: l10n.transactionFormToAmount,
                  description: l10n.transactionFormToAmountHint,
                  validator: (minor) => minor == null || minor == 0
                      ? l10n.fieldError(FieldCode.required)
                      : null,
                  serverError: _fieldError('toAmount'),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ],
            gap,
            DateField(
              id: 'date',
              label: l10n.transactionFormDate,
              value: _date,
              enabled: !_imported,
              serverError: _fieldError('date'),
              onChanged: (day) => setState(() {
                _date = day;
                _invoice = null;
                if (!_toInvoiceFromPreset) _toInvoice = null;
              }),
            ),
            if (split) ...[
              gap,
              SelectField(
                id: 'installments',
                label: l10n.transactionFormInstallments,
                value: '$_installments',
                choices: [
                  (id: '1', child: Text(l10n.transactionFormInstallmentsOne)),
                  for (
                    var n = TransactionLimits.minInstallments;
                    n <= TransactionLimits.maxInstallments;
                    n++
                  )
                    (
                      id: '$n',
                      child: Text(l10n.transactionFormInstallmentsCount(n)),
                    ),
                ],
                serverError: _fieldError('installments'),
                validator: (_) =>
                    _installments >= 2 &&
                        (_amount.minor ?? 0) > 0 &&
                        plan == null
                    ? l10n.transactionFormPlanTooSmall
                    : null,
                onChanged: (id) =>
                    setState(() => _installments = int.tryParse(id ?? '') ?? 1),
              ),
              if (plan != null) ...[
                const SizedBox(height: MonthraSpacing.x2),
                _PlanPreview(plan: plan, currency: currency),
              ],
            ],
            if (invoice != null) ...[
              gap,
              _InvoiceSelect(
                key: ValueKey(('invoice', _accountId, invoice)),
                id: 'invoiceMonth',
                label: plan != null
                    ? l10n.transactionFormFirstInvoice
                    : l10n.transactionFormInvoice,
                description: l10n.transactionFormInvoiceHint,
                value: invoice,
                around: account!.card!.invoiceFor(_date),
                before: 3,
                after: 12,
                serverError: _fieldError('invoiceMonth'),
                onChanged: (month) => setState(() => _invoice = month),
              ),
            ],
            if (toInvoice != null) ...[
              gap,
              _InvoiceSelect(
                key: ValueKey(('toInvoice', _toAccountId, toInvoice)),
                id: 'toInvoiceMonth',
                label: l10n.transactionFormToInvoice,
                description: l10n.transactionFormToInvoiceHint,
                value: toInvoice,
                around: to!.card!.paymentInvoice(_date),
                before: 12,
                after: 3,
                serverError: _fieldError('toInvoiceMonth'),
                onChanged: (month) => setState(() {
                  _toInvoice = month;
                  _toInvoiceFromPreset = false;
                }),
              ),
            ],
            gap,
            TagsField(
              value: _tags,
              suggestions: tagSuggestions,
              serverError: _fieldError('tags', max: TransactionLimits.maxTag),
              onChanged: (tags) => setState(() => _tags = tags),
            ),
          ],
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

/// A transaction's type while it is edited: it never changes.
class _FixedKind extends StatelessWidget {
  const new({required this.kind});

  final TransactionKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return MergeSemantics(
      child: Row(
        children: [
          IconTile(transactionKindIcon(kind), size: CategoryIconSize.sm),
          const SizedBox(width: MonthraSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transactionKindLabel(l10n, kind),
                  style: theme.textTheme.label.copyWith(
                    color: theme.colorScheme.foreground,
                  ),
                ),
                Text(
                  l10n.transactionFormKindFixed,
                  style: theme.textTheme.small.copyWith(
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

/// How a purchase splits: the installments' amounts and the last one's day.
class _PlanPreview extends StatelessWidget {
  const new({required this.plan, required this.currency});

  final InstallmentPlan plan;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final format = DisplayFormat.of(context);
    final each = format.money(plan.each, currency);
    final split = plan.first == plan.each
        ? l10n.transactionFormPlanEven(plan.count, each)
        : l10n.transactionFormPlanUneven(
            format.money(plan.first, currency),
            plan.count - 1,
            each,
          );
    return Semantics(
      liveRegion: true,
      child: Text(
        '$split. ${l10n.transactionFormPlanLast(format.day(plan.dates.last))}',
        style: theme.textTheme.small.copyWith(
          color: theme.colorScheme.mutedForeground,
        ),
      ),
    );
  }
}

/// The card invoice a leg falls in: the months [before] and [after]
/// [around] (the default), [value] among them.
class _InvoiceSelect extends StatelessWidget {
  const new({
    required this.id,
    required this.label,
    required this.description,
    required this.value,
    required this.around,
    required this.before,
    required this.after,
    required this.onChanged,
    this.serverError,
    super.key,
  });

  final String id;
  final String label;
  final String description;
  final YearMonth value;
  final YearMonth around;
  final int before;
  final int after;
  final ValueChanged<YearMonth> onChanged;
  final String? serverError;

  @override
  Widget build(BuildContext context) {
    final format = DisplayFormat.of(context);
    final months = {
      for (var i = -before; i <= after; i++) around.addMonths(i),
      value,
    }.toList()..sort();
    return SelectField(
      id: id,
      label: label,
      description: description,
      value: value.toString(),
      serverError: serverError,
      choices: [
        for (final month in months)
          (id: month.toString(), child: Text(format.month(month))),
      ],
      onChanged: (id) {
        if (YearMonth.tryParse(id) case final month?) onChanged(month);
      },
    );
  }
}

/// The category select when no category has the type: a way to create
/// one.
class _NoCategories extends StatelessWidget {
  const new({required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormAlert(
      message: l10n.transactionFormNoCategories,
      action: MonthraTapTarget(
        child: ShadButton.link(
          onPressed: onManage,
          child: ButtonLabel(l10n.transactionFormManageCategories),
        ),
      ),
    );
  }
}

/// The form with no open account to record in: the way to the accounts.
class _NoAccounts extends StatelessWidget {
  const new({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MonthraFormSheet(
      title: l10n.shellNewTransaction,
      labels: (
        close: l10n.appClose,
        discardTitle: l10n.formDiscardTitle,
        discard: l10n.formDiscard,
        keepEditing: l10n.formKeepEditing,
      ),
      actions: [
        MonthraTapTarget(
          child: ShadButton(
            onPressed: onCreate,
            child: ButtonLabel(l10n.accountsCreateFirst),
          ),
        ),
      ],
      child: Text(l10n.transactionFormNoAccounts),
    );
  }
}
