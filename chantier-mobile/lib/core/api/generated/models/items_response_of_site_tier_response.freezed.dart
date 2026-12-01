// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_site_tier_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfSiteTierResponse {

 List<SiteTierResponse> get items;
/// Create a copy of ItemsResponseOfSiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfSiteTierResponseCopyWith<ItemsResponseOfSiteTierResponse> get copyWith => _$ItemsResponseOfSiteTierResponseCopyWithImpl<ItemsResponseOfSiteTierResponse>(this as ItemsResponseOfSiteTierResponse, _$identity);

  /// Serializes this ItemsResponseOfSiteTierResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfSiteTierResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfSiteTierResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfSiteTierResponseCopyWith<$Res>  {
  factory $ItemsResponseOfSiteTierResponseCopyWith(ItemsResponseOfSiteTierResponse value, $Res Function(ItemsResponseOfSiteTierResponse) _then) = _$ItemsResponseOfSiteTierResponseCopyWithImpl;
@useResult
$Res call({
 List<SiteTierResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfSiteTierResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfSiteTierResponseCopyWith<$Res> {
  _$ItemsResponseOfSiteTierResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfSiteTierResponse _self;
  final $Res Function(ItemsResponseOfSiteTierResponse) _then;

/// Create a copy of ItemsResponseOfSiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SiteTierResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfSiteTierResponse implements ItemsResponseOfSiteTierResponse {
  const _ItemsResponseOfSiteTierResponse({required final  List<SiteTierResponse> items}): _items = items;
  factory _ItemsResponseOfSiteTierResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfSiteTierResponseFromJson(json);

 final  List<SiteTierResponse> _items;
@override List<SiteTierResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfSiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfSiteTierResponseCopyWith<_ItemsResponseOfSiteTierResponse> get copyWith => __$ItemsResponseOfSiteTierResponseCopyWithImpl<_ItemsResponseOfSiteTierResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfSiteTierResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfSiteTierResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfSiteTierResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfSiteTierResponseCopyWith<$Res> implements $ItemsResponseOfSiteTierResponseCopyWith<$Res> {
  factory _$ItemsResponseOfSiteTierResponseCopyWith(_ItemsResponseOfSiteTierResponse value, $Res Function(_ItemsResponseOfSiteTierResponse) _then) = __$ItemsResponseOfSiteTierResponseCopyWithImpl;
@override @useResult
$Res call({
 List<SiteTierResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfSiteTierResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfSiteTierResponseCopyWith<$Res> {
  __$ItemsResponseOfSiteTierResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfSiteTierResponse _self;
  final $Res Function(_ItemsResponseOfSiteTierResponse) _then;

/// Create a copy of ItemsResponseOfSiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfSiteTierResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SiteTierResponse>,
  ));
}


}

// dart format on
