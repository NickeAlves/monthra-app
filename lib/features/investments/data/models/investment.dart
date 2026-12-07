import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/core/json/converters.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';

part 'investment.freezed.dart';
part 'investment.g.dart';

/// What an investment is (server `domain.InvestmentType`).
@JsonEnum(fieldRename: FieldRename.snake)
enum InvestmentType {
  fixedIncome,
  stock,
  realEstateFund,
  etf,
  crypto,
  fund,
  pension,
  other,

  /// A type this build does not know yet.
  unknown;

  /// The types an investment can be created with, in the form's order.
  static const List<InvestmentType> creatable = [
    fixedIncome,
    stock,
    realEstateFund,
    etf,
    crypto,
    fund,
    pension,
    other,
  ];

  /// The API's name (`fixed_income`).
  String get wire => switch (this) {
    fixedIncome => 'fixed_income',
    realEstateFund => 'real_estate_fund',
    _ => name,
  };

  /// How it is tracked when the form does not say (server
  /// `DefaultModeFor`): units for what trades on an exchange, value for
  /// the rest.
  InvestmentMode get defaultMode => switch (this) {
    stock || realEstateFund || etf || crypto => InvestmentMode.units,
    _ => InvestmentMode.value,
  };
}

/// How an investment is tracked (server `domain.InvestmentMode`): [units]
/// counts quantities at a unit price, [value] follows the amount alone
/// (a CDB, a pension plan). Fixed at creation.
enum InvestmentMode {
  units,
  value,

  /// A mode this build does not know yet.
  unknown,
}

/// What a movement records (server `domain.MovementType`), in the order
/// the server applies a day's movements.
enum MovementType {
  buy,
  sell,

  /// A payout (dividends, interest): income of its month, in a category.
  income,
  fee,

  /// A quote (units) or the statement's value (value): the day's close.
  valuation,

  /// A type this build does not know yet.
  unknown;

  static const List<MovementType> creatable = [
    buy,
    sell,
    income,
    fee,
    valuation,
  ];
}

/// Where an investment comes from.
@JsonEnum(fieldRename: FieldRename.snake)
enum InvestmentSource {
  manual,
  openFinance,

  /// A source this build does not know yet.
  unknown,
}

/// An investment's position, rebuilt by the server from its movements on
/// every read (`Position`). Money in minor units of the investment's
/// currency; quantities and prices as decimal strings.
@freezed
abstract class Position with _$Position {
  const factory({
    /// What it is worth now.
    required int value,

    /// The cost of what is still held.
    required int invested,

    /// Everything put in (buys with their fees): the base of [returnBps].
    required int contributed,
    required int unrealizedGain,
    required int realizedGain,
    required int income,
    required int fees,

    /// Unrealized + realized + income - fees.
    required int totalReturn,

    /// Units held (units mode; `"0"` once all is sold); null in value
    /// mode.
    String? quantity,

    /// The cost of a unit held (units mode, while some are held).
    String? averagePrice,

    /// The last quote (units mode), kept after all is sold.
    String? price,

    /// The day of the last quote or valuation (both modes).
    @CivilDateConverter() DateTime? valuedOn,

    /// [totalReturn] over [contributed] in basis points (1234 = 12.34%);
    /// null with nothing contributed.
    int? returnBps,
  }) = _Position;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$PositionFromJson(json);

  FixedDecimal? get quantityValue => FixedDecimal.tryParse(quantity);

  FixedDecimal? get averagePriceValue => FixedDecimal.tryParse(averagePrice);

  FixedDecimal? get priceValue => FixedDecimal.tryParse(price);

  /// Everything sold: a units position at zero.
  bool get isClosed => quantityValue?.isZero ?? false;
}

/// One investment of the portfolio (`Investment`).
@freezed
abstract class Investment with _$Investment {
  const factory({
    required String id,
    required String name,
    @JsonKey(unknownEnumValue: InvestmentType.unknown)
    required InvestmentType type,
    @JsonKey(unknownEnumValue: InvestmentMode.unknown)
    required InvestmentMode mode,
    @CurrencyConverter() required Currency currency,
    required DateTime createdAt,
    required DateTime updatedAt,
    required Position position,
    String? ticker,

    /// The account it is grouped under (never a card); movements never
    /// touch its balance.
    String? accountId,
    @JsonKey(unknownEnumValue: InvestmentSource.unknown)
    @Default(InvestmentSource.manual)
    InvestmentSource source,
  }) = _Investment;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$InvestmentFromJson(json);

  bool get isUnits => mode == InvestmentMode.units;
}

/// One type's share of a currency's portfolio.
@freezed
abstract class TypeValue with _$TypeValue {
  const factory({
    @JsonKey(unknownEnumValue: InvestmentType.unknown)
    required InvestmentType type,
    required int value,
  }) = _TypeValue;

  factory fromJson(Map<String, Object?> json) => _$TypeValueFromJson(json);
}

/// One currency's investments added up (`InvestmentTotal`): never
/// converted. [byType] by value, highest first.
@freezed
abstract class InvestmentTotal with _$InvestmentTotal {
  const factory({
    @CurrencyConverter() required Currency currency,
    required int value,
    required int invested,
    required int contributed,
    required int unrealizedGain,
    required int realizedGain,
    required int income,
    required int fees,
    required int totalReturn,
    int? returnBps,
    @Default(<TypeValue>[]) List<TypeValue> byType,
  }) = _InvestmentTotal;

  factory fromJson(Map<String, Object?> json) =>
      _$InvestmentTotalFromJson(json);
}

/// The whole portfolio (`GET /investments`): [investments] oldest first,
/// [totals] by currency (alphabetical).
@freezed
abstract class Portfolio with _$Portfolio {
  const factory({
    required List<Investment> investments,
    required List<InvestmentTotal> totals,
  }) = _Portfolio;

  factory fromJson(Map<String, Object?> json) => _$PortfolioFromJson(json);

  /// Nothing yet, before anyone signs in.
  static const Portfolio empty = Portfolio(investments: [], totals: []);
}

/// One movement of an investment (`Movement`): the fields its type and
/// the investment's mode take (`movementShape`), the others null.
@freezed
abstract class Movement with _$Movement {
  const factory({
    required String id,
    required String investmentId,
    @JsonKey(unknownEnumValue: MovementType.unknown) required MovementType type,
    @CivilDateConverter() required DateTime date,
    String? quantity,
    String? price,
    int? amount,
    int? fees,
    String? categoryId,
  }) = _Movement;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$MovementFromJson(json);

  FixedDecimal? get quantityValue => FixedDecimal.tryParse(quantity);

  FixedDecimal? get priceValue => FixedDecimal.tryParse(price);
}

/// A page of an investment's movements, newest first.
typedef MovementPage = ({List<Movement> items, String? nextCursor});

/// Bounds of the investment fields (server `internal/domain/investment.go`).
abstract final class InvestmentLimits {
  static const int maxName = 100;
  static const int maxTicker = 20;
  static const int maxInvestments = 200;

  /// The ticker's shape once trimmed and upper-cased.
  static final RegExp ticker = RegExp(r'^[A-Z0-9][A-Z0-9.\-]*$');
}
