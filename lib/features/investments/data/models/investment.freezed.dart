// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'investment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Position {

/// What it is worth now.
 int get value;/// The cost of what is still held.
 int get invested;/// Everything put in (buys with their fees): the base of [returnBps].
 int get contributed; int get unrealizedGain; int get realizedGain; int get income; int get fees;/// Unrealized + realized + income - fees.
 int get totalReturn;/// Units held (units mode; `"0"` once all is sold); null in value
/// mode.
 String? get quantity;/// The cost of a unit held (units mode, while some are held).
 String? get averagePrice;/// The last quote (units mode), kept after all is sold.
 String? get price;/// The day of the last quote or valuation (both modes).
@CivilDateConverter() DateTime? get valuedOn;/// [totalReturn] over [contributed] in basis points (1234 = 12.34%);
/// null with nothing contributed.
 int? get returnBps;
/// Create a copy of Position
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PositionCopyWith<Position> get copyWith => _$PositionCopyWithImpl<Position>(this as Position, _$identity);

  /// Serializes this Position to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Position;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Position&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.invested, _this.invested) || other.invested == _this.invested)&&(identical(other.contributed, _this.contributed) || other.contributed == _this.contributed)&&(identical(other.unrealizedGain, _this.unrealizedGain) || other.unrealizedGain == _this.unrealizedGain)&&(identical(other.realizedGain, _this.realizedGain) || other.realizedGain == _this.realizedGain)&&(identical(other.income, _this.income) || other.income == _this.income)&&(identical(other.fees, _this.fees) || other.fees == _this.fees)&&(identical(other.totalReturn, _this.totalReturn) || other.totalReturn == _this.totalReturn)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.averagePrice, _this.averagePrice) || other.averagePrice == _this.averagePrice)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.valuedOn, _this.valuedOn) || other.valuedOn == _this.valuedOn)&&(identical(other.returnBps, _this.returnBps) || other.returnBps == _this.returnBps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Position;
  return Object.hash(runtimeType,_this.value,_this.invested,_this.contributed,_this.unrealizedGain,_this.realizedGain,_this.income,_this.fees,_this.totalReturn,_this.quantity,_this.averagePrice,_this.price,_this.valuedOn,_this.returnBps);
}

@override
String toString() {
  final _this = this as Position;
  return 'Position(value: ${_this.value}, invested: ${_this.invested}, contributed: ${_this.contributed}, unrealizedGain: ${_this.unrealizedGain}, realizedGain: ${_this.realizedGain}, income: ${_this.income}, fees: ${_this.fees}, totalReturn: ${_this.totalReturn}, quantity: ${_this.quantity}, averagePrice: ${_this.averagePrice}, price: ${_this.price}, valuedOn: ${_this.valuedOn}, returnBps: ${_this.returnBps})';
}


}

/// @nodoc
abstract mixin class $PositionCopyWith<$Res>  {
  factory $PositionCopyWith(Position value, $Res Function(Position) _then) = _$PositionCopyWithImpl;
@useResult
$Res call({
 int value, int invested, int contributed, int unrealizedGain, int realizedGain, int income, int fees, int totalReturn, String? quantity, String? averagePrice, String? price,@CivilDateConverter() DateTime? valuedOn, int? returnBps
});




}
/// @nodoc
class _$PositionCopyWithImpl<$Res>
    implements $PositionCopyWith<$Res> {
  _$PositionCopyWithImpl(this._self, this._then);

  final Position _self;
  final $Res Function(Position) _then;

/// Create a copy of Position
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? invested = null,Object? contributed = null,Object? unrealizedGain = null,Object? realizedGain = null,Object? income = null,Object? fees = null,Object? totalReturn = null,Object? quantity = freezed,Object? averagePrice = freezed,Object? price = freezed,Object? valuedOn = freezed,Object? returnBps = freezed,}) {
  return _then(Position(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,invested: null == invested ? _self.invested : invested // ignore: cast_nullable_to_non_nullable
as int,contributed: null == contributed ? _self.contributed : contributed // ignore: cast_nullable_to_non_nullable
as int,unrealizedGain: null == unrealizedGain ? _self.unrealizedGain : unrealizedGain // ignore: cast_nullable_to_non_nullable
as int,realizedGain: null == realizedGain ? _self.realizedGain : realizedGain // ignore: cast_nullable_to_non_nullable
as int,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as int,fees: null == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as int,totalReturn: null == totalReturn ? _self.totalReturn : totalReturn // ignore: cast_nullable_to_non_nullable
as int,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,averagePrice: freezed == averagePrice ? _self.averagePrice : averagePrice // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,valuedOn: freezed == valuedOn ? _self.valuedOn : valuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,returnBps: freezed == returnBps ? _self.returnBps : returnBps // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Position].
extension PositionPatterns on Position {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Position value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Position() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Position value)  $default,){
final _that = this;
switch (_that) {
case _Position():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Position value)?  $default,){
final _that = this;
switch (_that) {
case _Position() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int value,  int invested,  int contributed,  int unrealizedGain,  int realizedGain,  int income,  int fees,  int totalReturn,  String? quantity,  String? averagePrice,  String? price, @CivilDateConverter()  DateTime? valuedOn,  int? returnBps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Position() when $default != null:
return $default(_that.value,_that.invested,_that.contributed,_that.unrealizedGain,_that.realizedGain,_that.income,_that.fees,_that.totalReturn,_that.quantity,_that.averagePrice,_that.price,_that.valuedOn,_that.returnBps);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int value,  int invested,  int contributed,  int unrealizedGain,  int realizedGain,  int income,  int fees,  int totalReturn,  String? quantity,  String? averagePrice,  String? price, @CivilDateConverter()  DateTime? valuedOn,  int? returnBps)  $default,) {final _that = this;
switch (_that) {
case _Position():
return $default(_that.value,_that.invested,_that.contributed,_that.unrealizedGain,_that.realizedGain,_that.income,_that.fees,_that.totalReturn,_that.quantity,_that.averagePrice,_that.price,_that.valuedOn,_that.returnBps);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int value,  int invested,  int contributed,  int unrealizedGain,  int realizedGain,  int income,  int fees,  int totalReturn,  String? quantity,  String? averagePrice,  String? price, @CivilDateConverter()  DateTime? valuedOn,  int? returnBps)?  $default,) {final _that = this;
switch (_that) {
case _Position() when $default != null:
return $default(_that.value,_that.invested,_that.contributed,_that.unrealizedGain,_that.realizedGain,_that.income,_that.fees,_that.totalReturn,_that.quantity,_that.averagePrice,_that.price,_that.valuedOn,_that.returnBps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Position extends Position {
  const _Position({required this.value, required this.invested, required this.contributed, required this.unrealizedGain, required this.realizedGain, required this.income, required this.fees, required this.totalReturn, this.quantity, this.averagePrice, this.price, @CivilDateConverter() this.valuedOn, this.returnBps}): super._();
  factory _Position.fromJson(Map<String, dynamic> json) => _$PositionFromJson(json);

/// What it is worth now.
@override final  int value;
/// The cost of what is still held.
@override final  int invested;
/// Everything put in (buys with their fees): the base of [returnBps].
@override final  int contributed;
@override final  int unrealizedGain;
@override final  int realizedGain;
@override final  int income;
@override final  int fees;
/// Unrealized + realized + income - fees.
@override final  int totalReturn;
/// Units held (units mode; `"0"` once all is sold); null in value
/// mode.
@override final  String? quantity;
/// The cost of a unit held (units mode, while some are held).
@override final  String? averagePrice;
/// The last quote (units mode), kept after all is sold.
@override final  String? price;
/// The day of the last quote or valuation (both modes).
@override@CivilDateConverter() final  DateTime? valuedOn;
/// [totalReturn] over [contributed] in basis points (1234 = 12.34%);
/// null with nothing contributed.
@override final  int? returnBps;

/// Create a copy of Position
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PositionCopyWith<_Position> get copyWith => __$PositionCopyWithImpl<_Position>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PositionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Position&&(identical(other.value, value) || other.value == value)&&(identical(other.invested, invested) || other.invested == invested)&&(identical(other.contributed, contributed) || other.contributed == contributed)&&(identical(other.unrealizedGain, unrealizedGain) || other.unrealizedGain == unrealizedGain)&&(identical(other.realizedGain, realizedGain) || other.realizedGain == realizedGain)&&(identical(other.income, income) || other.income == income)&&(identical(other.fees, fees) || other.fees == fees)&&(identical(other.totalReturn, totalReturn) || other.totalReturn == totalReturn)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.averagePrice, averagePrice) || other.averagePrice == averagePrice)&&(identical(other.price, price) || other.price == price)&&(identical(other.valuedOn, valuedOn) || other.valuedOn == valuedOn)&&(identical(other.returnBps, returnBps) || other.returnBps == returnBps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,invested,contributed,unrealizedGain,realizedGain,income,fees,totalReturn,quantity,averagePrice,price,valuedOn,returnBps);
}

@override
String toString() {
    return 'Position(value: $value, invested: $invested, contributed: $contributed, unrealizedGain: $unrealizedGain, realizedGain: $realizedGain, income: $income, fees: $fees, totalReturn: $totalReturn, quantity: $quantity, averagePrice: $averagePrice, price: $price, valuedOn: $valuedOn, returnBps: $returnBps)';
}


}

/// @nodoc
abstract mixin class _$PositionCopyWith<$Res> implements $PositionCopyWith<$Res> {
  factory _$PositionCopyWith(_Position value, $Res Function(_Position) _then) = __$PositionCopyWithImpl;
@override @useResult
$Res call({
 int value, int invested, int contributed, int unrealizedGain, int realizedGain, int income, int fees, int totalReturn, String? quantity, String? averagePrice, String? price,@CivilDateConverter() DateTime? valuedOn, int? returnBps
});




}
/// @nodoc
class __$PositionCopyWithImpl<$Res>
    implements _$PositionCopyWith<$Res> {
  __$PositionCopyWithImpl(this._self, this._then);

  final _Position _self;
  final $Res Function(_Position) _then;

/// Create a copy of Position
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? invested = null,Object? contributed = null,Object? unrealizedGain = null,Object? realizedGain = null,Object? income = null,Object? fees = null,Object? totalReturn = null,Object? quantity = freezed,Object? averagePrice = freezed,Object? price = freezed,Object? valuedOn = freezed,Object? returnBps = freezed,}) {
  return _then(_Position(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,invested: null == invested ? _self.invested : invested // ignore: cast_nullable_to_non_nullable
as int,contributed: null == contributed ? _self.contributed : contributed // ignore: cast_nullable_to_non_nullable
as int,unrealizedGain: null == unrealizedGain ? _self.unrealizedGain : unrealizedGain // ignore: cast_nullable_to_non_nullable
as int,realizedGain: null == realizedGain ? _self.realizedGain : realizedGain // ignore: cast_nullable_to_non_nullable
as int,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as int,fees: null == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as int,totalReturn: null == totalReturn ? _self.totalReturn : totalReturn // ignore: cast_nullable_to_non_nullable
as int,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,averagePrice: freezed == averagePrice ? _self.averagePrice : averagePrice // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,valuedOn: freezed == valuedOn ? _self.valuedOn : valuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,returnBps: freezed == returnBps ? _self.returnBps : returnBps // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$Investment {

 String get id; String get name;@JsonKey(unknownEnumValue: InvestmentType.unknown) InvestmentType get type;@JsonKey(unknownEnumValue: InvestmentMode.unknown) InvestmentMode get mode;@CurrencyConverter() Currency get currency; DateTime get createdAt; DateTime get updatedAt; Position get position; String? get ticker;/// The account it is grouped under (never a card); movements never
/// touch its balance.
 String? get accountId;@JsonKey(unknownEnumValue: InvestmentSource.unknown) InvestmentSource get source;
/// Create a copy of Investment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvestmentCopyWith<Investment> get copyWith => _$InvestmentCopyWithImpl<Investment>(this as Investment, _$identity);

  /// Serializes this Investment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Investment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Investment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.ticker, _this.ticker) || other.ticker == _this.ticker)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Investment;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.mode,_this.currency,_this.createdAt,_this.updatedAt,_this.position,_this.ticker,_this.accountId,_this.source);
}

@override
String toString() {
  final _this = this as Investment;
  return 'Investment(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, mode: ${_this.mode}, currency: ${_this.currency}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, position: ${_this.position}, ticker: ${_this.ticker}, accountId: ${_this.accountId}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $InvestmentCopyWith<$Res>  {
  factory $InvestmentCopyWith(Investment value, $Res Function(Investment) _then) = _$InvestmentCopyWithImpl;
@useResult
$Res call({
 String id, String name,@JsonKey(unknownEnumValue: InvestmentType.unknown) InvestmentType type,@JsonKey(unknownEnumValue: InvestmentMode.unknown) InvestmentMode mode,@CurrencyConverter() Currency currency, DateTime createdAt, DateTime updatedAt, Position position, String? ticker, String? accountId,@JsonKey(unknownEnumValue: InvestmentSource.unknown) InvestmentSource source
});


$PositionCopyWith<$Res> get position;

}
/// @nodoc
class _$InvestmentCopyWithImpl<$Res>
    implements $InvestmentCopyWith<$Res> {
  _$InvestmentCopyWithImpl(this._self, this._then);

  final Investment _self;
  final $Res Function(Investment) _then;

/// Create a copy of Investment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? mode = null,Object? currency = null,Object? createdAt = null,Object? updatedAt = null,Object? position = null,Object? ticker = freezed,Object? accountId = freezed,Object? source = null,}) {
  return _then(Investment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as InvestmentType,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as InvestmentMode,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Position,ticker: freezed == ticker ? _self.ticker : ticker // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as InvestmentSource,
  ));
}
/// Create a copy of Investment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PositionCopyWith<$Res> get position {
  
  return $PositionCopyWith<$Res>(_self.position, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}


/// Adds pattern-matching-related methods to [Investment].
extension InvestmentPatterns on Investment {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Investment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Investment() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Investment value)  $default,){
final _that = this;
switch (_that) {
case _Investment():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Investment value)?  $default,){
final _that = this;
switch (_that) {
case _Investment() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(unknownEnumValue: InvestmentType.unknown)  InvestmentType type, @JsonKey(unknownEnumValue: InvestmentMode.unknown)  InvestmentMode mode, @CurrencyConverter()  Currency currency,  DateTime createdAt,  DateTime updatedAt,  Position position,  String? ticker,  String? accountId, @JsonKey(unknownEnumValue: InvestmentSource.unknown)  InvestmentSource source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Investment() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.mode,_that.currency,_that.createdAt,_that.updatedAt,_that.position,_that.ticker,_that.accountId,_that.source);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(unknownEnumValue: InvestmentType.unknown)  InvestmentType type, @JsonKey(unknownEnumValue: InvestmentMode.unknown)  InvestmentMode mode, @CurrencyConverter()  Currency currency,  DateTime createdAt,  DateTime updatedAt,  Position position,  String? ticker,  String? accountId, @JsonKey(unknownEnumValue: InvestmentSource.unknown)  InvestmentSource source)  $default,) {final _that = this;
switch (_that) {
case _Investment():
return $default(_that.id,_that.name,_that.type,_that.mode,_that.currency,_that.createdAt,_that.updatedAt,_that.position,_that.ticker,_that.accountId,_that.source);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name, @JsonKey(unknownEnumValue: InvestmentType.unknown)  InvestmentType type, @JsonKey(unknownEnumValue: InvestmentMode.unknown)  InvestmentMode mode, @CurrencyConverter()  Currency currency,  DateTime createdAt,  DateTime updatedAt,  Position position,  String? ticker,  String? accountId, @JsonKey(unknownEnumValue: InvestmentSource.unknown)  InvestmentSource source)?  $default,) {final _that = this;
switch (_that) {
case _Investment() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.mode,_that.currency,_that.createdAt,_that.updatedAt,_that.position,_that.ticker,_that.accountId,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Investment extends Investment {
  const _Investment({required this.id, required this.name, @JsonKey(unknownEnumValue: InvestmentType.unknown) required this.type, @JsonKey(unknownEnumValue: InvestmentMode.unknown) required this.mode, @CurrencyConverter() required this.currency, required this.createdAt, required this.updatedAt, required this.position, this.ticker, this.accountId, @JsonKey(unknownEnumValue: InvestmentSource.unknown) this.source = InvestmentSource.manual}): super._();
  factory _Investment.fromJson(Map<String, dynamic> json) => _$InvestmentFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey(unknownEnumValue: InvestmentType.unknown) final  InvestmentType type;
@override@JsonKey(unknownEnumValue: InvestmentMode.unknown) final  InvestmentMode mode;
@override@CurrencyConverter() final  Currency currency;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  Position position;
@override final  String? ticker;
/// The account it is grouped under (never a card); movements never
/// touch its balance.
@override final  String? accountId;
@override@JsonKey(unknownEnumValue: InvestmentSource.unknown) final  InvestmentSource source;

/// Create a copy of Investment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvestmentCopyWith<_Investment> get copyWith => __$InvestmentCopyWithImpl<_Investment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvestmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Investment&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.position, position) || other.position == position)&&(identical(other.ticker, ticker) || other.ticker == ticker)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,mode,currency,createdAt,updatedAt,position,ticker,accountId,source);
}

@override
String toString() {
    return 'Investment(id: $id, name: $name, type: $type, mode: $mode, currency: $currency, createdAt: $createdAt, updatedAt: $updatedAt, position: $position, ticker: $ticker, accountId: $accountId, source: $source)';
}


}

/// @nodoc
abstract mixin class _$InvestmentCopyWith<$Res> implements $InvestmentCopyWith<$Res> {
  factory _$InvestmentCopyWith(_Investment value, $Res Function(_Investment) _then) = __$InvestmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@JsonKey(unknownEnumValue: InvestmentType.unknown) InvestmentType type,@JsonKey(unknownEnumValue: InvestmentMode.unknown) InvestmentMode mode,@CurrencyConverter() Currency currency, DateTime createdAt, DateTime updatedAt, Position position, String? ticker, String? accountId,@JsonKey(unknownEnumValue: InvestmentSource.unknown) InvestmentSource source
});


@override $PositionCopyWith<$Res> get position;

}
/// @nodoc
class __$InvestmentCopyWithImpl<$Res>
    implements _$InvestmentCopyWith<$Res> {
  __$InvestmentCopyWithImpl(this._self, this._then);

  final _Investment _self;
  final $Res Function(_Investment) _then;

/// Create a copy of Investment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? mode = null,Object? currency = null,Object? createdAt = null,Object? updatedAt = null,Object? position = null,Object? ticker = freezed,Object? accountId = freezed,Object? source = null,}) {
  return _then(_Investment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as InvestmentType,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as InvestmentMode,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Position,ticker: freezed == ticker ? _self.ticker : ticker // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as InvestmentSource,
  ));
}

/// Create a copy of Investment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PositionCopyWith<$Res> get position {
  
  return $PositionCopyWith<$Res>(_self.position, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}


/// @nodoc
mixin _$TypeValue {

@JsonKey(unknownEnumValue: InvestmentType.unknown) InvestmentType get type; int get value;
/// Create a copy of TypeValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TypeValueCopyWith<TypeValue> get copyWith => _$TypeValueCopyWithImpl<TypeValue>(this as TypeValue, _$identity);

  /// Serializes this TypeValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TypeValue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TypeValue&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TypeValue;
  return Object.hash(runtimeType,_this.type,_this.value);
}

@override
String toString() {
  final _this = this as TypeValue;
  return 'TypeValue(type: ${_this.type}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $TypeValueCopyWith<$Res>  {
  factory $TypeValueCopyWith(TypeValue value, $Res Function(TypeValue) _then) = _$TypeValueCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: InvestmentType.unknown) InvestmentType type, int value
});




}
/// @nodoc
class _$TypeValueCopyWithImpl<$Res>
    implements $TypeValueCopyWith<$Res> {
  _$TypeValueCopyWithImpl(this._self, this._then);

  final TypeValue _self;
  final $Res Function(TypeValue) _then;

/// Create a copy of TypeValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? value = null,}) {
  return _then(TypeValue(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as InvestmentType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TypeValue].
extension TypeValuePatterns on TypeValue {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TypeValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TypeValue() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TypeValue value)  $default,){
final _that = this;
switch (_that) {
case _TypeValue():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TypeValue value)?  $default,){
final _that = this;
switch (_that) {
case _TypeValue() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: InvestmentType.unknown)  InvestmentType type,  int value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TypeValue() when $default != null:
return $default(_that.type,_that.value);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: InvestmentType.unknown)  InvestmentType type,  int value)  $default,) {final _that = this;
switch (_that) {
case _TypeValue():
return $default(_that.type,_that.value);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: InvestmentType.unknown)  InvestmentType type,  int value)?  $default,) {final _that = this;
switch (_that) {
case _TypeValue() when $default != null:
return $default(_that.type,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TypeValue implements TypeValue {
  const _TypeValue({@JsonKey(unknownEnumValue: InvestmentType.unknown) required this.type, required this.value});
  factory _TypeValue.fromJson(Map<String, dynamic> json) => _$TypeValueFromJson(json);

@override@JsonKey(unknownEnumValue: InvestmentType.unknown) final  InvestmentType type;
@override final  int value;

/// Create a copy of TypeValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TypeValueCopyWith<_TypeValue> get copyWith => __$TypeValueCopyWithImpl<_TypeValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TypeValueToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TypeValue&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,value);
}

@override
String toString() {
    return 'TypeValue(type: $type, value: $value)';
}


}

/// @nodoc
abstract mixin class _$TypeValueCopyWith<$Res> implements $TypeValueCopyWith<$Res> {
  factory _$TypeValueCopyWith(_TypeValue value, $Res Function(_TypeValue) _then) = __$TypeValueCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: InvestmentType.unknown) InvestmentType type, int value
});




}
/// @nodoc
class __$TypeValueCopyWithImpl<$Res>
    implements _$TypeValueCopyWith<$Res> {
  __$TypeValueCopyWithImpl(this._self, this._then);

  final _TypeValue _self;
  final $Res Function(_TypeValue) _then;

/// Create a copy of TypeValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? value = null,}) {
  return _then(_TypeValue(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as InvestmentType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$InvestmentTotal {

@CurrencyConverter() Currency get currency; int get value; int get invested; int get contributed; int get unrealizedGain; int get realizedGain; int get income; int get fees; int get totalReturn; int? get returnBps; List<TypeValue> get byType;
/// Create a copy of InvestmentTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvestmentTotalCopyWith<InvestmentTotal> get copyWith => _$InvestmentTotalCopyWithImpl<InvestmentTotal>(this as InvestmentTotal, _$identity);

  /// Serializes this InvestmentTotal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvestmentTotal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvestmentTotal&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.invested, _this.invested) || other.invested == _this.invested)&&(identical(other.contributed, _this.contributed) || other.contributed == _this.contributed)&&(identical(other.unrealizedGain, _this.unrealizedGain) || other.unrealizedGain == _this.unrealizedGain)&&(identical(other.realizedGain, _this.realizedGain) || other.realizedGain == _this.realizedGain)&&(identical(other.income, _this.income) || other.income == _this.income)&&(identical(other.fees, _this.fees) || other.fees == _this.fees)&&(identical(other.totalReturn, _this.totalReturn) || other.totalReturn == _this.totalReturn)&&(identical(other.returnBps, _this.returnBps) || other.returnBps == _this.returnBps)&&const DeepCollectionEquality().equals(other.byType, _this.byType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvestmentTotal;
  return Object.hash(runtimeType,_this.currency,_this.value,_this.invested,_this.contributed,_this.unrealizedGain,_this.realizedGain,_this.income,_this.fees,_this.totalReturn,_this.returnBps,const DeepCollectionEquality().hash(_this.byType));
}

@override
String toString() {
  final _this = this as InvestmentTotal;
  return 'InvestmentTotal(currency: ${_this.currency}, value: ${_this.value}, invested: ${_this.invested}, contributed: ${_this.contributed}, unrealizedGain: ${_this.unrealizedGain}, realizedGain: ${_this.realizedGain}, income: ${_this.income}, fees: ${_this.fees}, totalReturn: ${_this.totalReturn}, returnBps: ${_this.returnBps}, byType: ${_this.byType})';
}


}

/// @nodoc
abstract mixin class $InvestmentTotalCopyWith<$Res>  {
  factory $InvestmentTotalCopyWith(InvestmentTotal value, $Res Function(InvestmentTotal) _then) = _$InvestmentTotalCopyWithImpl;
@useResult
$Res call({
@CurrencyConverter() Currency currency, int value, int invested, int contributed, int unrealizedGain, int realizedGain, int income, int fees, int totalReturn, int? returnBps, List<TypeValue> byType
});




}
/// @nodoc
class _$InvestmentTotalCopyWithImpl<$Res>
    implements $InvestmentTotalCopyWith<$Res> {
  _$InvestmentTotalCopyWithImpl(this._self, this._then);

  final InvestmentTotal _self;
  final $Res Function(InvestmentTotal) _then;

/// Create a copy of InvestmentTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? value = null,Object? invested = null,Object? contributed = null,Object? unrealizedGain = null,Object? realizedGain = null,Object? income = null,Object? fees = null,Object? totalReturn = null,Object? returnBps = freezed,Object? byType = null,}) {
  return _then(InvestmentTotal(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,invested: null == invested ? _self.invested : invested // ignore: cast_nullable_to_non_nullable
as int,contributed: null == contributed ? _self.contributed : contributed // ignore: cast_nullable_to_non_nullable
as int,unrealizedGain: null == unrealizedGain ? _self.unrealizedGain : unrealizedGain // ignore: cast_nullable_to_non_nullable
as int,realizedGain: null == realizedGain ? _self.realizedGain : realizedGain // ignore: cast_nullable_to_non_nullable
as int,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as int,fees: null == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as int,totalReturn: null == totalReturn ? _self.totalReturn : totalReturn // ignore: cast_nullable_to_non_nullable
as int,returnBps: freezed == returnBps ? _self.returnBps : returnBps // ignore: cast_nullable_to_non_nullable
as int?,byType: null == byType ? _self.byType : byType // ignore: cast_nullable_to_non_nullable
as List<TypeValue>,
  ));
}

}


/// Adds pattern-matching-related methods to [InvestmentTotal].
extension InvestmentTotalPatterns on InvestmentTotal {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvestmentTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvestmentTotal() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvestmentTotal value)  $default,){
final _that = this;
switch (_that) {
case _InvestmentTotal():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvestmentTotal value)?  $default,){
final _that = this;
switch (_that) {
case _InvestmentTotal() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@CurrencyConverter()  Currency currency,  int value,  int invested,  int contributed,  int unrealizedGain,  int realizedGain,  int income,  int fees,  int totalReturn,  int? returnBps,  List<TypeValue> byType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvestmentTotal() when $default != null:
return $default(_that.currency,_that.value,_that.invested,_that.contributed,_that.unrealizedGain,_that.realizedGain,_that.income,_that.fees,_that.totalReturn,_that.returnBps,_that.byType);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@CurrencyConverter()  Currency currency,  int value,  int invested,  int contributed,  int unrealizedGain,  int realizedGain,  int income,  int fees,  int totalReturn,  int? returnBps,  List<TypeValue> byType)  $default,) {final _that = this;
switch (_that) {
case _InvestmentTotal():
return $default(_that.currency,_that.value,_that.invested,_that.contributed,_that.unrealizedGain,_that.realizedGain,_that.income,_that.fees,_that.totalReturn,_that.returnBps,_that.byType);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@CurrencyConverter()  Currency currency,  int value,  int invested,  int contributed,  int unrealizedGain,  int realizedGain,  int income,  int fees,  int totalReturn,  int? returnBps,  List<TypeValue> byType)?  $default,) {final _that = this;
switch (_that) {
case _InvestmentTotal() when $default != null:
return $default(_that.currency,_that.value,_that.invested,_that.contributed,_that.unrealizedGain,_that.realizedGain,_that.income,_that.fees,_that.totalReturn,_that.returnBps,_that.byType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvestmentTotal implements InvestmentTotal {
  const _InvestmentTotal({@CurrencyConverter() required this.currency, required this.value, required this.invested, required this.contributed, required this.unrealizedGain, required this.realizedGain, required this.income, required this.fees, required this.totalReturn, this.returnBps,  List<TypeValue> byType = const <TypeValue>[]}): _byType = byType;
  factory _InvestmentTotal.fromJson(Map<String, dynamic> json) => _$InvestmentTotalFromJson(json);

@override@CurrencyConverter() final  Currency currency;
@override final  int value;
@override final  int invested;
@override final  int contributed;
@override final  int unrealizedGain;
@override final  int realizedGain;
@override final  int income;
@override final  int fees;
@override final  int totalReturn;
@override final  int? returnBps;
 final  List<TypeValue> _byType;
@override@JsonKey() List<TypeValue> get byType {
  if (_byType is EqualUnmodifiableListView) return _byType;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_byType);
}


/// Create a copy of InvestmentTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvestmentTotalCopyWith<_InvestmentTotal> get copyWith => __$InvestmentTotalCopyWithImpl<_InvestmentTotal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvestmentTotalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvestmentTotal&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.value, value) || other.value == value)&&(identical(other.invested, invested) || other.invested == invested)&&(identical(other.contributed, contributed) || other.contributed == contributed)&&(identical(other.unrealizedGain, unrealizedGain) || other.unrealizedGain == unrealizedGain)&&(identical(other.realizedGain, realizedGain) || other.realizedGain == realizedGain)&&(identical(other.income, income) || other.income == income)&&(identical(other.fees, fees) || other.fees == fees)&&(identical(other.totalReturn, totalReturn) || other.totalReturn == totalReturn)&&(identical(other.returnBps, returnBps) || other.returnBps == returnBps)&&const DeepCollectionEquality().equals(other.byType, _byType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currency,value,invested,contributed,unrealizedGain,realizedGain,income,fees,totalReturn,returnBps,const DeepCollectionEquality().hash(_byType));
}

@override
String toString() {
    return 'InvestmentTotal(currency: $currency, value: $value, invested: $invested, contributed: $contributed, unrealizedGain: $unrealizedGain, realizedGain: $realizedGain, income: $income, fees: $fees, totalReturn: $totalReturn, returnBps: $returnBps, byType: $byType)';
}


}

/// @nodoc
abstract mixin class _$InvestmentTotalCopyWith<$Res> implements $InvestmentTotalCopyWith<$Res> {
  factory _$InvestmentTotalCopyWith(_InvestmentTotal value, $Res Function(_InvestmentTotal) _then) = __$InvestmentTotalCopyWithImpl;
@override @useResult
$Res call({
@CurrencyConverter() Currency currency, int value, int invested, int contributed, int unrealizedGain, int realizedGain, int income, int fees, int totalReturn, int? returnBps, List<TypeValue> byType
});




}
/// @nodoc
class __$InvestmentTotalCopyWithImpl<$Res>
    implements _$InvestmentTotalCopyWith<$Res> {
  __$InvestmentTotalCopyWithImpl(this._self, this._then);

  final _InvestmentTotal _self;
  final $Res Function(_InvestmentTotal) _then;

/// Create a copy of InvestmentTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? value = null,Object? invested = null,Object? contributed = null,Object? unrealizedGain = null,Object? realizedGain = null,Object? income = null,Object? fees = null,Object? totalReturn = null,Object? returnBps = freezed,Object? byType = null,}) {
  return _then(_InvestmentTotal(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,invested: null == invested ? _self.invested : invested // ignore: cast_nullable_to_non_nullable
as int,contributed: null == contributed ? _self.contributed : contributed // ignore: cast_nullable_to_non_nullable
as int,unrealizedGain: null == unrealizedGain ? _self.unrealizedGain : unrealizedGain // ignore: cast_nullable_to_non_nullable
as int,realizedGain: null == realizedGain ? _self.realizedGain : realizedGain // ignore: cast_nullable_to_non_nullable
as int,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as int,fees: null == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as int,totalReturn: null == totalReturn ? _self.totalReturn : totalReturn // ignore: cast_nullable_to_non_nullable
as int,returnBps: freezed == returnBps ? _self.returnBps : returnBps // ignore: cast_nullable_to_non_nullable
as int?,byType: null == byType ? _self._byType : byType // ignore: cast_nullable_to_non_nullable
as List<TypeValue>,
  ));
}


}


/// @nodoc
mixin _$Portfolio {

 List<Investment> get investments; List<InvestmentTotal> get totals;
/// Create a copy of Portfolio
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortfolioCopyWith<Portfolio> get copyWith => _$PortfolioCopyWithImpl<Portfolio>(this as Portfolio, _$identity);

  /// Serializes this Portfolio to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Portfolio;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Portfolio&&const DeepCollectionEquality().equals(other.investments, _this.investments)&&const DeepCollectionEquality().equals(other.totals, _this.totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Portfolio;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.investments),const DeepCollectionEquality().hash(_this.totals));
}

@override
String toString() {
  final _this = this as Portfolio;
  return 'Portfolio(investments: ${_this.investments}, totals: ${_this.totals})';
}


}

/// @nodoc
abstract mixin class $PortfolioCopyWith<$Res>  {
  factory $PortfolioCopyWith(Portfolio value, $Res Function(Portfolio) _then) = _$PortfolioCopyWithImpl;
@useResult
$Res call({
 List<Investment> investments, List<InvestmentTotal> totals
});




}
/// @nodoc
class _$PortfolioCopyWithImpl<$Res>
    implements $PortfolioCopyWith<$Res> {
  _$PortfolioCopyWithImpl(this._self, this._then);

  final Portfolio _self;
  final $Res Function(Portfolio) _then;

/// Create a copy of Portfolio
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? investments = null,Object? totals = null,}) {
  return _then(Portfolio(
investments: null == investments ? _self.investments : investments // ignore: cast_nullable_to_non_nullable
as List<Investment>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as List<InvestmentTotal>,
  ));
}

}


/// Adds pattern-matching-related methods to [Portfolio].
extension PortfolioPatterns on Portfolio {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Portfolio value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Portfolio() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Portfolio value)  $default,){
final _that = this;
switch (_that) {
case _Portfolio():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Portfolio value)?  $default,){
final _that = this;
switch (_that) {
case _Portfolio() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Investment> investments,  List<InvestmentTotal> totals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Portfolio() when $default != null:
return $default(_that.investments,_that.totals);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Investment> investments,  List<InvestmentTotal> totals)  $default,) {final _that = this;
switch (_that) {
case _Portfolio():
return $default(_that.investments,_that.totals);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Investment> investments,  List<InvestmentTotal> totals)?  $default,) {final _that = this;
switch (_that) {
case _Portfolio() when $default != null:
return $default(_that.investments,_that.totals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Portfolio implements Portfolio {
  const _Portfolio({required  List<Investment> investments, required  List<InvestmentTotal> totals}): _investments = investments,_totals = totals;
  factory _Portfolio.fromJson(Map<String, dynamic> json) => _$PortfolioFromJson(json);

 final  List<Investment> _investments;
@override List<Investment> get investments {
  if (_investments is EqualUnmodifiableListView) return _investments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_investments);
}

 final  List<InvestmentTotal> _totals;
@override List<InvestmentTotal> get totals {
  if (_totals is EqualUnmodifiableListView) return _totals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_totals);
}


/// Create a copy of Portfolio
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortfolioCopyWith<_Portfolio> get copyWith => __$PortfolioCopyWithImpl<_Portfolio>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PortfolioToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Portfolio&&const DeepCollectionEquality().equals(other.investments, _investments)&&const DeepCollectionEquality().equals(other.totals, _totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_investments),const DeepCollectionEquality().hash(_totals));
}

@override
String toString() {
    return 'Portfolio(investments: $investments, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$PortfolioCopyWith<$Res> implements $PortfolioCopyWith<$Res> {
  factory _$PortfolioCopyWith(_Portfolio value, $Res Function(_Portfolio) _then) = __$PortfolioCopyWithImpl;
@override @useResult
$Res call({
 List<Investment> investments, List<InvestmentTotal> totals
});




}
/// @nodoc
class __$PortfolioCopyWithImpl<$Res>
    implements _$PortfolioCopyWith<$Res> {
  __$PortfolioCopyWithImpl(this._self, this._then);

  final _Portfolio _self;
  final $Res Function(_Portfolio) _then;

/// Create a copy of Portfolio
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? investments = null,Object? totals = null,}) {
  return _then(_Portfolio(
investments: null == investments ? _self._investments : investments // ignore: cast_nullable_to_non_nullable
as List<Investment>,totals: null == totals ? _self._totals : totals // ignore: cast_nullable_to_non_nullable
as List<InvestmentTotal>,
  ));
}


}


/// @nodoc
mixin _$Movement {

 String get id; String get investmentId;@JsonKey(unknownEnumValue: MovementType.unknown) MovementType get type;@CivilDateConverter() DateTime get date; String? get quantity; String? get price; int? get amount; int? get fees; String? get categoryId;
/// Create a copy of Movement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovementCopyWith<Movement> get copyWith => _$MovementCopyWithImpl<Movement>(this as Movement, _$identity);

  /// Serializes this Movement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Movement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Movement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.investmentId, _this.investmentId) || other.investmentId == _this.investmentId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.fees, _this.fees) || other.fees == _this.fees)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Movement;
  return Object.hash(runtimeType,_this.id,_this.investmentId,_this.type,_this.date,_this.quantity,_this.price,_this.amount,_this.fees,_this.categoryId);
}

@override
String toString() {
  final _this = this as Movement;
  return 'Movement(id: ${_this.id}, investmentId: ${_this.investmentId}, type: ${_this.type}, date: ${_this.date}, quantity: ${_this.quantity}, price: ${_this.price}, amount: ${_this.amount}, fees: ${_this.fees}, categoryId: ${_this.categoryId})';
}


}

/// @nodoc
abstract mixin class $MovementCopyWith<$Res>  {
  factory $MovementCopyWith(Movement value, $Res Function(Movement) _then) = _$MovementCopyWithImpl;
@useResult
$Res call({
 String id, String investmentId,@JsonKey(unknownEnumValue: MovementType.unknown) MovementType type,@CivilDateConverter() DateTime date, String? quantity, String? price, int? amount, int? fees, String? categoryId
});




}
/// @nodoc
class _$MovementCopyWithImpl<$Res>
    implements $MovementCopyWith<$Res> {
  _$MovementCopyWithImpl(this._self, this._then);

  final Movement _self;
  final $Res Function(Movement) _then;

/// Create a copy of Movement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? investmentId = null,Object? type = null,Object? date = null,Object? quantity = freezed,Object? price = freezed,Object? amount = freezed,Object? fees = freezed,Object? categoryId = freezed,}) {
  return _then(Movement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,investmentId: null == investmentId ? _self.investmentId : investmentId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MovementType,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,fees: freezed == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as int?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Movement].
extension MovementPatterns on Movement {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Movement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Movement() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Movement value)  $default,){
final _that = this;
switch (_that) {
case _Movement():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Movement value)?  $default,){
final _that = this;
switch (_that) {
case _Movement() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String investmentId, @JsonKey(unknownEnumValue: MovementType.unknown)  MovementType type, @CivilDateConverter()  DateTime date,  String? quantity,  String? price,  int? amount,  int? fees,  String? categoryId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Movement() when $default != null:
return $default(_that.id,_that.investmentId,_that.type,_that.date,_that.quantity,_that.price,_that.amount,_that.fees,_that.categoryId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String investmentId, @JsonKey(unknownEnumValue: MovementType.unknown)  MovementType type, @CivilDateConverter()  DateTime date,  String? quantity,  String? price,  int? amount,  int? fees,  String? categoryId)  $default,) {final _that = this;
switch (_that) {
case _Movement():
return $default(_that.id,_that.investmentId,_that.type,_that.date,_that.quantity,_that.price,_that.amount,_that.fees,_that.categoryId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String investmentId, @JsonKey(unknownEnumValue: MovementType.unknown)  MovementType type, @CivilDateConverter()  DateTime date,  String? quantity,  String? price,  int? amount,  int? fees,  String? categoryId)?  $default,) {final _that = this;
switch (_that) {
case _Movement() when $default != null:
return $default(_that.id,_that.investmentId,_that.type,_that.date,_that.quantity,_that.price,_that.amount,_that.fees,_that.categoryId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Movement extends Movement {
  const _Movement({required this.id, required this.investmentId, @JsonKey(unknownEnumValue: MovementType.unknown) required this.type, @CivilDateConverter() required this.date, this.quantity, this.price, this.amount, this.fees, this.categoryId}): super._();
  factory _Movement.fromJson(Map<String, dynamic> json) => _$MovementFromJson(json);

@override final  String id;
@override final  String investmentId;
@override@JsonKey(unknownEnumValue: MovementType.unknown) final  MovementType type;
@override@CivilDateConverter() final  DateTime date;
@override final  String? quantity;
@override final  String? price;
@override final  int? amount;
@override final  int? fees;
@override final  String? categoryId;

/// Create a copy of Movement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovementCopyWith<_Movement> get copyWith => __$MovementCopyWithImpl<_Movement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MovementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Movement&&(identical(other.id, id) || other.id == id)&&(identical(other.investmentId, investmentId) || other.investmentId == investmentId)&&(identical(other.type, type) || other.type == type)&&(identical(other.date, date) || other.date == date)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.price, price) || other.price == price)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.fees, fees) || other.fees == fees)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,investmentId,type,date,quantity,price,amount,fees,categoryId);
}

@override
String toString() {
    return 'Movement(id: $id, investmentId: $investmentId, type: $type, date: $date, quantity: $quantity, price: $price, amount: $amount, fees: $fees, categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class _$MovementCopyWith<$Res> implements $MovementCopyWith<$Res> {
  factory _$MovementCopyWith(_Movement value, $Res Function(_Movement) _then) = __$MovementCopyWithImpl;
@override @useResult
$Res call({
 String id, String investmentId,@JsonKey(unknownEnumValue: MovementType.unknown) MovementType type,@CivilDateConverter() DateTime date, String? quantity, String? price, int? amount, int? fees, String? categoryId
});




}
/// @nodoc
class __$MovementCopyWithImpl<$Res>
    implements _$MovementCopyWith<$Res> {
  __$MovementCopyWithImpl(this._self, this._then);

  final _Movement _self;
  final $Res Function(_Movement) _then;

/// Create a copy of Movement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? investmentId = null,Object? type = null,Object? date = null,Object? quantity = freezed,Object? price = freezed,Object? amount = freezed,Object? fees = freezed,Object? categoryId = freezed,}) {
  return _then(_Movement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,investmentId: null == investmentId ? _self.investmentId : investmentId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MovementType,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,fees: freezed == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as int?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
