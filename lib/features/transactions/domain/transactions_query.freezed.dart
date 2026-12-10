// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transactions_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransactionsQuery {

 YearMonth get month; String? get accountId; String? get categoryId; TransactionKind? get kind;/// Lower case, as tags are stored.
 String? get tag;/// Text in the description.
 String? get search;/// A card's invoice: its entries (charges, credits and payments to
/// it) in place of [month]'s days. Only with [accountId], as the API
/// asks.
 YearMonth? get invoice;/// One recurrence's occurrences, every day (a recurrence's page): not
/// part of the address.
 String? get recurrenceId;
/// Create a copy of TransactionsQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionsQueryCopyWith<TransactionsQuery> get copyWith => _$TransactionsQueryCopyWithImpl<TransactionsQuery>(this as TransactionsQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionsQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionsQuery&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.search, _this.search) || other.search == _this.search)&&(identical(other.invoice, _this.invoice) || other.invoice == _this.invoice)&&(identical(other.recurrenceId, _this.recurrenceId) || other.recurrenceId == _this.recurrenceId));
}


@override
int get hashCode {
  final _this = this as TransactionsQuery;
  return Object.hash(runtimeType,_this.month,_this.accountId,_this.categoryId,_this.kind,_this.tag,_this.search,_this.invoice,_this.recurrenceId);
}

@override
String toString() {
  final _this = this as TransactionsQuery;
  return 'TransactionsQuery(month: ${_this.month}, accountId: ${_this.accountId}, categoryId: ${_this.categoryId}, kind: ${_this.kind}, tag: ${_this.tag}, search: ${_this.search}, invoice: ${_this.invoice}, recurrenceId: ${_this.recurrenceId})';
}


}

/// @nodoc
abstract mixin class $TransactionsQueryCopyWith<$Res>  {
  factory $TransactionsQueryCopyWith(TransactionsQuery value, $Res Function(TransactionsQuery) _then) = _$TransactionsQueryCopyWithImpl;
@useResult
$Res call({
 YearMonth month, String? accountId, String? categoryId, TransactionKind? kind, String? tag, String? search, YearMonth? invoice, String? recurrenceId
});




}
/// @nodoc
class _$TransactionsQueryCopyWithImpl<$Res>
    implements $TransactionsQueryCopyWith<$Res> {
  _$TransactionsQueryCopyWithImpl(this._self, this._then);

  final TransactionsQuery _self;
  final $Res Function(TransactionsQuery) _then;

/// Create a copy of TransactionsQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? accountId = freezed,Object? categoryId = freezed,Object? kind = freezed,Object? tag = freezed,Object? search = freezed,Object? invoice = freezed,Object? recurrenceId = freezed,}) {
  return _then(TransactionsQuery(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as YearMonth,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,search: freezed == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String?,invoice: freezed == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as YearMonth?,recurrenceId: freezed == recurrenceId ? _self.recurrenceId : recurrenceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionsQuery].
extension TransactionsQueryPatterns on TransactionsQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionsQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionsQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionsQuery value)  $default,){
final _that = this;
switch (_that) {
case _TransactionsQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionsQuery value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionsQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( YearMonth month,  String? accountId,  String? categoryId,  TransactionKind? kind,  String? tag,  String? search,  YearMonth? invoice,  String? recurrenceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionsQuery() when $default != null:
return $default(_that.month,_that.accountId,_that.categoryId,_that.kind,_that.tag,_that.search,_that.invoice,_that.recurrenceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( YearMonth month,  String? accountId,  String? categoryId,  TransactionKind? kind,  String? tag,  String? search,  YearMonth? invoice,  String? recurrenceId)  $default,) {final _that = this;
switch (_that) {
case _TransactionsQuery():
return $default(_that.month,_that.accountId,_that.categoryId,_that.kind,_that.tag,_that.search,_that.invoice,_that.recurrenceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( YearMonth month,  String? accountId,  String? categoryId,  TransactionKind? kind,  String? tag,  String? search,  YearMonth? invoice,  String? recurrenceId)?  $default,) {final _that = this;
switch (_that) {
case _TransactionsQuery() when $default != null:
return $default(_that.month,_that.accountId,_that.categoryId,_that.kind,_that.tag,_that.search,_that.invoice,_that.recurrenceId);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionsQuery extends TransactionsQuery {
  const _TransactionsQuery({required this.month, this.accountId, this.categoryId, this.kind, this.tag, this.search, this.invoice, this.recurrenceId}): super._();
  

@override final  YearMonth month;
@override final  String? accountId;
@override final  String? categoryId;
@override final  TransactionKind? kind;
/// Lower case, as tags are stored.
@override final  String? tag;
/// Text in the description.
@override final  String? search;
/// A card's invoice: its entries (charges, credits and payments to
/// it) in place of [month]'s days. Only with [accountId], as the API
/// asks.
@override final  YearMonth? invoice;
/// One recurrence's occurrences, every day (a recurrence's page): not
/// part of the address.
@override final  String? recurrenceId;

/// Create a copy of TransactionsQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionsQueryCopyWith<_TransactionsQuery> get copyWith => __$TransactionsQueryCopyWithImpl<_TransactionsQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionsQuery&&(identical(other.month, month) || other.month == month)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.search, search) || other.search == search)&&(identical(other.invoice, invoice) || other.invoice == invoice)&&(identical(other.recurrenceId, recurrenceId) || other.recurrenceId == recurrenceId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,accountId,categoryId,kind,tag,search,invoice,recurrenceId);
}

@override
String toString() {
    return 'TransactionsQuery(month: $month, accountId: $accountId, categoryId: $categoryId, kind: $kind, tag: $tag, search: $search, invoice: $invoice, recurrenceId: $recurrenceId)';
}


}

/// @nodoc
abstract mixin class _$TransactionsQueryCopyWith<$Res> implements $TransactionsQueryCopyWith<$Res> {
  factory _$TransactionsQueryCopyWith(_TransactionsQuery value, $Res Function(_TransactionsQuery) _then) = __$TransactionsQueryCopyWithImpl;
@override @useResult
$Res call({
 YearMonth month, String? accountId, String? categoryId, TransactionKind? kind, String? tag, String? search, YearMonth? invoice, String? recurrenceId
});




}
/// @nodoc
class __$TransactionsQueryCopyWithImpl<$Res>
    implements _$TransactionsQueryCopyWith<$Res> {
  __$TransactionsQueryCopyWithImpl(this._self, this._then);

  final _TransactionsQuery _self;
  final $Res Function(_TransactionsQuery) _then;

/// Create a copy of TransactionsQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? accountId = freezed,Object? categoryId = freezed,Object? kind = freezed,Object? tag = freezed,Object? search = freezed,Object? invoice = freezed,Object? recurrenceId = freezed,}) {
  return _then(_TransactionsQuery(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as YearMonth,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,search: freezed == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String?,invoice: freezed == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as YearMonth?,recurrenceId: freezed == recurrenceId ? _self.recurrenceId : recurrenceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
