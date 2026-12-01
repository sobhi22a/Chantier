// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_role_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfRoleResponse {

 List<RoleResponse> get items;
/// Create a copy of ItemsResponseOfRoleResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfRoleResponseCopyWith<ItemsResponseOfRoleResponse> get copyWith => _$ItemsResponseOfRoleResponseCopyWithImpl<ItemsResponseOfRoleResponse>(this as ItemsResponseOfRoleResponse, _$identity);

  /// Serializes this ItemsResponseOfRoleResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfRoleResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfRoleResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfRoleResponseCopyWith<$Res>  {
  factory $ItemsResponseOfRoleResponseCopyWith(ItemsResponseOfRoleResponse value, $Res Function(ItemsResponseOfRoleResponse) _then) = _$ItemsResponseOfRoleResponseCopyWithImpl;
@useResult
$Res call({
 List<RoleResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfRoleResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfRoleResponseCopyWith<$Res> {
  _$ItemsResponseOfRoleResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfRoleResponse _self;
  final $Res Function(ItemsResponseOfRoleResponse) _then;

/// Create a copy of ItemsResponseOfRoleResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<RoleResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfRoleResponse implements ItemsResponseOfRoleResponse {
  const _ItemsResponseOfRoleResponse({required final  List<RoleResponse> items}): _items = items;
  factory _ItemsResponseOfRoleResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfRoleResponseFromJson(json);

 final  List<RoleResponse> _items;
@override List<RoleResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfRoleResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfRoleResponseCopyWith<_ItemsResponseOfRoleResponse> get copyWith => __$ItemsResponseOfRoleResponseCopyWithImpl<_ItemsResponseOfRoleResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfRoleResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfRoleResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfRoleResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfRoleResponseCopyWith<$Res> implements $ItemsResponseOfRoleResponseCopyWith<$Res> {
  factory _$ItemsResponseOfRoleResponseCopyWith(_ItemsResponseOfRoleResponse value, $Res Function(_ItemsResponseOfRoleResponse) _then) = __$ItemsResponseOfRoleResponseCopyWithImpl;
@override @useResult
$Res call({
 List<RoleResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfRoleResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfRoleResponseCopyWith<$Res> {
  __$ItemsResponseOfRoleResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfRoleResponse _self;
  final $Res Function(_ItemsResponseOfRoleResponse) _then;

/// Create a copy of ItemsResponseOfRoleResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfRoleResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<RoleResponse>,
  ));
}


}

// dart format on
