// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Budget {

/// Null on a projected budget (a month still to come).
 String? get id; String get categoryId;@YearMonthConverter() YearMonth get month;@CurrencyConverter() Currency get currency;/// In minor units, above zero.
 int get limit;/// The share of [limit], in percent (1 to 100), from which it warns.
 int get warnAt;/// The month's expenses in the category and currency, future-dated
/// ones included.
 int get spent;/// What the recurrences will still record in the month.
 int get scheduled;/// [limit] less [spent]; below zero past the limit.
 int get remaining;@JsonKey(unknownEnumValue: BudgetStatus.unknown) BudgetStatus get status;
/// Create a copy of Budget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetCopyWith<Budget> get copyWith => _$BudgetCopyWithImpl<Budget>(this as Budget, _$identity);

  /// Serializes this Budget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Budget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Budget&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.warnAt, _this.warnAt) || other.warnAt == _this.warnAt)&&(identical(other.spent, _this.spent) || other.spent == _this.spent)&&(identical(other.scheduled, _this.scheduled) || other.scheduled == _this.scheduled)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Budget;
  return Object.hash(runtimeType,_this.id,_this.categoryId,_this.month,_this.currency,_this.limit,_this.warnAt,_this.spent,_this.scheduled,_this.remaining,_this.status);
}

@override
String toString() {
  final _this = this as Budget;
  return 'Budget(id: ${_this.id}, categoryId: ${_this.categoryId}, month: ${_this.month}, currency: ${_this.currency}, limit: ${_this.limit}, warnAt: ${_this.warnAt}, spent: ${_this.spent}, scheduled: ${_this.scheduled}, remaining: ${_this.remaining}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $BudgetCopyWith<$Res>  {
  factory $BudgetCopyWith(Budget value, $Res Function(Budget) _then) = _$BudgetCopyWithImpl;
@useResult
$Res call({
 String? id, String categoryId,@YearMonthConverter() YearMonth month,@CurrencyConverter() Currency currency, int limit, int warnAt, int spent, int scheduled, int remaining,@JsonKey(unknownEnumValue: BudgetStatus.unknown) BudgetStatus status
});




}
/// @nodoc
class _$BudgetCopyWithImpl<$Res>
    implements $BudgetCopyWith<$Res> {
  _$BudgetCopyWithImpl(this._self, this._then);

  final Budget _self;
  final $Res Function(Budget) _then;

/// Create a copy of Budget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? categoryId = null,Object? month = null,Object? currency = null,Object? limit = null,Object? warnAt = null,Object? spent = null,Object? scheduled = null,Object? remaining = null,Object? status = null,}) {
  return _then(Budget(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as YearMonth,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,warnAt: null == warnAt ? _self.warnAt : warnAt // ignore: cast_nullable_to_non_nullable
as int,spent: null == spent ? _self.spent : spent // ignore: cast_nullable_to_non_nullable
as int,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BudgetStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [Budget].
extension BudgetPatterns on Budget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Budget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Budget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Budget value)  $default,){
final _that = this;
switch (_that) {
case _Budget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Budget value)?  $default,){
final _that = this;
switch (_that) {
case _Budget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String categoryId, @YearMonthConverter()  YearMonth month, @CurrencyConverter()  Currency currency,  int limit,  int warnAt,  int spent,  int scheduled,  int remaining, @JsonKey(unknownEnumValue: BudgetStatus.unknown)  BudgetStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Budget() when $default != null:
return $default(_that.id,_that.categoryId,_that.month,_that.currency,_that.limit,_that.warnAt,_that.spent,_that.scheduled,_that.remaining,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String categoryId, @YearMonthConverter()  YearMonth month, @CurrencyConverter()  Currency currency,  int limit,  int warnAt,  int spent,  int scheduled,  int remaining, @JsonKey(unknownEnumValue: BudgetStatus.unknown)  BudgetStatus status)  $default,) {final _that = this;
switch (_that) {
case _Budget():
return $default(_that.id,_that.categoryId,_that.month,_that.currency,_that.limit,_that.warnAt,_that.spent,_that.scheduled,_that.remaining,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String categoryId, @YearMonthConverter()  YearMonth month, @CurrencyConverter()  Currency currency,  int limit,  int warnAt,  int spent,  int scheduled,  int remaining, @JsonKey(unknownEnumValue: BudgetStatus.unknown)  BudgetStatus status)?  $default,) {final _that = this;
switch (_that) {
case _Budget() when $default != null:
return $default(_that.id,_that.categoryId,_that.month,_that.currency,_that.limit,_that.warnAt,_that.spent,_that.scheduled,_that.remaining,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Budget extends Budget {
  const _Budget({required this.id, required this.categoryId, @YearMonthConverter() required this.month, @CurrencyConverter() required this.currency, required this.limit, required this.warnAt, required this.spent, required this.scheduled, required this.remaining, @JsonKey(unknownEnumValue: BudgetStatus.unknown) required this.status}): super._();
  factory _Budget.fromJson(Map<String, dynamic> json) => _$BudgetFromJson(json);

/// Null on a projected budget (a month still to come).
@override final  String? id;
@override final  String categoryId;
@override@YearMonthConverter() final  YearMonth month;
@override@CurrencyConverter() final  Currency currency;
/// In minor units, above zero.
@override final  int limit;
/// The share of [limit], in percent (1 to 100), from which it warns.
@override final  int warnAt;
/// The month's expenses in the category and currency, future-dated
/// ones included.
@override final  int spent;
/// What the recurrences will still record in the month.
@override final  int scheduled;
/// [limit] less [spent]; below zero past the limit.
@override final  int remaining;
@override@JsonKey(unknownEnumValue: BudgetStatus.unknown) final  BudgetStatus status;

/// Create a copy of Budget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetCopyWith<_Budget> get copyWith => __$BudgetCopyWithImpl<_Budget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BudgetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Budget&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.month, month) || other.month == month)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.warnAt, warnAt) || other.warnAt == warnAt)&&(identical(other.spent, spent) || other.spent == spent)&&(identical(other.scheduled, scheduled) || other.scheduled == scheduled)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,categoryId,month,currency,limit,warnAt,spent,scheduled,remaining,status);
}

@override
String toString() {
    return 'Budget(id: $id, categoryId: $categoryId, month: $month, currency: $currency, limit: $limit, warnAt: $warnAt, spent: $spent, scheduled: $scheduled, remaining: $remaining, status: $status)';
}


}

/// @nodoc
abstract mixin class _$BudgetCopyWith<$Res> implements $BudgetCopyWith<$Res> {
  factory _$BudgetCopyWith(_Budget value, $Res Function(_Budget) _then) = __$BudgetCopyWithImpl;
@override @useResult
$Res call({
 String? id, String categoryId,@YearMonthConverter() YearMonth month,@CurrencyConverter() Currency currency, int limit, int warnAt, int spent, int scheduled, int remaining,@JsonKey(unknownEnumValue: BudgetStatus.unknown) BudgetStatus status
});




}
/// @nodoc
class __$BudgetCopyWithImpl<$Res>
    implements _$BudgetCopyWith<$Res> {
  __$BudgetCopyWithImpl(this._self, this._then);

  final _Budget _self;
  final $Res Function(_Budget) _then;

/// Create a copy of Budget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? categoryId = null,Object? month = null,Object? currency = null,Object? limit = null,Object? warnAt = null,Object? spent = null,Object? scheduled = null,Object? remaining = null,Object? status = null,}) {
  return _then(_Budget(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as YearMonth,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,warnAt: null == warnAt ? _self.warnAt : warnAt // ignore: cast_nullable_to_non_nullable
as int,spent: null == spent ? _self.spent : spent // ignore: cast_nullable_to_non_nullable
as int,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BudgetStatus,
  ));
}


}


/// @nodoc
mixin _$BudgetTotal {

@CurrencyConverter() Currency get currency; int get limit; int get spent; int get scheduled; int get remaining;
/// Create a copy of BudgetTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetTotalCopyWith<BudgetTotal> get copyWith => _$BudgetTotalCopyWithImpl<BudgetTotal>(this as BudgetTotal, _$identity);

  /// Serializes this BudgetTotal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BudgetTotal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetTotal&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.spent, _this.spent) || other.spent == _this.spent)&&(identical(other.scheduled, _this.scheduled) || other.scheduled == _this.scheduled)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BudgetTotal;
  return Object.hash(runtimeType,_this.currency,_this.limit,_this.spent,_this.scheduled,_this.remaining);
}

@override
String toString() {
  final _this = this as BudgetTotal;
  return 'BudgetTotal(currency: ${_this.currency}, limit: ${_this.limit}, spent: ${_this.spent}, scheduled: ${_this.scheduled}, remaining: ${_this.remaining})';
}


}

/// @nodoc
abstract mixin class $BudgetTotalCopyWith<$Res>  {
  factory $BudgetTotalCopyWith(BudgetTotal value, $Res Function(BudgetTotal) _then) = _$BudgetTotalCopyWithImpl;
@useResult
$Res call({
@CurrencyConverter() Currency currency, int limit, int spent, int scheduled, int remaining
});




}
/// @nodoc
class _$BudgetTotalCopyWithImpl<$Res>
    implements $BudgetTotalCopyWith<$Res> {
  _$BudgetTotalCopyWithImpl(this._self, this._then);

  final BudgetTotal _self;
  final $Res Function(BudgetTotal) _then;

/// Create a copy of BudgetTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? limit = null,Object? spent = null,Object? scheduled = null,Object? remaining = null,}) {
  return _then(BudgetTotal(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,spent: null == spent ? _self.spent : spent // ignore: cast_nullable_to_non_nullable
as int,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BudgetTotal].
extension BudgetTotalPatterns on BudgetTotal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BudgetTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BudgetTotal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BudgetTotal value)  $default,){
final _that = this;
switch (_that) {
case _BudgetTotal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BudgetTotal value)?  $default,){
final _that = this;
switch (_that) {
case _BudgetTotal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@CurrencyConverter()  Currency currency,  int limit,  int spent,  int scheduled,  int remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BudgetTotal() when $default != null:
return $default(_that.currency,_that.limit,_that.spent,_that.scheduled,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@CurrencyConverter()  Currency currency,  int limit,  int spent,  int scheduled,  int remaining)  $default,) {final _that = this;
switch (_that) {
case _BudgetTotal():
return $default(_that.currency,_that.limit,_that.spent,_that.scheduled,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@CurrencyConverter()  Currency currency,  int limit,  int spent,  int scheduled,  int remaining)?  $default,) {final _that = this;
switch (_that) {
case _BudgetTotal() when $default != null:
return $default(_that.currency,_that.limit,_that.spent,_that.scheduled,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BudgetTotal extends BudgetTotal {
  const _BudgetTotal({@CurrencyConverter() required this.currency, required this.limit, required this.spent, required this.scheduled, required this.remaining}): super._();
  factory _BudgetTotal.fromJson(Map<String, dynamic> json) => _$BudgetTotalFromJson(json);

@override@CurrencyConverter() final  Currency currency;
@override final  int limit;
@override final  int spent;
@override final  int scheduled;
@override final  int remaining;

/// Create a copy of BudgetTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetTotalCopyWith<_BudgetTotal> get copyWith => __$BudgetTotalCopyWithImpl<_BudgetTotal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BudgetTotalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BudgetTotal&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.spent, spent) || other.spent == spent)&&(identical(other.scheduled, scheduled) || other.scheduled == scheduled)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currency,limit,spent,scheduled,remaining);
}

@override
String toString() {
    return 'BudgetTotal(currency: $currency, limit: $limit, spent: $spent, scheduled: $scheduled, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$BudgetTotalCopyWith<$Res> implements $BudgetTotalCopyWith<$Res> {
  factory _$BudgetTotalCopyWith(_BudgetTotal value, $Res Function(_BudgetTotal) _then) = __$BudgetTotalCopyWithImpl;
@override @useResult
$Res call({
@CurrencyConverter() Currency currency, int limit, int spent, int scheduled, int remaining
});




}
/// @nodoc
class __$BudgetTotalCopyWithImpl<$Res>
    implements _$BudgetTotalCopyWith<$Res> {
  __$BudgetTotalCopyWithImpl(this._self, this._then);

  final _BudgetTotal _self;
  final $Res Function(_BudgetTotal) _then;

/// Create a copy of BudgetTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? limit = null,Object? spent = null,Object? scheduled = null,Object? remaining = null,}) {
  return _then(_BudgetTotal(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,spent: null == spent ? _self.spent : spent // ignore: cast_nullable_to_non_nullable
as int,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$BudgetMonth {

@YearMonthConverter() YearMonth get month; bool get projected; List<Budget> get budgets; List<BudgetTotal> get totals;
/// Create a copy of BudgetMonth
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetMonthCopyWith<BudgetMonth> get copyWith => _$BudgetMonthCopyWithImpl<BudgetMonth>(this as BudgetMonth, _$identity);

  /// Serializes this BudgetMonth to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BudgetMonth;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetMonth&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.projected, _this.projected) || other.projected == _this.projected)&&const DeepCollectionEquality().equals(other.budgets, _this.budgets)&&const DeepCollectionEquality().equals(other.totals, _this.totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BudgetMonth;
  return Object.hash(runtimeType,_this.month,_this.projected,const DeepCollectionEquality().hash(_this.budgets),const DeepCollectionEquality().hash(_this.totals));
}

@override
String toString() {
  final _this = this as BudgetMonth;
  return 'BudgetMonth(month: ${_this.month}, projected: ${_this.projected}, budgets: ${_this.budgets}, totals: ${_this.totals})';
}


}

/// @nodoc
abstract mixin class $BudgetMonthCopyWith<$Res>  {
  factory $BudgetMonthCopyWith(BudgetMonth value, $Res Function(BudgetMonth) _then) = _$BudgetMonthCopyWithImpl;
@useResult
$Res call({
@YearMonthConverter() YearMonth month, bool projected, List<Budget> budgets, List<BudgetTotal> totals
});




}
/// @nodoc
class _$BudgetMonthCopyWithImpl<$Res>
    implements $BudgetMonthCopyWith<$Res> {
  _$BudgetMonthCopyWithImpl(this._self, this._then);

  final BudgetMonth _self;
  final $Res Function(BudgetMonth) _then;

/// Create a copy of BudgetMonth
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? projected = null,Object? budgets = null,Object? totals = null,}) {
  return _then(BudgetMonth(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as YearMonth,projected: null == projected ? _self.projected : projected // ignore: cast_nullable_to_non_nullable
as bool,budgets: null == budgets ? _self.budgets : budgets // ignore: cast_nullable_to_non_nullable
as List<Budget>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as List<BudgetTotal>,
  ));
}

}


/// Adds pattern-matching-related methods to [BudgetMonth].
extension BudgetMonthPatterns on BudgetMonth {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BudgetMonth value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BudgetMonth() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BudgetMonth value)  $default,){
final _that = this;
switch (_that) {
case _BudgetMonth():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BudgetMonth value)?  $default,){
final _that = this;
switch (_that) {
case _BudgetMonth() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@YearMonthConverter()  YearMonth month,  bool projected,  List<Budget> budgets,  List<BudgetTotal> totals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BudgetMonth() when $default != null:
return $default(_that.month,_that.projected,_that.budgets,_that.totals);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@YearMonthConverter()  YearMonth month,  bool projected,  List<Budget> budgets,  List<BudgetTotal> totals)  $default,) {final _that = this;
switch (_that) {
case _BudgetMonth():
return $default(_that.month,_that.projected,_that.budgets,_that.totals);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@YearMonthConverter()  YearMonth month,  bool projected,  List<Budget> budgets,  List<BudgetTotal> totals)?  $default,) {final _that = this;
switch (_that) {
case _BudgetMonth() when $default != null:
return $default(_that.month,_that.projected,_that.budgets,_that.totals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BudgetMonth extends BudgetMonth {
  const _BudgetMonth({@YearMonthConverter() required this.month, required this.projected, required  List<Budget> budgets, required  List<BudgetTotal> totals}): _budgets = budgets,_totals = totals,super._();
  factory _BudgetMonth.fromJson(Map<String, dynamic> json) => _$BudgetMonthFromJson(json);

@override@YearMonthConverter() final  YearMonth month;
@override final  bool projected;
 final  List<Budget> _budgets;
@override List<Budget> get budgets {
  if (_budgets is EqualUnmodifiableListView) return _budgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_budgets);
}

 final  List<BudgetTotal> _totals;
@override List<BudgetTotal> get totals {
  if (_totals is EqualUnmodifiableListView) return _totals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_totals);
}


/// Create a copy of BudgetMonth
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetMonthCopyWith<_BudgetMonth> get copyWith => __$BudgetMonthCopyWithImpl<_BudgetMonth>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BudgetMonthToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BudgetMonth&&(identical(other.month, month) || other.month == month)&&(identical(other.projected, projected) || other.projected == projected)&&const DeepCollectionEquality().equals(other.budgets, _budgets)&&const DeepCollectionEquality().equals(other.totals, _totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,month,projected,const DeepCollectionEquality().hash(_budgets),const DeepCollectionEquality().hash(_totals));
}

@override
String toString() {
    return 'BudgetMonth(month: $month, projected: $projected, budgets: $budgets, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$BudgetMonthCopyWith<$Res> implements $BudgetMonthCopyWith<$Res> {
  factory _$BudgetMonthCopyWith(_BudgetMonth value, $Res Function(_BudgetMonth) _then) = __$BudgetMonthCopyWithImpl;
@override @useResult
$Res call({
@YearMonthConverter() YearMonth month, bool projected, List<Budget> budgets, List<BudgetTotal> totals
});




}
/// @nodoc
class __$BudgetMonthCopyWithImpl<$Res>
    implements _$BudgetMonthCopyWith<$Res> {
  __$BudgetMonthCopyWithImpl(this._self, this._then);

  final _BudgetMonth _self;
  final $Res Function(_BudgetMonth) _then;

/// Create a copy of BudgetMonth
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? projected = null,Object? budgets = null,Object? totals = null,}) {
  return _then(_BudgetMonth(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as YearMonth,projected: null == projected ? _self.projected : projected // ignore: cast_nullable_to_non_nullable
as bool,budgets: null == budgets ? _self._budgets : budgets // ignore: cast_nullable_to_non_nullable
as List<Budget>,totals: null == totals ? _self._totals : totals // ignore: cast_nullable_to_non_nullable
as List<BudgetTotal>,
  ));
}


}

// dart format on
