// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_room_type_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfRoomTypeResponse {

 List<RoomTypeResponse> get items;
/// Create a copy of ItemsResponseOfRoomTypeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfRoomTypeResponseCopyWith<ItemsResponseOfRoomTypeResponse> get copyWith => _$ItemsResponseOfRoomTypeResponseCopyWithImpl<ItemsResponseOfRoomTypeResponse>(this as ItemsResponseOfRoomTypeResponse, _$identity);

  /// Serializes this ItemsResponseOfRoomTypeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfRoomTypeResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfRoomTypeResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfRoomTypeResponseCopyWith<$Res>  {
  factory $ItemsResponseOfRoomTypeResponseCopyWith(ItemsResponseOfRoomTypeResponse value, $Res Function(ItemsResponseOfRoomTypeResponse) _then) = _$ItemsResponseOfRoomTypeResponseCopyWithImpl;
@useResult
$Res call({
 List<RoomTypeResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfRoomTypeResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfRoomTypeResponseCopyWith<$Res> {
  _$ItemsResponseOfRoomTypeResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfRoomTypeResponse _self;
  final $Res Function(ItemsResponseOfRoomTypeResponse) _then;

/// Create a copy of ItemsResponseOfRoomTypeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<RoomTypeResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfRoomTypeResponse implements ItemsResponseOfRoomTypeResponse {
  const _ItemsResponseOfRoomTypeResponse({required final  List<RoomTypeResponse> items}): _items = items;
  factory _ItemsResponseOfRoomTypeResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfRoomTypeResponseFromJson(json);

 final  List<RoomTypeResponse> _items;
@override List<RoomTypeResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfRoomTypeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfRoomTypeResponseCopyWith<_ItemsResponseOfRoomTypeResponse> get copyWith => __$ItemsResponseOfRoomTypeResponseCopyWithImpl<_ItemsResponseOfRoomTypeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfRoomTypeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfRoomTypeResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfRoomTypeResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfRoomTypeResponseCopyWith<$Res> implements $ItemsResponseOfRoomTypeResponseCopyWith<$Res> {
  factory _$ItemsResponseOfRoomTypeResponseCopyWith(_ItemsResponseOfRoomTypeResponse value, $Res Function(_ItemsResponseOfRoomTypeResponse) _then) = __$ItemsResponseOfRoomTypeResponseCopyWithImpl;
@override @useResult
$Res call({
 List<RoomTypeResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfRoomTypeResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfRoomTypeResponseCopyWith<$Res> {
  __$ItemsResponseOfRoomTypeResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfRoomTypeResponse _self;
  final $Res Function(_ItemsResponseOfRoomTypeResponse) _then;

/// Create a copy of ItemsResponseOfRoomTypeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfRoomTypeResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<RoomTypeResponse>,
  ));
}


}

// dart format on
