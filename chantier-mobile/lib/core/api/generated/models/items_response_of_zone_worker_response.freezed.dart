// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_zone_worker_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfZoneWorkerResponse {

 List<ZoneWorkerResponse> get items;
/// Create a copy of ItemsResponseOfZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfZoneWorkerResponseCopyWith<ItemsResponseOfZoneWorkerResponse> get copyWith => _$ItemsResponseOfZoneWorkerResponseCopyWithImpl<ItemsResponseOfZoneWorkerResponse>(this as ItemsResponseOfZoneWorkerResponse, _$identity);

  /// Serializes this ItemsResponseOfZoneWorkerResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfZoneWorkerResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfZoneWorkerResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfZoneWorkerResponseCopyWith<$Res>  {
  factory $ItemsResponseOfZoneWorkerResponseCopyWith(ItemsResponseOfZoneWorkerResponse value, $Res Function(ItemsResponseOfZoneWorkerResponse) _then) = _$ItemsResponseOfZoneWorkerResponseCopyWithImpl;
@useResult
$Res call({
 List<ZoneWorkerResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfZoneWorkerResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfZoneWorkerResponseCopyWith<$Res> {
  _$ItemsResponseOfZoneWorkerResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfZoneWorkerResponse _self;
  final $Res Function(ItemsResponseOfZoneWorkerResponse) _then;

/// Create a copy of ItemsResponseOfZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ZoneWorkerResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfZoneWorkerResponse implements ItemsResponseOfZoneWorkerResponse {
  const _ItemsResponseOfZoneWorkerResponse({required final  List<ZoneWorkerResponse> items}): _items = items;
  factory _ItemsResponseOfZoneWorkerResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfZoneWorkerResponseFromJson(json);

 final  List<ZoneWorkerResponse> _items;
@override List<ZoneWorkerResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfZoneWorkerResponseCopyWith<_ItemsResponseOfZoneWorkerResponse> get copyWith => __$ItemsResponseOfZoneWorkerResponseCopyWithImpl<_ItemsResponseOfZoneWorkerResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfZoneWorkerResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfZoneWorkerResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfZoneWorkerResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfZoneWorkerResponseCopyWith<$Res> implements $ItemsResponseOfZoneWorkerResponseCopyWith<$Res> {
  factory _$ItemsResponseOfZoneWorkerResponseCopyWith(_ItemsResponseOfZoneWorkerResponse value, $Res Function(_ItemsResponseOfZoneWorkerResponse) _then) = __$ItemsResponseOfZoneWorkerResponseCopyWithImpl;
@override @useResult
$Res call({
 List<ZoneWorkerResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfZoneWorkerResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfZoneWorkerResponseCopyWith<$Res> {
  __$ItemsResponseOfZoneWorkerResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfZoneWorkerResponse _self;
  final $Res Function(_ItemsResponseOfZoneWorkerResponse) _then;

/// Create a copy of ItemsResponseOfZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfZoneWorkerResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ZoneWorkerResponse>,
  ));
}


}

// dart format on
