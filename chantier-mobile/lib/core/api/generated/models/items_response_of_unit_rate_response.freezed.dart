// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_unit_rate_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfUnitRateResponse {

 List<UnitRateResponse> get items;
/// Create a copy of ItemsResponseOfUnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfUnitRateResponseCopyWith<ItemsResponseOfUnitRateResponse> get copyWith => _$ItemsResponseOfUnitRateResponseCopyWithImpl<ItemsResponseOfUnitRateResponse>(this as ItemsResponseOfUnitRateResponse, _$identity);

  /// Serializes this ItemsResponseOfUnitRateResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfUnitRateResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfUnitRateResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfUnitRateResponseCopyWith<$Res>  {
  factory $ItemsResponseOfUnitRateResponseCopyWith(ItemsResponseOfUnitRateResponse value, $Res Function(ItemsResponseOfUnitRateResponse) _then) = _$ItemsResponseOfUnitRateResponseCopyWithImpl;
@useResult
$Res call({
 List<UnitRateResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfUnitRateResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfUnitRateResponseCopyWith<$Res> {
  _$ItemsResponseOfUnitRateResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfUnitRateResponse _self;
  final $Res Function(ItemsResponseOfUnitRateResponse) _then;

/// Create a copy of ItemsResponseOfUnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UnitRateResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfUnitRateResponse implements ItemsResponseOfUnitRateResponse {
  const _ItemsResponseOfUnitRateResponse({required final  List<UnitRateResponse> items}): _items = items;
  factory _ItemsResponseOfUnitRateResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfUnitRateResponseFromJson(json);

 final  List<UnitRateResponse> _items;
@override List<UnitRateResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfUnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfUnitRateResponseCopyWith<_ItemsResponseOfUnitRateResponse> get copyWith => __$ItemsResponseOfUnitRateResponseCopyWithImpl<_ItemsResponseOfUnitRateResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfUnitRateResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfUnitRateResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfUnitRateResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfUnitRateResponseCopyWith<$Res> implements $ItemsResponseOfUnitRateResponseCopyWith<$Res> {
  factory _$ItemsResponseOfUnitRateResponseCopyWith(_ItemsResponseOfUnitRateResponse value, $Res Function(_ItemsResponseOfUnitRateResponse) _then) = __$ItemsResponseOfUnitRateResponseCopyWithImpl;
@override @useResult
$Res call({
 List<UnitRateResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfUnitRateResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfUnitRateResponseCopyWith<$Res> {
  __$ItemsResponseOfUnitRateResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfUnitRateResponse _self;
  final $Res Function(_ItemsResponseOfUnitRateResponse) _then;

/// Create a copy of ItemsResponseOfUnitRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfUnitRateResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UnitRateResponse>,
  ));
}


}

// dart format on
