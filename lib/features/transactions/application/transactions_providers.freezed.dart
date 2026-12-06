// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transactions_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransactionsFeedState {

 List<Transaction> get items;/// Where the next page starts; null once the last one is in.
 String? get nextCursor;/// A next page is on its way.
 bool get loadingMore;/// Why the last next page failed, until another one is asked for.
 ApiException? get moreError;
/// Create a copy of TransactionsFeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionsFeedStateCopyWith<TransactionsFeedState> get copyWith => _$TransactionsFeedStateCopyWithImpl<TransactionsFeedState>(this as TransactionsFeedState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionsFeedState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionsFeedState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.moreError, _this.moreError) || other.moreError == _this.moreError));
}


@override
int get hashCode {
  final _this = this as TransactionsFeedState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor,_this.loadingMore,_this.moreError);
}

@override
String toString() {
  final _this = this as TransactionsFeedState;
  return 'TransactionsFeedState(items: ${_this.items}, nextCursor: ${_this.nextCursor}, loadingMore: ${_this.loadingMore}, moreError: ${_this.moreError})';
}


}

/// @nodoc
abstract mixin class $TransactionsFeedStateCopyWith<$Res>  {
  factory $TransactionsFeedStateCopyWith(TransactionsFeedState value, $Res Function(TransactionsFeedState) _then) = _$TransactionsFeedStateCopyWithImpl;
@useResult
$Res call({
 List<Transaction> items, String? nextCursor, bool loadingMore, ApiException? moreError
});




}
/// @nodoc
class _$TransactionsFeedStateCopyWithImpl<$Res>
    implements $TransactionsFeedStateCopyWith<$Res> {
  _$TransactionsFeedStateCopyWithImpl(this._self, this._then);

  final TransactionsFeedState _self;
  final $Res Function(TransactionsFeedState) _then;

/// Create a copy of TransactionsFeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? moreError = freezed,}) {
  return _then(TransactionsFeedState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Transaction>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreError: freezed == moreError ? _self.moreError : moreError // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionsFeedState].
extension TransactionsFeedStatePatterns on TransactionsFeedState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionsFeedState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionsFeedState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionsFeedState value)  $default,){
final _that = this;
switch (_that) {
case _TransactionsFeedState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionsFeedState value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionsFeedState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Transaction> items,  String? nextCursor,  bool loadingMore,  ApiException? moreError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionsFeedState() when $default != null:
return $default(_that.items,_that.nextCursor,_that.loadingMore,_that.moreError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Transaction> items,  String? nextCursor,  bool loadingMore,  ApiException? moreError)  $default,) {final _that = this;
switch (_that) {
case _TransactionsFeedState():
return $default(_that.items,_that.nextCursor,_that.loadingMore,_that.moreError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Transaction> items,  String? nextCursor,  bool loadingMore,  ApiException? moreError)?  $default,) {final _that = this;
switch (_that) {
case _TransactionsFeedState() when $default != null:
return $default(_that.items,_that.nextCursor,_that.loadingMore,_that.moreError);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionsFeedState extends TransactionsFeedState {
  const _TransactionsFeedState({required  List<Transaction> items, required this.nextCursor, this.loadingMore = false, this.moreError}): _items = items,super._();
  

 final  List<Transaction> _items;
@override List<Transaction> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Where the next page starts; null once the last one is in.
@override final  String? nextCursor;
/// A next page is on its way.
@override@JsonKey() final  bool loadingMore;
/// Why the last next page failed, until another one is asked for.
@override final  ApiException? moreError;

/// Create a copy of TransactionsFeedState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionsFeedStateCopyWith<_TransactionsFeedState> get copyWith => __$TransactionsFeedStateCopyWithImpl<_TransactionsFeedState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionsFeedState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.moreError, moreError) || other.moreError == moreError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor,loadingMore,moreError);
}

@override
String toString() {
    return 'TransactionsFeedState(items: $items, nextCursor: $nextCursor, loadingMore: $loadingMore, moreError: $moreError)';
}


}

/// @nodoc
abstract mixin class _$TransactionsFeedStateCopyWith<$Res> implements $TransactionsFeedStateCopyWith<$Res> {
  factory _$TransactionsFeedStateCopyWith(_TransactionsFeedState value, $Res Function(_TransactionsFeedState) _then) = __$TransactionsFeedStateCopyWithImpl;
@override @useResult
$Res call({
 List<Transaction> items, String? nextCursor, bool loadingMore, ApiException? moreError
});




}
/// @nodoc
class __$TransactionsFeedStateCopyWithImpl<$Res>
    implements _$TransactionsFeedStateCopyWith<$Res> {
  __$TransactionsFeedStateCopyWithImpl(this._self, this._then);

  final _TransactionsFeedState _self;
  final $Res Function(_TransactionsFeedState) _then;

/// Create a copy of TransactionsFeedState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? moreError = freezed,}) {
  return _then(_TransactionsFeedState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Transaction>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreError: freezed == moreError ? _self.moreError : moreError // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
