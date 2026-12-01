// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'items_response_of_site_type_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemsResponseOfSiteTypeResponse {

 List<SiteTypeResponse> get items;
/// Create a copy of ItemsResponseOfSiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemsResponseOfSiteTypeResponseCopyWith<ItemsResponseOfSiteTypeResponse> get copyWith => _$ItemsResponseOfSiteTypeResponseCopyWithImpl<ItemsResponseOfSiteTypeResponse>(this as ItemsResponseOfSiteTypeResponse, _$identity);

  /// Serializes this ItemsResponseOfSiteTypeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemsResponseOfSiteTypeResponse&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'ItemsResponseOfSiteTypeResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class $ItemsResponseOfSiteTypeResponseCopyWith<$Res>  {
  factory $ItemsResponseOfSiteTypeResponseCopyWith(ItemsResponseOfSiteTypeResponse value, $Res Function(ItemsResponseOfSiteTypeResponse) _then) = _$ItemsResponseOfSiteTypeResponseCopyWithImpl;
@useResult
$Res call({
 List<SiteTypeResponse> items
});



}
/// @nodoc
class _$ItemsResponseOfSiteTypeResponseCopyWithImpl<$Res>
    implements $ItemsResponseOfSiteTypeResponseCopyWith<$Res> {
  _$ItemsResponseOfSiteTypeResponseCopyWithImpl(this._self, this._then);

  final ItemsResponseOfSiteTypeResponse _self;
  final $Res Function(ItemsResponseOfSiteTypeResponse) _then;

/// Create a copy of ItemsResponseOfSiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SiteTypeResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ItemsResponseOfSiteTypeResponse implements ItemsResponseOfSiteTypeResponse {
  const _ItemsResponseOfSiteTypeResponse({required final  List<SiteTypeResponse> items}): _items = items;
  factory _ItemsResponseOfSiteTypeResponse.fromJson(Map<String, dynamic> json) => _$ItemsResponseOfSiteTypeResponseFromJson(json);

 final  List<SiteTypeResponse> _items;
@override List<SiteTypeResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ItemsResponseOfSiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemsResponseOfSiteTypeResponseCopyWith<_ItemsResponseOfSiteTypeResponse> get copyWith => __$ItemsResponseOfSiteTypeResponseCopyWithImpl<_ItemsResponseOfSiteTypeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemsResponseOfSiteTypeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemsResponseOfSiteTypeResponse&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'ItemsResponseOfSiteTypeResponse(items: $items)';
}


}

/// @nodoc
abstract mixin class _$ItemsResponseOfSiteTypeResponseCopyWith<$Res> implements $ItemsResponseOfSiteTypeResponseCopyWith<$Res> {
  factory _$ItemsResponseOfSiteTypeResponseCopyWith(_ItemsResponseOfSiteTypeResponse value, $Res Function(_ItemsResponseOfSiteTypeResponse) _then) = __$ItemsResponseOfSiteTypeResponseCopyWithImpl;
@override @useResult
$Res call({
 List<SiteTypeResponse> items
});



}
/// @nodoc
class __$ItemsResponseOfSiteTypeResponseCopyWithImpl<$Res>
    implements _$ItemsResponseOfSiteTypeResponseCopyWith<$Res> {
  __$ItemsResponseOfSiteTypeResponseCopyWithImpl(this._self, this._then);

  final _ItemsResponseOfSiteTypeResponse _self;
  final $Res Function(_ItemsResponseOfSiteTypeResponse) _then;

/// Create a copy of ItemsResponseOfSiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_ItemsResponseOfSiteTypeResponse(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SiteTypeResponse>,
  ));
}


}

// dart format on
