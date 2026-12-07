import 'package:flutter/foundation.dart' show immutable;
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:monthra/features/investments/domain/movement_shape.dart';

/// A new investment (`InvestmentCreate`). Its [mode] and [currency] never
/// change afterwards.
@immutable
final class InvestmentDraft {
  const new({
    required this.name,
    required this.type,
    required this.mode,
    required this.currency,
    this.ticker,
    this.accountId,
  });

  final String name;
  final InvestmentType type;
  final InvestmentMode mode;
  final Currency currency;

  /// Null or empty for none.
  final String? ticker;

  /// Null for no account.
  final String? accountId;

  Map<String, Object?> toJson() => {
    'name': name,
    'type': type.wire,
    'mode': mode.name,
    'currency': currency.code,
    if (ticker case final t? when t.isNotEmpty) 'ticker': t,
    'accountId': ?accountId,
  };

  @override
  String toString() => 'InvestmentDraft(${type.wire}, ${currency.code})';
}

/// A change to an investment (`InvestmentPatch`): only what changed goes
/// out. An empty [ticker] clears it, an empty [accountId] unlinks the
/// account. The mode and the currency are not fields (the server answers
/// `400` to them).
@immutable
final class InvestmentChanges {
  const new({this.name, this.type, this.ticker, this.accountId});

  /// What the form's values change on [before].
  factory between({
    required Investment before,
    required String name,
    required InvestmentType type,
    required String ticker,
    required String? accountId,
  }) => InvestmentChanges(
    name: name == before.name ? null : name,
    type: type == before.type ? null : type,
    ticker: ticker == (before.ticker ?? '') ? null : ticker,
    accountId: accountId == before.accountId ? null : (accountId ?? ''),
  );

  final String? name;
  final InvestmentType? type;
  final String? ticker;
  final String? accountId;

  bool get isEmpty =>
      name == null && type == null && ticker == null && accountId == null;

  Map<String, Object?> toJson() => {
    'name': ?name,
    if (type case final t?) 'type': t.wire,
    'ticker': ?ticker,
    'accountId': ?accountId,
  };

  @override
  String toString() => 'InvestmentChanges(${toJson().keys.join(', ')})';
}

/// What a movement form holds, whatever the type: [fields] keeps only
/// those [movementShape] gives the type in the investment's mode.
@immutable
final class MovementValues {
  const new({
    required this.date,
    this.quantity,
    this.price,
    this.amount,
    this.fees,
    this.categoryId,
  });

  /// [movement]'s values, to compare a form's against.
  factory of(Movement movement) => MovementValues(
    date: movement.date,
    quantity: movement.quantityValue,
    price: movement.priceValue,
    amount: movement.amount,
    fees: movement.fees,
    categoryId: movement.categoryId,
  );

  final DateTime date;
  final FixedDecimal? quantity;
  final FixedDecimal? price;
  final int? amount;
  final int? fees;
  final String? categoryId;

  Object? _field(MovementField field) => switch (field) {
    MovementField.quantity => quantity?.toWire(),
    MovementField.price => price?.toWire(),
    MovementField.amount => amount,
    MovementField.fees => fees,
    MovementField.categoryId => categoryId,
  };

  /// The fields of [shape] that hold something; fees only above zero.
  Map<String, Object?> fields(Set<MovementField> shape) => {
    for (final field in shape)
      if (_field(field) case final value?
          when !(field == MovementField.fees && value == 0))
        field.name: value,
  };
}

/// A new movement (`MovementCreate`).
@immutable
final class MovementDraft {
  const new({required this.type, required this.mode, required this.values});

  final MovementType type;
  final InvestmentMode mode;
  final MovementValues values;

  Map<String, Object?> toJson() => {
    'type': type.name,
    'date': civilDate(values.date),
    ...values.fields(movementShape(type, mode)),
  };

  @override
  String toString() => 'MovementDraft(${type.name})';
}

/// A change to a movement (`MovementPatch`): the fields of its shape that
/// changed. The type never changes (`400`).
@immutable
final class MovementChanges {
  const new(this._json);

  /// What [after] changes on [before], within [before]'s shape. Fees
  /// cleared to zero go out as `0` (they were set).
  factory between({
    required Movement before,
    required InvestmentMode mode,
    required MovementValues after,
  }) {
    final shape = movementShape(before.type, mode);
    final was = MovementValues.of(before);
    return MovementChanges({
      if (civilDate(after.date) != civilDate(before.date))
        'date': civilDate(after.date),
      for (final field in shape)
        if (after._field(field) case final value?
            when value != was._field(field) &&
                !(field == MovementField.fees &&
                    value == 0 &&
                    was.fees == null))
          field.name: value,
    });
  }

  final Map<String, Object?> _json;

  bool get isEmpty => _json.isEmpty;

  Map<String, Object?> toJson() => _json;

  @override
  String toString() => 'MovementChanges(${_json.keys.join(', ')})';
}
