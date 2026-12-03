// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_cash_category_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfCashCategoryResponse {

 List<CashCategoryResponse> get items;
/// Create a copy of ItemsResponseOfCashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfCashCategoryResponseCopyWith<ItemsResponseOfCashCategoryResponse> get copyWith => _$ItemsResponseOfCashCategoryResponseCopyWithImpl<ItemsResponseOfCashCategoryResponse>(this as ItemsResponseOfCashCategoryResponse, _$identity);

  /// Serializes this ItemsResponseOfCashCategoryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfCashCategoryResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfCashCategoryResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfCashCategoryResponseCopyWith<$Res>  {
  factory $ItemsResponseOfCashCategoryResponseCopyWith(ItemsResponseOfCashCategoryResponse value, $Res Function(ItemsResponseOfCashCategoryResponse) _then) = _$ItemsResponseOfCashCategoryResponseCopyWithImpl;
@useResult
$Res call({
 List<CashCategoryResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfCashCategoryResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfCashCategoryResponseCopyWith<$Res> {
  _$ItemsResponseOfCashCategoryResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfCashCategoryResponse _self;
  final $Res Function(ItemsResponseOfCashCategoryResponse) _then;

/// Create a copy of ItemsResponseOfCashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CashCategoryResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfCashCategoryResponse implements ItemsResponseOfCashCategoryResponse {
  const _ItemsResponseOfCashCategoryResponse({required final  List<CashCategoryResponse> items}): _items = items;
  factory _ItemsResponseOfCashCategoryResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfCashCategoryResponseFromJson(json);

 final  List<CashCategoryResponse> _items;
@override List<CashCategoryResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfCashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfCashCategoryResponseCopyWith<_ItemsResponseOfCashCategoryResponse> get copyWith => __$ItemsResponseOfCashCategoryResponseCopyWithImpl<_ItemsResponseOfCashCategoryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfCashCategoryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfCashCategoryResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfCashCategoryResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfCashCategoryResponseCopyWith<$Res> implements $ItemsResponseOfCashCategoryResponseCopyWith<$Res> {
  factory _$ItemsResponseOfCashCategoryResponseCopyWith(_ItemsResponseOfCashCategoryResponse value, $Res Function(_ItemsResponseOfCashCategoryResponse) _then) = __$ItemsResponseOfCashCategoryResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashCategoryResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfCashCategoryResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfCashCategoryResponseCopyWith<$Res> {
  __$ItemsResponseOfCashCategoryResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfCashCategoryResponse _self;
  final $Res Function(_ItemsResponseOfCashCategoryResponse) _then;

/// Create a copy of ItemsResponseOfCashCategoryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfCashCategoryResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CashCategoryResponse>,
  ));
}


}

// dart format on
