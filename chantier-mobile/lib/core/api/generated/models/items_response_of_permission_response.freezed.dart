// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_permission_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfPermissionResponse {

 List<PermissionResponse> get items;
/// Create a copy of ItemsResponseOfPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfPermissionResponseCopyWith<ItemsResponseOfPermissionResponse> get copyWith => _$ItemsResponseOfPermissionResponseCopyWithImpl<ItemsResponseOfPermissionResponse>(this as ItemsResponseOfPermissionResponse, _$identity);

  /// Serializes this ItemsResponseOfPermissionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfPermissionResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfPermissionResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfPermissionResponseCopyWith<$Res>  {
  factory $ItemsResponseOfPermissionResponseCopyWith(ItemsResponseOfPermissionResponse value, $Res Function(ItemsResponseOfPermissionResponse) _then) = _$ItemsResponseOfPermissionResponseCopyWithImpl;
@useResult
$Res call({
 List<PermissionResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfPermissionResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfPermissionResponseCopyWith<$Res> {
  _$ItemsResponseOfPermissionResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfPermissionResponse _self;
  final $Res Function(ItemsResponseOfPermissionResponse) _then;

/// Create a copy of ItemsResponseOfPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PermissionResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfPermissionResponse implements ItemsResponseOfPermissionResponse {
  const _ItemsResponseOfPermissionResponse({required final  List<PermissionResponse> items}): _items = items;
  factory _ItemsResponseOfPermissionResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfPermissionResponseFromJson(json);

 final  List<PermissionResponse> _items;
@override List<PermissionResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfPermissionResponseCopyWith<_ItemsResponseOfPermissionResponse> get copyWith => __$ItemsResponseOfPermissionResponseCopyWithImpl<_ItemsResponseOfPermissionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfPermissionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfPermissionResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfPermissionResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfPermissionResponseCopyWith<$Res> implements $ItemsResponseOfPermissionResponseCopyWith<$Res> {
  factory _$ItemsResponseOfPermissionResponseCopyWith(_ItemsResponseOfPermissionResponse value, $Res Function(_ItemsResponseOfPermissionResponse) _then) = __$ItemsResponseOfPermissionResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PermissionResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfPermissionResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfPermissionResponseCopyWith<$Res> {
  __$ItemsResponseOfPermissionResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfPermissionResponse _self;
  final $Res Function(_ItemsResponseOfPermissionResponse) _then;

/// Create a copy of ItemsResponseOfPermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfPermissionResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PermissionResponse>,
  ));
}


}

// dart format on
