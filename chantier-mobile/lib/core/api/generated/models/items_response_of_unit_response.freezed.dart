// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_unit_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfUnitResponse {

 List<UnitResponse> get items;
/// Create a copy of ItemsResponseOfUnitResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfUnitResponseCopyWith<ItemsResponseOfUnitResponse> get copyWith => _$ItemsResponseOfUnitResponseCopyWithImpl<ItemsResponseOfUnitResponse>(this as ItemsResponseOfUnitResponse, _$identity);

  /// Serializes this ItemsResponseOfUnitResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfUnitResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfUnitResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfUnitResponseCopyWith<$Res>  {
  factory $ItemsResponseOfUnitResponseCopyWith(ItemsResponseOfUnitResponse value, $Res Function(ItemsResponseOfUnitResponse) _then) = _$ItemsResponseOfUnitResponseCopyWithImpl;
@useResult
$Res call({
 List<UnitResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfUnitResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfUnitResponseCopyWith<$Res> {
  _$ItemsResponseOfUnitResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfUnitResponse _self;
  final $Res Function(ItemsResponseOfUnitResponse) _then;

/// Create a copy of ItemsResponseOfUnitResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UnitResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfUnitResponse implements ItemsResponseOfUnitResponse {
  const _ItemsResponseOfUnitResponse({required final  List<UnitResponse> items}): _items = items;
  factory _ItemsResponseOfUnitResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfUnitResponseFromJson(json);

 final  List<UnitResponse> _items;
@override List<UnitResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfUnitResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfUnitResponseCopyWith<_ItemsResponseOfUnitResponse> get copyWith => __$ItemsResponseOfUnitResponseCopyWithImpl<_ItemsResponseOfUnitResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfUnitResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfUnitResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfUnitResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfUnitResponseCopyWith<$Res> implements $ItemsResponseOfUnitResponseCopyWith<$Res> {
  factory _$ItemsResponseOfUnitResponseCopyWith(_ItemsResponseOfUnitResponse value, $Res Function(_ItemsResponseOfUnitResponse) _then) = __$ItemsResponseOfUnitResponseCopyWithImpl;
@override @useResult
$Res call({
 List<UnitResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfUnitResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfUnitResponseCopyWith<$Res> {
  __$ItemsResponseOfUnitResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfUnitResponse _self;
  final $Res Function(_ItemsResponseOfUnitResponse) _then;

/// Create a copy of ItemsResponseOfUnitResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfUnitResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UnitResponse>,
  ));
}


}

// dart format on
