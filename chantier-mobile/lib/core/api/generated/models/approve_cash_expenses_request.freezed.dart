// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'approve_cash_expenses_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApproveCashExpensesRequest {

 List<ApproveCashExpenseItem> get items;
/// Create a copy of ApproveCashExpensesRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApproveCashExpensesRequestCopyWith<ApproveCashExpensesRequest> get copyWith => _$ApproveCashExpensesRequestCopyWithImpl<ApproveCashExpensesRequest>(this as ApproveCashExpensesRequest, _$identity);

  /// Serializes this ApproveCashExpensesRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApproveCashExpensesRequest&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ApproveCashExpensesRequest(items: $items)';
}


}

/// @nodoc
abstract mixin class $ApproveCashExpensesRequestCopyWith<$Res>  {
  factory $ApproveCashExpensesRequestCopyWith(ApproveCashExpensesRequest value, $Res Function(ApproveCashExpensesRequest) _then) = _$ApproveCashExpensesRequestCopyWithImpl;
@useResult
$Res call({
 List<ApproveCashExpenseItem> items
});



}
/// @nodoc
class _$ApproveCashExpensesRequestCopyWithImpl<$Res>
    implements $ApproveCashExpensesRequestCopyWith<$Res> {
  _$ApproveCashExpensesRequestCopyWithImpl(this._self, this._then);

  final ApproveCashExpensesRequest _self;
  final $Res Function(ApproveCashExpensesRequest) _then;

/// Create a copy of ApproveCashExpensesRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ApproveCashExpenseItem>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ApproveCashExpensesRequest implements ApproveCashExpensesRequest {
  const _ApproveCashExpensesRequest({required final  List<ApproveCashExpenseItem> items}): _items = items;
  factory _ApproveCashExpensesRequest.fromJson(Map<String, dynamic> json) => _$ApproveCashExpensesRequestFromJson(json);

 final  List<ApproveCashExpenseItem> _items;
@override List<ApproveCashExpenseItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ApproveCashExpensesRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApproveCashExpensesRequestCopyWith<_ApproveCashExpensesRequest> get copyWith => __$ApproveCashExpensesRequestCopyWithImpl<_ApproveCashExpensesRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApproveCashExpensesRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApproveCashExpensesRequest&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ApproveCashExpensesRequest(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ApproveCashExpensesRequestCopyWith<$Res> implements $ApproveCashExpensesRequestCopyWith<$Res> {
  factory _$ApproveCashExpensesRequestCopyWith(_ApproveCashExpensesRequest value, $Res Function(_ApproveCashExpensesRequest) _then) = __$ApproveCashExpensesRequestCopyWithImpl;
@override @useResult
$Res call({
 List<ApproveCashExpenseItem> items
});



}
/// @nodoc
class __$ApproveCashExpensesRequestCopyWithImpl<$Res>
    implements _$ApproveCashExpensesRequestCopyWith<$Res> {
  __$ApproveCashExpensesRequestCopyWithImpl(this._self, this._then);

  final _ApproveCashExpensesRequest _self;
  final $Res Function(_ApproveCashExpensesRequest) _then;

/// Create a copy of ApproveCashExpensesRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ApproveCashExpensesRequest(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ApproveCashExpenseItem>,
  ));
}


}

// dart format on
