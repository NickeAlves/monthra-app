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
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrence_rule.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/features/transactions/presentation/widgets/repeat_fields.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What a transaction form did before it closed ([recurrenceCreated]:
/// "Repeat" was on).
enum TransactionFormResult { created, saved, deleted, recurrenceCreated }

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
    this.repeat = false,
  });

  final TransactionKind kind;
  final String? accountId;
  final String? toAccountId;
  final int? amount;
  final YearMonth? toInvoiceMonth;

  /// Starts with "Repeat" on: a new recurrence ("New recurring").
  final bool repeat;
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
        TransactionFormResult.recurrenceCreated => l10n.recurrenceCreatedToast,
      },
      closeLabel: l10n.appClose,
    );
  }
  return result;
}

/// Opens [recurrence]'s form over the page: the transaction fields, its
/// rule and end, and while it runs the day of its next occurrence. Shows a
/// toast when saved and answers [TransactionFormResult.saved], or null
/// when the form was closed (or nothing changed).
Future<TransactionFormResult?> showRecurrenceForm(
  BuildContext context, {
  required Recurrence recurrence,
}) async {
  final l10n = context.l10n;
  final result = await showMonthraFormSheet<TransactionFormResult>(
    context,
    barrierLabel: l10n.appClose,
    builder: (_) => TransactionForm(recurrence: recurrence),
  );
  if (result != null && context.mounted) {
    showMonthraToast(
      context,
      title: l10n.recurrenceSavedToast,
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
///
/// "Repeat" (on a new one) makes it a recurrence (`POST /recurrences`):
/// the day is the first, the rule and the end follow, installments and
/// invoices leave (the server picks each occurrence's invoice by its day).
/// With [recurrence] the form edits that recurrence
/// (`PATCH /recurrences/{id}`): its fields, rule and end, and the day of
/// its next occurrence, which follows the rule until picked.
class TransactionForm extends ConsumerStatefulWidget {
  const new({
    this.transaction,
    this.recurrence,
    this.preset = const TransactionPreset(),
    this.onInstallments,
    super.key,
  }) : assert(
         transaction == null || recurrence == null,
         'a transaction or a recurrence',
       );

  /// The transaction being changed; null for a new one.
  final Transaction? transaction;

  /// The recurrence being changed.
  final Recurrence? recurrence;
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
  bool repeat,
  RecurrenceFrequency frequency,
  String interval,
  RepeatEnd end,
  DateTime? endDate,
  String count,
  DateTime? pickedNext,
});

class _TransactionFormState extends ConsumerState<TransactionForm> {
  final _form = GlobalKey<ShadFormState>();
  late final Transaction? _before = widget.transaction;
  late final Recurrence? _recurrence = widget.recurrence;

  late TransactionKind _kind =
      _before?.kind ?? _recurrence?.kind ?? widget.preset.kind;
  late final MoneyController _amount = MoneyController(
    minor:
        _before?.amount ??
        _recurrence?.amount ??
        (_presetArrives ? null : widget.preset.amount),
  );
  late final MoneyController _toAmount = MoneyController(
    minor:
        _before?.toAmount ??
        _recurrence?.toAmount ??
        (_presetArrives ? widget.preset.amount : null),
  );
  late final TextEditingController _description = TextEditingController(
    text: _before?.description ?? _recurrence?.description ?? '',
  );
  late String? _categoryId = _before?.categoryId ?? _recurrence?.categoryId;
  late String? _accountId =
      _before?.accountId ?? _recurrence?.accountId ?? _defaultAccount();
  late String? _toAccountId =
      _before?.toAccountId ??
      _recurrence?.toAccountId ??
      widget.preset.toAccountId;

  /// The day of a transaction, or the first of a new recurrence.
  late DateTime _date =
      _before?.date ??
      _recurrence?.nextDate ??
      _recurrence?.startDate ??
      _today;

  /// 1 for a purchase paid at once.
  int _installments = 1;

  /// The invoices the person picked; null follows the day.
  YearMonth? _invoice;
  late YearMonth? _toInvoice = widget.preset.toInvoiceMonth;

  /// [_toInvoice] is the preset's: the invoice being paid, which a change
  /// of day keeps.
  late bool _toInvoiceFromPreset = _toInvoice != null;
  late List<String> _tags = [...?_before?.tags ?? _recurrence?.tags];

  /// "Repeat": the form makes a recurrence (or edits [_recurrence]).
  late bool _repeat =
      _recurrence != null || (_before == null && widget.preset.repeat);
  late RecurrenceFrequency _frequency =
      _recurrence?.frequency ?? RecurrenceFrequency.monthly;
  late final TextEditingController _interval = TextEditingController(
    text: '${_recurrence?.interval ?? 1}',
  );
  late RepeatEnd _end = _recurrence?.endDate == null
      ? RepeatEnd.never
      : RepeatEnd.onDay;
  late DateTime? _endDate = _recurrence?.endDate;
  final TextEditingController _count = TextEditingController();

  /// The day of [_recurrence]'s next occurrence the person picked: sent
  /// as its new start. Null follows the rule.
  DateTime? _pickedNext;

  late final _Snapshot _opened = _snapshot();

  bool _saving = false;
  bool _deleting = false;
  ApiException? _error;

  bool get _busy => _saving || _deleting;
  bool get _editing => _before != null || _recurrence != null;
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
    _interval.dispose();
    _count.dispose();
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
    if (_editing ||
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
    repeat: _repeat,
    frequency: _frequency,
    interval: _interval.text,
    end: _end,
    endDate: _endDate,
    count: _count.text,
    pickedNext: _pickedNext,
  );

  bool _sameOptionalDay(DateTime? a, DateTime? b) =>
      a == null || b == null ? a == b : _sameDay(a, b);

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
        now.tags.join('\n') != opened.tags.join('\n') ||
        now.repeat != opened.repeat ||
        (now.repeat &&
            (now.frequency != opened.frequency ||
                now.interval != opened.interval ||
                now.end != opened.end ||
                !_sameOptionalDay(now.endDate, opened.endDate) ||
                now.count != opened.count ||
                !_sameOptionalDay(now.pickedNext, opened.pickedNext)));
  }

  int get _intervalValue => (int.tryParse(_interval.text) ?? 1).clamp(
    RecurrenceLimits.minInterval,
    RecurrenceLimits.maxInterval,
  );

  int? get _countValue => switch (int.tryParse(_count.text)) {
    final n?
        when n >= RecurrenceLimits.minCount && n <= RecurrenceLimits.maxCount =>
      n,
    _ => null,
  };

  /// The rule the fields describe: from the day picked (a new one's first,
  /// or the next occurrence picked while editing), else the recurrence's
  /// start. [followRule] ignores a picked next day.
  RecurrenceRule _rule({bool followRule = false}) {
    final before = _recurrence;
    final picked = followRule ? null : _pickedNext;
    final start = before == null ? _date : (picked ?? before.startDate);
    final unbounded = RecurrenceRule(
      frequency: _frequency,
      interval: _intervalValue,
      start: start,
    );
    return RecurrenceRule(
      frequency: _frequency,
      interval: _intervalValue,
      start: start,
      end: switch (_end) {
        RepeatEnd.never => null,
        RepeatEnd.onDay => _endDate,
        RepeatEnd.afterCount => switch (_countValue) {
          final n? => unbounded.endAfter(n),
          null => null,
        },
      },
    );
  }

  /// The first day [rule] may still give: after the last occurrence a
  /// recurrence created (the server never gives a day twice).
  DateTime _ruleFrom(RecurrenceRule rule) {
    final last = _recurrence?.lastDate;
    if (last == null || _pickedNext != null) return rule.start;
    final after = DateTime(last.year, last.month, last.day + 1);
    return after.isAfter(rule.start) ? after : rule.start;
  }

  /// The next occurrence's day the rule gives while editing (none when it
  /// ends before).
  DateTime? _followedNext() {
    final rule = _rule(followRule: true);
    return rule.nextOn(_ruleFrom(rule));
  }

  RecurrenceDraft _recurrenceDraft() => RecurrenceDraft(
    kind: _kind,
    accountId: _accountId!,
    amount: _amount.minor ?? 0,
    startDate: _date,
    frequency: _frequency,
    interval: _intervalValue,
    categoryId: _transfer ? null : _categoryId,
    toAccountId: _transfer ? _toAccountId : null,
    toAmount: _crossCurrency ? _toAmount.minor : null,
    description: _description.text.trim(),
    tags: _tags,
    endDate: _end == RepeatEnd.onDay ? _endDate : null,
    count: _end == RepeatEnd.afterCount ? _countValue : null,
  );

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
    if (_repeat) return await _submitRecurrence();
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

  Future<void> _submitRecurrence() async {
    final before = _recurrence;
    final writes = ref.read(recurrenceWritesProvider);
    final navigator = Navigator.of(context);
    final draft = _recurrenceDraft();
    RecurrenceChanges? changes;
    if (before != null) {
      // A picked day the rule gives anyway re-anchors nothing.
      final picked = _pickedNext;
      final followed = _followedNext();
      changes = RecurrenceChanges.between(
        before: before,
        after: draft,
        startDate: picked == null || _sameOptionalDay(picked, followed)
            ? null
            : picked,
      );
      if (changes.isEmpty) {
        navigator.pop();
        return;
      }
    }
    setState(() => _saving = true);
    try {
      if (before == null) {
        await writes.create(draft);
      } else {
        await writes.update(before.id, changes!);
      }
      if (mounted) setState(() => _saving = false);
      navigator.pop(
        before == null
            ? TransactionFormResult.recurrenceCreated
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

  /// The server's word on the day: a recurrence's next day not after the
  /// last one created says which day that was.
  String? _dayError() {
    final last = _recurrence?.lastDate;
    final refused =
        _problem?.errors.any(
          (e) => e.field == 'startDate' && e.knownCode == FieldCode.outOfRange,
        ) ??
        false;
    if (last != null && refused) {
      return context.l10n.transactionFormAfterLast(
        DisplayFormat.of(context).day(last),
      );
    }
    return _fieldError('date') ?? _fieldError('startDate');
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
    'startDate',
    'frequency',
    'interval',
    'endDate',
    'count',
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
    final recurrence = _recurrence;
    final alert = _alert(l10n);
    const gap = SizedBox(height: MonthraSpacing.x4);

    final loaded = ref.watch(accountsProvider).value;
    final accounts = loaded ?? const <Account>[];
    final heldId = before?.accountId ?? recurrence?.accountId;
    final heldToId = before?.toAccountId ?? recurrence?.toAccountId;
    final open = [
      for (final a in accounts)
        if (!a.archived || a.id == heldId) a,
    ];
    final toOpen = [
      for (final a in accounts)
        if ((!a.archived || a.id == heldToId) && a.id != _accountId) a,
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
    final invoice = _repeat ? null : _shownInvoice(account);
    final toInvoice = _repeat ? null : _shownToInvoice(to);
    final split = _kind == TransactionKind.expense && !_editing && !_repeat;
    final today = _today;
    final rule = _rule();
    final ruleFrom = _ruleFrom(rule);
    // Editing: the next day the rule gives, unless one was picked; an
    // ended recurrence has none (its end brings it back).
    final showsDay = recurrence == null || recurrence.active;
    final day = recurrence == null
        ? _date
        : _pickedNext ??
              _followedNext() ??
              recurrence.nextDate ??
              recurrence.startDate;
    final occurrenceOf = before?.recurrence?.id;
    final knownRecurrence =
        occurrenceOf != null &&
        (ref
                .watch(recurrencesProvider)
                .value
                ?.any((r) => r.id == occurrenceOf) ??
            false);
    final plan = split && _installments >= 2
        ? InstallmentPlan.split(_amount.minor ?? 0, _installments, _date)
        : null;

    final installment = before?.installment;
    final Widget? banner = switch (before) {
      null when recurrence != null => FormAlert(
        icon: LucideIcons.repeat300,
        message: recurrence.active
            ? l10n.transactionFormRecurrenceHint
            : l10n.transactionFormRecurrenceEnded,
      ),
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
        action: knownRecurrence
            ? MonthraTapTarget(
                child: ShadButton.link(
                  onPressed: _goTo(AppRoutes.recurrence(occurrenceOf)),
                  child: ButtonLabel(l10n.transactionFormSeeRecurrence),
                ),
              )
            : null,
      ),
      _ => null,
    };

    if (loaded != null && open.isEmpty && !_editing) {
      return _NoAccounts(onCreate: _goTo(AppRoutes.accounts));
    }

    return MonthraFormSheet(
      title: recurrence != null
          ? l10n.transactionFormEditRecurrence
          : _editing
          ? l10n.transactionFormEditTitle
          : _repeat
          ? l10n.recurrencesNew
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
        if (before != null)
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
              _editing
                  ? l10n.transactionFormSave
                  : _repeat
                  ? l10n.transactionFormCreateRecurrence
                  : l10n.transactionFormCreate,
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
            if (showsDay) ...[
              gap,
              DateField(
                // Editing a recurrence, the day follows the rule's fields.
                key: recurrence == null ? null : ValueKey(('next', day)),
                id: 'date',
                label: recurrence != null
                    ? l10n.transactionFormNextOccurrence
                    : _repeat
                    ? l10n.transactionFormStartsOn
                    : l10n.transactionFormDate,
                value: day,
                enabled: !_imported,
                serverError: _dayError(),
                validator: (picked) => switch (recurrence?.lastDate) {
                  final last? when picked != null && !picked.isAfter(last) =>
                    l10n.transactionFormAfterLast(
                      DisplayFormat.of(context).day(last),
                    ),
                  _ => null,
                },
                onChanged: (picked) => setState(() {
                  if (recurrence != null) {
                    _pickedNext = picked;
                    return;
                  }
                  _date = picked;
                  _invoice = null;
                  if (!_toInvoiceFromPreset) _toInvoice = null;
                }),
              ),
            ],
            if (!_editing) ...[
              gap,
              ShadSwitch(
                value: _repeat,
                onChanged: (on) => setState(() {
                  _repeat = on;
                  _installments = 1;
                }),
                label: Text(l10n.transactionFormRepeat),
                sublabel: Text(l10n.transactionFormRepeatHint),
              ),
            ],
            if (_repeat) ...[
              gap,
              RepeatFields(
                frequency: _frequency,
                onFrequency: (f) => setState(() => _frequency = f),
                interval: _interval,
                end: _end,
                onEnd: (end) => setState(() {
                  _end = end;
                  if (end == RepeatEnd.onDay) {
                    _endDate ??= YearMonth.of(rule.start)
                        .addMonths(12)
                        .day(rule.start.day);
                  }
                }),
                endDate: _endDate,
                onEndDate: (end) => setState(() => _endDate = end),
                count: _count,
                allowCount: recurrence == null,
                start: rule.start,
                rule: rule,
                from: ruleFrom,
                today: today,
                onChanged: _changed,
                serverError: _fieldError,
              ),
            ],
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
