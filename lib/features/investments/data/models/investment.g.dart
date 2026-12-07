// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'investment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Position _$PositionFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_Position',
  json,
  ($checkedConvert) {
    final val = _Position(
      value: $checkedConvert('value', (v) => (v as num).toInt()),
      invested: $checkedConvert('invested', (v) => (v as num).toInt()),
      contributed: $checkedConvert('contributed', (v) => (v as num).toInt()),
      unrealizedGain: $checkedConvert(
        'unrealizedGain',
        (v) => (v as num).toInt(),
      ),
      realizedGain: $checkedConvert('realizedGain', (v) => (v as num).toInt()),
      income: $checkedConvert('income', (v) => (v as num).toInt()),
      fees: $checkedConvert('fees', (v) => (v as num).toInt()),
      totalReturn: $checkedConvert('totalReturn', (v) => (v as num).toInt()),
      quantity: $checkedConvert('quantity', (v) => v as String?),
      averagePrice: $checkedConvert('averagePrice', (v) => v as String?),
      price: $checkedConvert('price', (v) => v as String?),
      valuedOn: $checkedConvert(
        'valuedOn',
        (v) => _$JsonConverterFromJson<String, DateTime>(
          v,
          const CivilDateConverter().fromJson,
        ),
      ),
      returnBps: $checkedConvert('returnBps', (v) => (v as num?)?.toInt()),
    );
    return val;
  },
);

Map<String, dynamic> _$PositionToJson(_Position instance) => <String, dynamic>{
  'value': instance.value,
  'invested': instance.invested,
  'contributed': instance.contributed,
  'unrealizedGain': instance.unrealizedGain,
  'realizedGain': instance.realizedGain,
  'income': instance.income,
  'fees': instance.fees,
  'totalReturn': instance.totalReturn,
  'quantity': instance.quantity,
  'averagePrice': instance.averagePrice,
  'price': instance.price,
  'valuedOn': _$JsonConverterToJson<String, DateTime>(
    instance.valuedOn,
    const CivilDateConverter().toJson,
  ),
  'returnBps': instance.returnBps,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

_Investment _$InvestmentFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_Investment', json, ($checkedConvert) {
  final val = _Investment(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$InvestmentTypeEnumMap,
        v,
        unknownValue: InvestmentType.unknown,
      ),
    ),
    mode: $checkedConvert(
      'mode',
      (v) => $enumDecode(
        _$InvestmentModeEnumMap,
        v,
        unknownValue: InvestmentMode.unknown,
      ),
    ),
    currency: $checkedConvert(
      'currency',
      (v) => const CurrencyConverter().fromJson(v as String),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
    position: $checkedConvert(
      'position',
      (v) => Position.fromJson(v as Map<String, dynamic>),
    ),
    ticker: $checkedConvert('ticker', (v) => v as String?),
    accountId: $checkedConvert('accountId', (v) => v as String?),
    source: $checkedConvert(
      'source',
      (v) =>
          $enumDecodeNullable(
            _$InvestmentSourceEnumMap,
            v,
            unknownValue: InvestmentSource.unknown,
          ) ??
          InvestmentSource.manual,
    ),
  );
  return val;
});

Map<String, dynamic> _$InvestmentToJson(_Investment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$InvestmentTypeEnumMap[instance.type]!,
      'mode': _$InvestmentModeEnumMap[instance.mode]!,
      'currency': const CurrencyConverter().toJson(instance.currency),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'position': instance.position.toJson(),
      'ticker': instance.ticker,
      'accountId': instance.accountId,
      'source': _$InvestmentSourceEnumMap[instance.source]!,
    };

const _$InvestmentTypeEnumMap = {
  InvestmentType.fixedIncome: 'fixed_income',
  InvestmentType.stock: 'stock',
  InvestmentType.realEstateFund: 'real_estate_fund',
  InvestmentType.etf: 'etf',
  InvestmentType.crypto: 'crypto',
  InvestmentType.fund: 'fund',
  InvestmentType.pension: 'pension',
  InvestmentType.other: 'other',
  InvestmentType.unknown: 'unknown',
};

const _$InvestmentModeEnumMap = {
  InvestmentMode.units: 'units',
  InvestmentMode.value: 'value',
  InvestmentMode.unknown: 'unknown',
};

const _$InvestmentSourceEnumMap = {
  InvestmentSource.manual: 'manual',
  InvestmentSource.openFinance: 'open_finance',
  InvestmentSource.unknown: 'unknown',
};

_TypeValue _$TypeValueFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_TypeValue', json, ($checkedConvert) {
      final val = _TypeValue(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$InvestmentTypeEnumMap,
            v,
            unknownValue: InvestmentType.unknown,
          ),
        ),
        value: $checkedConvert('value', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$TypeValueToJson(_TypeValue instance) =>
    <String, dynamic>{
      'type': _$InvestmentTypeEnumMap[instance.type]!,
      'value': instance.value,
    };

_InvestmentTotal _$InvestmentTotalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_InvestmentTotal', json, ($checkedConvert) {
      final val = _InvestmentTotal(
        currency: $checkedConvert(
          'currency',
          (v) => const CurrencyConverter().fromJson(v as String),
        ),
        value: $checkedConvert('value', (v) => (v as num).toInt()),
        invested: $checkedConvert('invested', (v) => (v as num).toInt()),
        contributed: $checkedConvert('contributed', (v) => (v as num).toInt()),
        unrealizedGain: $checkedConvert(
          'unrealizedGain',
          (v) => (v as num).toInt(),
        ),
        realizedGain: $checkedConvert(
          'realizedGain',
          (v) => (v as num).toInt(),
        ),
        income: $checkedConvert('income', (v) => (v as num).toInt()),
        fees: $checkedConvert('fees', (v) => (v as num).toInt()),
        totalReturn: $checkedConvert('totalReturn', (v) => (v as num).toInt()),
        returnBps: $checkedConvert('returnBps', (v) => (v as num?)?.toInt()),
        byType: $checkedConvert(
          'byType',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => TypeValue.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              const <TypeValue>[],
        ),
      );
      return val;
    });

Map<String, dynamic> _$InvestmentTotalToJson(_InvestmentTotal instance) =>
    <String, dynamic>{
      'currency': const CurrencyConverter().toJson(instance.currency),
      'value': instance.value,
      'invested': instance.invested,
      'contributed': instance.contributed,
      'unrealizedGain': instance.unrealizedGain,
      'realizedGain': instance.realizedGain,
      'income': instance.income,
      'fees': instance.fees,
      'totalReturn': instance.totalReturn,
      'returnBps': instance.returnBps,
      'byType': instance.byType.map((e) => e.toJson()).toList(),
    };

_Portfolio _$PortfolioFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Portfolio', json, ($checkedConvert) {
      final val = _Portfolio(
        investments: $checkedConvert(
          'investments',
          (v) => (v as List<dynamic>)
              .map((e) => Investment.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        totals: $checkedConvert(
          'totals',
          (v) => (v as List<dynamic>)
              .map((e) => InvestmentTotal.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PortfolioToJson(_Portfolio instance) =>
    <String, dynamic>{
      'investments': instance.investments.map((e) => e.toJson()).toList(),
      'totals': instance.totals.map((e) => e.toJson()).toList(),
    };

_Movement _$MovementFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Movement', json, ($checkedConvert) {
      final val = _Movement(
        id: $checkedConvert('id', (v) => v as String),
        investmentId: $checkedConvert('investmentId', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$MovementTypeEnumMap,
            v,
            unknownValue: MovementType.unknown,
          ),
        ),
        date: $checkedConvert(
          'date',
          (v) => const CivilDateConverter().fromJson(v as String),
        ),
        quantity: $checkedConvert('quantity', (v) => v as String?),
        price: $checkedConvert('price', (v) => v as String?),
        amount: $checkedConvert('amount', (v) => (v as num?)?.toInt()),
        fees: $checkedConvert('fees', (v) => (v as num?)?.toInt()),
        categoryId: $checkedConvert('categoryId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MovementToJson(_Movement instance) => <String, dynamic>{
  'id': instance.id,
  'investmentId': instance.investmentId,
  'type': _$MovementTypeEnumMap[instance.type]!,
  'date': const CivilDateConverter().toJson(instance.date),
  'quantity': instance.quantity,
  'price': instance.price,
  'amount': instance.amount,
  'fees': instance.fees,
  'categoryId': instance.categoryId,
};

const _$MovementTypeEnumMap = {
  MovementType.buy: 'buy',
  MovementType.sell: 'sell',
  MovementType.income: 'income',
  MovementType.fee: 'fee',
  MovementType.valuation: 'valuation',
  MovementType.unknown: 'unknown',
};
