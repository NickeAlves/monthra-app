import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/date_field.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/forms/money_field.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/core/forms/validators.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/presentation/widgets/category_choices.dart';
import 'package:monthra/features/investments/application/investments_providers.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:monthra/features/investments/domain/movement_shape.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/features/investments/presentation/widgets/decimal_field.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How the movement form closed with a write. Null when it was closed
/// without one.
sealed class MovementFormOutcome {
  const new();
}

final class MovementSaved extends MovementFormOutcome {
  const new(this.movement);

  final Movement movement;
}

final class MovementDeleted extends MovementFormOutcome {
  const new();
}

/// The movement (or its investment) was deleted elsewhere.
final class MovementGone extends MovementFormOutcome {
  const new();
}

/// Opens the movement form of [investment]: a new movement ([type]
/// picked first, "Update quote" opens it on a valuation), or [movement]'s
/// fields and its deletion. Shows a toast and answers what was written.
Future<MovementFormOutcome?> showMovementForm(
  BuildContext context, {
  required Investment investment,
  Movement? movement,
  MovementType type = MovementType.buy,
}) async {
  final l10n = context.l10n;
  final outcome = await showMonthraFormSheet<MovementFormOutcome>(
    context,
    barrierLabel: l10n.appClose,
    builder: (_) => MovementForm(
      investment: investment,
      movement: movement,
      type: movement?.type ?? type,
    ),
  );
  if (outcome != null && context.mounted) {
    showMonthraToast(
      context,
      title: switch (outcome) {
        MovementDeleted() => l10n.movementDeletedToast,
        MovementGone() => l10n.movementGone,
        MovementSaved() when movement == null => l10n.movementCreatedToast,
        MovementSaved() => l10n.movementSavedToast,
      },
      closeLabel: l10n.appClose,
    );
  }
  return outcome;
}

/// The fields of a movement (`POST/PATCH /investments/{id}/movements`):
/// its type (fixed once recorded), its day (today or before) and the
/// fields the type takes in the investment's mode (`movementShape`). A
/// trade in units is typed as a quantity and a unit price (user decision
/// of 2026-12-07): the form shows the total and sends it as the amount,
/// rounded to the cent as the server does.
class MovementForm extends ConsumerStatefulWidget {
  const new({
    required this.investment,
    required this.type,
    this.movement,
    super.key,
  });

  final Investment investment;
  final MovementType type;

  /// The movement being changed; null for a new one.
  final Movement? movement;

  @override
  ConsumerState<MovementForm> createState() => _MovementFormState();
}

class _MovementFormState extends ConsumerState<MovementForm> {
  final _form = GlobalKey<ShadFormState>();
  late final Movement? _before = widget.movement;
  late MovementType _type = widget.type;
  late DateTime _date = _before?.date ?? _today;
  late final TextEditingController _quantity = TextEditingController(
    text: _decimalText(_before?.quantityValue),
  );
  late final TextEditingController _unitPrice = TextEditingController(
    text: _decimalText(_initialPrice()),
  );
  late final MoneyController _amount = MoneyController(
    minor: _isUnitsTrade ? null : _before?.amount,
  );
  late final MoneyController _fees = MoneyController(
    minor: switch (_before?.fees) {
      final f? when f > 0 => f,
      _ => null,
    },
  );
  late String? _categoryId = _before?.categoryId;

  late final _Snapshot _opened = _snapshot();

  bool _busy = false;
  bool _deleting = false;
  ApiException? _error;

  bool get _editing => _before != null;

  Investment get _investment => widget.investment;

  InvestmentMode get _mode => _investment.mode;

  Set<MovementField> get _shape => movementShape(_type, _mode);

  /// A buy or a sale counted in units: typed as quantity × unit price.
  bool get _isUnitsTrade =>
      _mode == InvestmentMode.units &&
      (_type == MovementType.buy || _type == MovementType.sell);

  DateTime get _today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// [value] in the language's separator (read during the first build,
  /// when the context has its locale).
  String _decimalText(FixedDecimal? value) =>
      value?.toInput(Localizations.localeOf(context)) ?? '';

  FixedDecimal? _initialPrice() {
    final before = _before;
    if (before == null) return null;
    if (before.type == MovementType.valuation) return before.priceValue;
    final quantity = before.quantityValue;
    final amount = before.amount;
    if (quantity == null || amount == null) return null;
    return TradeMath.priceOf(amount, quantity);
  }

  _Snapshot _snapshot() => (
    type: _type,
    date: _date,
    quantity: _quantity.text,
    unitPrice: _unitPrice.text,
    amount: _amount.minor,
    fees: _fees.minor,
    categoryId: _categoryId,
  );

  bool get _dirty => _snapshot() != _opened;

  ApiProblem? get _problem => switch (_error) {
    ApiProblemException(:final problem) => problem,
    _ => null,
  };

  @override
  void dispose() {
    _quantity.dispose();
    _unitPrice.dispose();
    _amount.dispose();
    _fees.dispose();
    super.dispose();
  }

  /// The trade's total from the quantity and the unit price, or null.
  int? get _tradeTotal {
    final q = DecimalField.valueOf(_quantity);
    final p = DecimalField.valueOf(_unitPrice);
    if (q == null || p == null) return null;
    return TradeMath.amountOf(q, p);
  }

  MovementValues? _values() {
    final shape = _shape;
    final int? amount;
    if (_isUnitsTrade) {
      amount = _tradeTotal;
      if (amount == null) return null;
    } else {
      amount = shape.contains(MovementField.amount) ? _amount.minor ?? 0 : null;
    }
    return MovementValues(
      date: _date,
      quantity: shape.contains(MovementField.quantity)
          ? DecimalField.valueOf(_quantity)
          : null,
      price: shape.contains(MovementField.price)
          ? DecimalField.valueOf(_unitPrice)
          : null,
      amount: amount,
      fees: shape.contains(MovementField.fees) ? _fees.minor ?? 0 : null,
      categoryId: shape.contains(MovementField.categoryId) ? _categoryId : null,
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final values = _values();
    if (values == null) return;
    final before = _before;
    final writes = ref.read(investmentWritesProvider);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final Movement saved;
      if (before == null) {
        saved = await writes.createMovement(
          _investment.id,
          MovementDraft(type: _type, mode: _mode, values: values),
        );
      } else {
        final changes = MovementChanges.between(
          before: before,
          mode: _mode,
          after: values,
        );
        saved = changes.isEmpty
            ? before
            : await writes.updateMovement(_investment.id, before.id, changes);
      }
      if (mounted) setState(() => _busy = false);
      navigator.pop(MovementSaved(saved));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _refused(e, writes, navigator);
    }
  }

  void _refused(ApiException e, InvestmentWrites writes, NavigatorState nav) {
    if (e case ApiProblemException(code: ProblemCode.notFound)) {
      writes.refresh();
      nav.pop(const MovementGone());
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
      title: l10n.movementDeleteTitle,
      description: l10n.movementDeleteMessage,
      confirmLabel: l10n.movementDeleteConfirm,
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
      await writes.deleteMovement(_investment.id, before.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = _deleting = false);
      _refused(e, writes, navigator);
      return;
    }
    if (mounted) setState(() => _busy = _deleting = false);
    navigator.pop(const MovementDeleted());
  }

  /// The server's word on [field]; a units trade's `amount` (the total the
  /// form computed) shows under the unit price.
  String? _fieldError(String field) {
    final problem = _problem;
    if (problem == null) return null;
    final l10n = context.l10n;
    final wire = _isUnitsTrade && field == 'price' ? 'amount' : field;
    return switch (problem.codesOf(wire).firstOrNull) {
      null => null,
      'exceeds_position' => _exceedsPosition(l10n),
      _ => l10n.serverFieldError(problem, wire),
    };
  }

  String _exceedsPosition(AppLocalizations l10n) {
    final held = _investment.position.quantityValue;
    return held == null
        ? l10n.movementExceedsPositionUnknown
        : l10n.movementExceedsPosition(
            held.format(Localizations.localeOf(context)),
          );
  }

  static const List<String> _fields = [
    'type',
    'date',
    'quantity',
    'price',
    'amount',
    'fees',
    'categoryId',
  ];

  Widget? _alert(AppLocalizations l10n) {
    final error = _error;
    if (error == null) return null;
    switch (error) {
      case ApiProblemException(code: ProblemCode.exceedsPosition):
        return FormAlert(
          message: l10n.movementDeleteUncovers,
          destructive: true,
          icon: LucideIcons.circleAlert300,
        );
      case ApiProblemException(code: ProblemCode.limitReached):
        return FormAlert(
          message: l10n.movementLimitReached,
          destructive: true,
          icon: LucideIcons.circleAlert300,
        );
      default:
        break;
    }
    final problem = _problem;
    if (problem != null &&
        problem.errors.isNotEmpty &&
        problem.errors.every((e) => _fields.contains(e.field))) {
      return null;
    }
    return FormAlert.error(l10n.apiError(error));
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  String? _required<T>(T? value) =>
      value == null ? context.l10n.fieldError(FieldCode.required) : null;

  String? _positive(FixedDecimal? value) {
    if (value == null) return _required(value);
    if (value.isZero || value.isTooLarge) {
      return context.l10n.fieldError(FieldCode.outOfRange);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final locale = Localizations.localeOf(context);
    final alert = _alert(l10n);
    const gap = SizedBox(height: MonthraSpacing.x4);
    final currency = _investment.currency;
    final shape = _shape;
    final held = _investment.position.quantityValue;
    final total = _isUnitsTrade ? _tradeTotal : null;
    final fees = _fees.minor ?? 0;
    final incomeCategories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (c.kind == CategoryKind.income) c,
    ];
    final title = _editing
        ? l10n.movementFormEditTitle(movementTypeLabel(l10n, _type, _mode))
        : l10n.movementsNew;
    return MonthraFormSheet(
      title: title,
      description: _investment.name,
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
              _editing ? l10n.movementFormSave : l10n.movementFormCreate,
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
            if (!_editing) ...[
              SelectField(
                id: 'type',
                label: l10n.movementFormType,
                choices: [
                  for (final type in MovementType.creatable)
                    (
                      id: type.name,
                      child: SelectChoiceRow(
                        icon: movementTypeIcon(type),
                        text: movementTypeLabel(l10n, type, _mode),
                      ),
                    ),
                ],
                value: _type.name,
                onChanged: (id) => setState(() {
                  _type =
                      MovementType.creatable
                          .where((t) => t.name == id)
                          .firstOrNull ??
                      _type;
                  _error = null;
                }),
              ),
              const SizedBox(height: MonthraSpacing.x1),
              _Hint(_typeHint(l10n)),
              gap,
            ],
            DateField(
              id: 'date',
              label: l10n.movementFormDate,
              value: _date,
              validator: (day) => day != null && day.isAfter(_today)
                  ? l10n.movementFormDateFuture
                  : null,
              serverError: _fieldError('date'),
              onChanged: (day) => setState(() {
                _date = day;
                _clearError();
              }),
            ),
            gap,
            if (shape.contains(MovementField.quantity)) ...[
              DecimalField(
                id: 'quantity',
                controller: _quantity,
                label: l10n.movementFormQuantity,
                placeholder: '0',
                description: _type == MovementType.sell && held != null
                    ? l10n.movementFormHeld(held.format(locale))
                    : null,
                validator: _positive,
                serverError: _fieldError('quantity'),
                onChanged: (_) => setState(_clearError),
              ),
              gap,
            ],
            if (_isUnitsTrade || shape.contains(MovementField.price)) ...[
              DecimalField(
                id: 'price',
                controller: _unitPrice,
                label: _isUnitsTrade
                    ? l10n.movementFormUnitPrice(currency.code)
                    : l10n.movementFormQuote(currency.code),
                placeholder: '0',
                validator: (value) {
                  if (value == null) return _required(value);
                  if (value.isTooLarge) {
                    return l10n.fieldError(FieldCode.outOfRange);
                  }
                  if (_isUnitsTrade && value.isZero) {
                    return l10n.fieldError(FieldCode.outOfRange);
                  }
                  if (_isUnitsTrade && _tradeTotal == null) {
                    return l10n.fieldError(FieldCode.outOfRange);
                  }
                  return null;
                },
                serverError: _fieldError('price'),
                onChanged: (_) => setState(_clearError),
              ),
              gap,
            ],
            if (!_isUnitsTrade && shape.contains(MovementField.amount)) ...[
              MoneyField(
                id: 'amount',
                controller: _amount,
                currency: currency,
                label: _amountLabel(l10n),
                description: _type == MovementType.valuation
                    ? l10n.movementFormValueHint
                    : null,
                validator: (minor) {
                  if (minor == null) {
                    return l10n.fieldError(FieldCode.required);
                  }
                  if (minor == 0 && _type != MovementType.valuation) {
                    return l10n.fieldError(FieldCode.required);
                  }
                  return null;
                },
                serverError: _fieldError('amount'),
                onChanged: (_) => setState(_clearError),
              ),
              gap,
            ],
            if (shape.contains(MovementField.fees)) ...[
              MoneyField(
                id: 'fees',
                controller: _fees,
                currency: currency,
                label: l10n.movementFormFees,
                description: l10n.movementFormFeesHint,
                serverError: _fieldError('fees'),
                onChanged: (_) => setState(_clearError),
              ),
              gap,
            ],
            if (_isUnitsTrade)
              _TotalLine(
                text: total == null
                    ? l10n.movementFormTotalPending
                    : fees > 0
                    ? l10n.movementFormTotalWithFees(
                        format.money(total, currency),
                        format.money(
                          _type == MovementType.sell
                              ? total - fees
                              : total + fees,
                          currency,
                        ),
                      )
                    : l10n.movementFormTotal(format.money(total, currency)),
              ),
            if (shape.contains(MovementField.categoryId)) ...[
              SelectField(
                id: 'categoryId',
                label: l10n.movementFormCategory,
                description: l10n.movementFormCategoryHint,
                placeholder: Text(l10n.movementFormCategoryPlaceholder),
                choices: categoryChoices(incomeCategories),
                value: _categoryId,
                validator: _required,
                serverError: _fieldError('categoryId'),
                onChanged: (id) => setState(() {
                  _categoryId = id;
                  _clearError();
                }),
              ),
            ],
            if (_editing) ...[
              const SizedBox(height: MonthraSpacing.x6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MonthraTapTarget(
                  child: ShadButton.destructive(
                    enabled: !_busy,
                    onPressed: () => unawaited(_delete()),
                    leading: ButtonIcon(LucideIcons.trash2300, busy: _deleting),
                    child: ButtonLabel(l10n.movementFormDelete),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _amountLabel(AppLocalizations l10n) => switch (_type) {
    MovementType.buy => l10n.movementFormAmountBuy,
    MovementType.sell => l10n.movementFormAmountSell,
    MovementType.income => l10n.movementFormAmountIncome,
    MovementType.fee => l10n.movementFormAmountFee,
    MovementType.valuation => l10n.movementFormAmountValuation,
    MovementType.unknown => l10n.movementFormAmountBuy,
  };

  String _typeHint(AppLocalizations l10n) => switch (_type) {
    MovementType.buy => l10n.movementHintBuy,
    MovementType.sell => l10n.movementHintSell,
    MovementType.income => l10n.movementHintIncome,
    MovementType.fee => l10n.movementHintFee,
    MovementType.valuation when _mode == InvestmentMode.units =>
      l10n.movementHintQuote,
    MovementType.valuation => l10n.movementHintValuation,
    MovementType.unknown => '',
  };
}

typedef _Snapshot = ({
  MovementType type,
  DateTime date,
  String quantity,
  String unitPrice,
  int? amount,
  int? fees,
  String? categoryId,
});

/// The trade's total as typed, in a live region so a screen reader hears
/// it change.
class _TotalLine extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MonthraSpacing.x4),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.foreground,
            fontFeatures: const [FontFeature.tabularFigures()],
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
